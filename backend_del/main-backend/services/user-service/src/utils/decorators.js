const logger = require('../utils/logger');

function logAudit(target) {
    const originalMethods = Object.getOwnPropertyNames(target.prototype);

    originalMethods.forEach(method => {
        if (method === 'constructor') return;
        const original = target.prototype[method];
        target.prototype[method] = async function (...args) {
            logger.info(`[AUDIT] Calling method: ${method} with args: ${JSON.stringify(args)}`);
            const start = Date.now();
            try {
                const result = await original.apply(this, args);
                const duration = Date.now() - start;
                logger.info(`[AUDIT] Method ${method} completed in ${duration}ms`);
                return result;
            } catch (error) {
                logger.error(`[AUDIT] Method ${method} failed: ${error.message}`);
                throw error;
            }
        };
    });
}

module.exports = { logAudit };
