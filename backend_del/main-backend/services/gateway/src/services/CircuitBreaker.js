const logger = require('../utils/logger');

const CircuitState = {
    CLOSED: 'CLOSED',       // Normal operation
    OPEN: 'OPEN',           // Service is failing
    HALF_OPEN: 'HALF_OPEN', // Testing if service recovered
};

class CircuitBreaker {
    constructor(name, options = {}) {
        this.name = name;
        this.state = CircuitState.CLOSED;
        this.failureCount = 0;
        this.successCount = 0;
        this.lastFailureTime = null;

        // Configuration
        this.failureThreshold = options.failureThreshold || 5;
        this.successThreshold = options.successThreshold || 3;
        this.timeout = options.timeout || 30000; // 30 seconds
    }

    async execute(fn) {
        if (this.state === CircuitState.OPEN) {
            if (Date.now() - this.lastFailureTime > this.timeout) {
                this.transitionTo(CircuitState.HALF_OPEN);
                logger.info(`Circuit breaker ${this.name} transitioning to HALF_OPEN`);
            } else {
                throw new Error(`Circuit breaker ${this.name} is OPEN. Service briefly unavailable.`);
            }
        }

        try {
            const result = await fn();
            this.onSuccess();
            return result;
        } catch (err) {
            this.onFailure();
            throw err;
        }
    }

    onSuccess() {
        if (this.state === CircuitState.HALF_OPEN) {
            this.successCount++;
            if (this.successCount >= this.successThreshold) {
                this.transitionTo(CircuitState.CLOSED);
                logger.info(`Circuit breaker ${this.name} transitioning to CLOSED`);
            }
        }
        this.failureCount = 0;
    }

    onFailure() {
        this.failureCount++;
        this.lastFailureTime = Date.now();

        if (this.state === CircuitState.HALF_OPEN || this.failureCount >= this.failureThreshold) {
            this.transitionTo(CircuitState.OPEN);
            logger.warn(`Circuit breaker ${this.name} transitioning to OPEN`, {
                failures: this.failureCount
            });
        }
    }

    transitionTo(newState) {
        this.state = newState;
        this.failureCount = 0;
        this.successCount = 0;
    }

    getStatus() {
        return {
            name: this.name,
            state: this.state,
            failureCount: this.failureCount,
            lastFailureTime: this.lastFailureTime
        };
    }
}

class CircuitBreakerManager {
    constructor() {
        this.breakers = new Map();
    }

    getOrCreate(name, options) {
        if (!this.breakers.has(name)) {
            this.breakers.set(name, new CircuitBreaker(name, options));
        }
        return this.breakers.get(name);
    }

    getAllStatus() {
        const status = {};
        this.breakers.forEach((breaker, name) => {
            status[name] = breaker.getStatus();
        });
        return status;
    }
}

module.exports = new CircuitBreakerManager();
