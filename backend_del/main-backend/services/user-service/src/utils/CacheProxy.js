const Redis = require('ioredis');
const logger = require('./logger');

class CacheProxy {
    constructor() {
        this.redis = new Redis({
            host: process.env.REDIS_HOST || 'localhost',
            port: process.env.REDIS_PORT || 6379,
            retryStrategy: times => Math.min(times * 50, 2000)
        });

        this.redis.on('error', (err) => {
            logger.warn('Redis connection error, bypassing cache:', err.message);
        });
    }

    async get(key) {
        try {
            const data = await this.redis.get(key);
            return data ? JSON.parse(data) : null;
        } catch (err) {
            logger.warn(`Cache GET error for ${key}: ${err.message}`);
            return null;
        }
    }

    async set(key, value, ttlSeconds = 300) {
        try {
            await this.redis.set(key, JSON.stringify(value), 'EX', ttlSeconds);
        } catch (err) {
            logger.warn(`Cache SET error for ${key}: ${err.message}`);
        }
    }

    async del(key) {
        try {
            await this.redis.del(key);
        } catch (err) {
            logger.warn(`Cache DEL error for ${key}: ${err.message}`);
        }
    }

    // Helper to wrap a function with caching
    async wrap(key, ttl, fetchFunction) {
        const cached = await this.get(key);
        if (cached) {
            // Check if we need to hydrate dates? For now simple JSON
            return cached;
        }

        const freshData = await fetchFunction();
        if (freshData) {
            await this.set(key, freshData, ttl);
        }
        return freshData;
    }
}

module.exports = new CacheProxy();
