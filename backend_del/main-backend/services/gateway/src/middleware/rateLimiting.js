const redis = require('redis');
const winston = require('winston');
const logger = winston.createLogger({
    level: 'info',
    format: winston.format.json(),
    transports: [new winston.transports.Console()],
});
class RateLimitingService {
    constructor(redisClient) {
        this.redis = redisClient;
    }
    rateLimit(config = {}) {
        const {
            windowMs = 60000,
                max = 100,
                keyGenerator = (req) =>
                req.ip,
                handler = null,
        } = config;


        return async(req, res, next) => {
            try {
                const key = keyGenerator(req);
                const rateLimitKey = `ratelimit:${key}`;
                const current = await this.redis.incr(rateLimitKey);
                if (current === 1) {
                    // Set expiry on first request
                    await this.redis.expire(rateLimitKey, Math.ceil(windowMs / 1000));
                }
                res.setHeader('X-RateLimit-Limit', max);
                res.setHeader('X-RateLimit-Remaining', Math.max(0, max - current));
                res.setHeader('X-RateLimit-Reset', new Date(Date.now() + windowMs).toISOString())
                if (current > max) {
                    logger.warn(`Rate limit exceeded for ${key}`);
                    if (handler) {
                        return handler(req, res, current, max);
                    }
                    return res.status(429).json({
                        error: 'Too many requests',
                        retryAfter: Math.ceil(windowMs / 1000),
                    });
                }
                next();
            } catch (error) {
                logger.error('Rate limiting error:', error);
                next(); // Allow request if rate limiting fails
            }
        };
    }
    tieredRateLimit() {
        return async(req, res, next) => {
            if (!req.user) {
                return res.status(401).json({ error: 'Not authenticated' });
            }
            const userTier = req.user.tier || 'free';
            const limits = {
                free: { max: 100, windowMs: 3600000 },
                pro: { max: 1000, windowMs: 3600000 },
                enterprise: { max: 10000, windowMs: 3600000 },
            };
            const limit = limits[userTier] || limits.free;
            const key = `tiered-ratelimit:${userTier}:${req.user.id}`;
            try {
                const current = await this.redis.incr(key);
                if (current === 1) {
                    await this.redis.expire(key, Math.ceil(limit.windowMs / 1000));
                }
                res.setHeader('X-RateLimit-Limit', limit.max);
                res.setHeader('X-RateLimit-Remaining', Math.max(0, limit.max - current));
                if (current > limit.max) {
                    return res.status(429).json({
                        error: 'Rate limit exceeded',
                        tier: userTier,
                        limit: limit.max,
                        period: '1 hour',
                    });
                }
                next();
            } catch (error) {
                logger.error('Tiered rate limiting error:', error);
                next();
            }
        };
    }
    endpointRateLimit(config = {}) {
        const endpointLimits = config.limits || {};

        // middleware
        return async(req, res, next) => {
            // compute endpoint key (method + path)
            const endpoint = `${req.method}:${req.path}`;

            // resolve limit for this endpoint (fall back to endpointLimits.default, then hard default)
            const limit = endpointLimits[endpoint] || endpointLimits.default || { max: 100, window: 60 };

            // ensure window and max are numbers
            const max = Number(limit.max) || 100;
            const windowSeconds = Number(limit.window) || 60;

            // if redis not available on this, skip rate limiting gracefully
            if (!this.redis || typeof this.redis.incr !== 'function') {
                return next();
            }

            const key = `endpoint-ratelimit:${endpoint}:${req.ip}`;

            try {
                const current = await this.redis.incr(key);

                // if first hit, set expiry to windowSeconds
                if (current === 1) {
                    await this.redis.expire(key, windowSeconds);
                }

                // optionally set rate-limit headers (helpful for clients)
                res.setHeader('X-RateLimit-Limit', String(max));
                res.setHeader('X-RateLimit-Remaining', String(Math.max(0, max - current)));
                res.setHeader('X-RateLimit-Reset', String(await this.redis.ttl(key) || windowSeconds));

                if (current > max) {
                    return res.status(429).json({
                        error: 'Endpoint rate limit exceeded',
                        endpoint,
                        limit: max,
                        window: windowSeconds,
                    });
                }

                return next();
            } catch (error) {
                // On Redis errors, log and allow request to proceed (fail-open)
                logger.error('Endpoint rate limiting error:', error);
                return next();
            }
        };
    }


}
module.exports = RateLimitingService;