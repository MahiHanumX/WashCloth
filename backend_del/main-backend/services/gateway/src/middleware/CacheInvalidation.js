const CacheService = require('../services/CacheService');

/**
 * Cache invalidation middleware
 * Automatically invalidates related caches on write operations
 */
const cacheInvalidation = (patterns = []) => {
    return async (req, res, next) => {
        const originalSend = res.send;

        res.send = async function (data) {
            // Only invalidate cache on successful write operations (POST, PUT, DELETE)
            if (res.statusCode < 400 && ['POST', 'PUT', 'DELETE'].includes(req.method)) {
                for (const pattern of patterns) {
                    await CacheService.clearPattern(pattern);
                }
            }
            return originalSend.call(this, data);
        };
        next();
    };
};

module.exports = cacheInvalidation;
