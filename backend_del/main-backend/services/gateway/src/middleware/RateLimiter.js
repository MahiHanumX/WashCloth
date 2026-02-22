const CacheService = require('../services/CacheService');
const winston = require('winston');

const logger = winston.createLogger({
    level: 'info',
    format: winston.format.json(),
    transports: [new winston.transports.Console()],
});

class RateLimiter {
    /**
     * Basic Rate Limiting Middleware
     */
    static middleware(requests = 100, windowMs = 60000, keyGenerator = null) {
        return async (req, res, next) => {
            try {
                const key = keyGenerator ? keyGenerator(req) : `rate-limit:${req.ip}`;
                const count = await CacheService.getCounter(key);

                if (count >= requests) {
                    logger.warn(`Rate limit exceeded for ${key}`);
                    return res.status(429).json({
                        error: 'Too many requests',
                        message: `Rate limited to ${requests} requests per ${windowMs / 1000} seconds`,
                        retryAfter: Math.ceil(windowMs / 1000),
                    });
                }

                const newCount = await CacheService.increment(key, 1, Math.ceil(windowMs / 1000));

                res.setHeader('X-RateLimit-Limit', requests);
                res.setHeader('X-RateLimit-Remaining', requests - newCount);
                res.setHeader('X-RateLimit-Reset', new Date(Date.now() + windowMs).toISOString());

                next();
            } catch (err) {
                logger.error('Rate limiting error:', err);
                next();
            }
        };
    }

    /**
     * Tiered Rate Limiting (based on user metadata)
     */
    static tieredLimiter(limits = {}) {
        return async (req, res, next) => {
            try {
                const tier = req.user?.tier || 'STANDARD';
                const limit = limits[tier] || limits['STANDARD'] || { requests: 100, windowMs: 60000 };

                const key = `rate-limit:${tier}:${req.user?.id || req.ip}`;
                const count = await CacheService.getCounter(key);

                if (count >= limit.requests) {
                    return res.status(429).json({
                        error: 'Rate limit exceeded',
                        tier: tier,
                        limit: limit.requests,
                        period: limit.windowMs / 1000,
                    });
                }

                await CacheService.increment(key, 1, Math.ceil(limit.windowMs / 1000));

                res.setHeader('X-RateLimit-Limit', limit.requests);
                res.setHeader('X-RateLimit-Remaining', Math.max(0, limit.requests - count - 1));
                next();
            } catch (err) {
                logger.error('Tiered rate limiting error:', err);
                next();
            }
        };
    }

    /**
     * Endpoint-specific Rate Limiting
     */
    static endpointLimiter(config = {}) {
        return async (req, res, next) => {
            try {
                const endpoint = `${req.method}:${req.path}`;
                const limit = config[endpoint] || config.default || { requests: 100, windowMs: 60000 };

                const key = `rate-limit:endpoint:${endpoint}:${req.ip}`;
                const count = await CacheService.getCounter(key);

                if (count >= limit.requests) {
                    return res.status(429).json({
                        error: 'Endpoint rate limit exceeded',
                        endpoint,
                        limit: limit.requests,
                        window: limit.windowMs / 1000,
                    });
                }

                await CacheService.increment(key, 1, Math.ceil(limit.windowMs / 1000));
                next();
            } catch (err) {
                logger.error('Endpoint rate limiting error:', err);
                next();
            }
        };
    }
}

module.exports = RateLimiter;
