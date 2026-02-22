const logger = require('./logger');

const STATE = {
    CLOSED: 'CLOSED',
    OPEN: 'OPEN',
    HALF_OPEN: 'HALF_OPEN'
};

class CircuitBreaker {
    constructor(action, options = {}) {
        this.action = action;
        this.failureThreshold = options.failureThreshold || 3;
        this.resetTimeout = options.resetTimeout || 5000;
        this.fallback = options.fallback || (() => { throw new Error('Circuit Breaker is OPEN'); });

        this.state = STATE.CLOSED;
        this.failures = 0;
        this.nextAttempt = Date.now();
    }

    async fire(...args) {
        if (this.state === STATE.OPEN) {
            if (Date.now() > this.nextAttempt) {
                this.state = STATE.HALF_OPEN;
            } else {
                return await this.fallback(...args);
            }
        }

        try {
            const result = await this.action(...args);
            this.onSuccess();
            return result;
        } catch (err) {
            return await this.onFailure(err, ...args);
        }
    }

    onSuccess() {
        this.failures = 0;
        this.state = STATE.CLOSED;
    }

    async onFailure(err, ...args) {
        this.failures++;
        logger.warn(`Circuit Breaker failure (${this.failures}/${this.failureThreshold}): ${err.message}`);

        if (this.failures >= this.failureThreshold || this.state === STATE.HALF_OPEN) {
            this.state = STATE.OPEN;
            this.nextAttempt = Date.now() + this.resetTimeout;
            logger.error('Circuit Breaker tripped to OPEN');
        }

        // If we have a fallback, try to run it on failure too (optional depending on strategy)
        // For now, we return fallback if circuit just tripped or is open.
        // If it was just a single failure in CLOSED state, we usually rethrow.
        if (this.state === STATE.OPEN) {
            return await this.fallback(...args);
        }

        throw err;
    }
}

module.exports = CircuitBreaker;
