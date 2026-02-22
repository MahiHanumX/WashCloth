const logger = require('./logger');

async function withRetry(fn, options = {}) {
    const {
        retries = 3,
        delay = 1000,
        factor = 2,
        onRetry = (err, attempt) => logger.warn(`Retry attempt ${attempt} due to: ${err.message}`)
    } = options;

    let lastError;
    let currentDelay = delay;

    for (let i = 0; i < retries; i++) {
        try {
            return await fn();
        } catch (err) {
            lastError = err;
            if (i < retries - 1) {
                onRetry(err, i + 1);
                await new Promise(resolve => setTimeout(resolve, currentDelay));
                currentDelay *= factor;
            }
        }
    }

    throw lastError;
}

module.exports = { withRetry };
