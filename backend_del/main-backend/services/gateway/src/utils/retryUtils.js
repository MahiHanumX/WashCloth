const logger = require('./logger');

class RetryUtils {
    /**
     * Execute function with retry logic
     */
    static async executeWithRetry(
        fn,
        maxRetries = 3,
        initialDelayMs = 100,
        maxDelayMs = 10000,
        retryableErrors = ['ECONNREFUSED', 'ECONNRESET', 'ETIMEDOUT', 'ERR_NETWORK']
    ) {
        let lastError;
        for (let attempt = 1; attempt <= maxRetries; attempt++) {
            try {
                return await fn();
            } catch (err) {
                lastError = err;

                // Check if error is retryable
                const isRetryable = retryableErrors.includes(err.code) ||
                    (err.response && err.response.status >= 500);

                if (!isRetryable || attempt === maxRetries) {
                    throw err;
                }

                const delay = Math.min(
                    initialDelayMs * Math.pow(2, attempt - 1),
                    maxDelayMs
                );

                logger.warn(`Retry attempt ${attempt}/${maxRetries} after ${delay}ms`, {
                    error: err.message,
                    code: err.code
                });

                await new Promise(resolve => setTimeout(resolve, delay));
            }
        }
        throw lastError;
    }
}

module.exports = RetryUtils;
