function GatewayDecorator(service, serviceName) {
    const handler = {
        get(target, propKey, receiver) {
            const origMethod = target[propKey];

            if (typeof origMethod === 'function') {
                return async function (...args) {
                    const start = Date.now();
                    // In a real logger, we might not log full args to avoid PII leak, but for dev it's fine
                    console.log(`[${serviceName}] Method ${String(propKey)} called`);

                    try {
                        const result = await origMethod.apply(this, args);
                        const duration = Date.now() - start;
                        console.log(`[${serviceName}] Method ${String(propKey)} success (${duration}ms)`);
                        return result;
                    } catch (error) {
                        const duration = Date.now() - start;
                        console.error(`[${serviceName}] Method ${String(propKey)} failed (${duration}ms): ${error.message}`);
                        throw error;
                    }
                };
            }
            return Reflect.get(target, propKey, receiver);
        }
    };

    return new Proxy(service, handler);
}

module.exports = GatewayDecorator;
