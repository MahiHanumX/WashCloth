const logger = require('../../utils/logger');

function LoggingDecorator(service, serviceName) {
    const handler = {
        get(target, propKey, receiver) {
            const origMethod = target[propKey];

            // Only decorate functions
            if (typeof origMethod === 'function') {
                return async function (...args) {
                    const start = Date.now();
                    logger.info(`[${serviceName}] Calling ${String(propKey)} with args:`, JSON.stringify(args));

                    try {
                        const result = await origMethod.apply(this, args);
                        const duration = Date.now() - start;
                        logger.info(`[${serviceName}] ${String(propKey)} success (${duration}ms)`);
                        return result;
                    } catch (error) {
                        const duration = Date.now() - start;
                        logger.error(`[${serviceName}] ${String(propKey)} failed (${duration}ms): ${error.message}`);
                        throw error;
                    }
                };
            }
            return Reflect.get(target, propKey, receiver);
        }
    };

    return new Proxy(service, handler);
}

module.exports = { LoggingDecorator };
