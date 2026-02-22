const redis = require('redis');

class CacheProxy {
    constructor(config = {}) {
        this.redis = redis.createClient({
            url: config.url || `redis://${config.host || process.env.REDIS_HOST || 'localhost'}:${config.port || process.env.REDIS_PORT || 6379}`,
            password: config.password || process.env.REDIS_PASSWORD
        });
        this.redis.on('error', (err) => {
            console.error('Redis error:', err);
        });
        this.redis.connect().catch(err => console.error('Redis connection failed:', err));
        this.defaultTTL = 3600; // 1 hour
    }

    generateKey(prefix, params) {
        return `${prefix}:${JSON.stringify(params)}`;
    }
    // Get sfrom cache or execute query
    async get(key, fetchFunction, ttl = this.defaultTTL) {
        try {
            // Try to get from cache
            const cachedData = await this.redis.get(key);
            if (cachedData) {
                console.log(`Cache HIT: ${key}`);
                return JSON.parse(cachedData);
            }
            console.log(`Cache MISS: ${key}`);
            //
            const data = await fetchFunction();
            // Store in cache
            await this.redis.setEx(key, ttl, JSON.stringify(data));
            return data;
        } catch (error) {
            console.error('Cache proxy error:', error);
            // Fallback to direct query on cache error
            return await fetchFunction();
        }
    }
    // Invalidate specific cache key
    async invalidate(key) {
        try {
            await this.redis.del(key);
            console.log(`Cache invalidated: ${key}`);
        } catch (error) {
            console.error('Cache invalidation error:', error);
        }
    }
    // Invalidate by pattern
    async invalidatePattern(pattern) {
        try {
            const keys = await this.redis.keys(pattern);
            if (keys.length > 0) {
                await this.redis.del(keys);
                console.log(`Cache invalidated: ${keys.length} keys matching ${pattern}`);
            }
        } catch (error) {
            console.error('Cache pattern invalidation error:', error);
        }
    }

    // Clear all cache
    async clearAll() {
        try {
            await this.redis.flushAll();
            console.log('All cache cleared');
        } catch (error) {
            console.error('Cache clear error:', error);
        }
    }

    middleware(options = {}) {
        return async (req, res, next) => {
            if (req.method !== 'GET') {
                return next();
            }
            const key = `cache:${req.originalUrl || req.url}`;
            try {
                const cachedData = await this.redis.get(key);
                if (cachedData) {
                    res.setHeader('X-Cache', 'HIT');
                    return res.json(JSON.parse(cachedData));
                }
                res.setHeader('X-Cache', 'MISS');
                const originalJson = res.json.bind(res);
                res.json = (body) => {
                    this.redis.setEx(key, options.ttl || this.defaultTTL, JSON.stringify(body))
                        .catch(err => console.error('Cache storage error:', err));
                    return originalJson(body);
                };
                next();
            } catch (error) {
                console.error('Cache middleware error:', error);
                next();
            }
        };
    }
}
// Singleton instance
module.exports = CacheProxy;