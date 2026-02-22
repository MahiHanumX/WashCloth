const winston = require('winston');
const logger = winston.createLogger({
    level: 'info',
    format: winston.format.json(),
    transports: [new winston.transports.Console()],
});


const CircuitState = {
    CLOSED: 'CLOSED',
    OPEN: 'OPEN',
    HALF_OPEN: 'HALF_OPEN',
};

class CircuitBreaker {
    constructor(name, config = {}) {
        this.name = name;
        this.state = CircuitState.CLOSED;
        this.failureCount = 0;
        this.successCount = 0;
        this.lastFailureTime = null;
        this.failureThreshold = config.failureThreshold || 5;
        this.successThreshold = config.successThreshold || 2;
        this.timeout = config.timeout || 60000;
        this.halfOpenRequests = config.halfOpenRequests || 1;
    }

    async execute(fn) {
        if (this.state === CircuitState.OPEN) {
            if (
                this.lastFailureTime &&
                Date.now() - this.lastFailureTime > this.timeout) {
                this.transitionTo(CircuitState.HALF_OPEN);
                logger.info(`Circuit breaker ${this.name} transitioning to HALF_OPEN`);
            } else {
                throw new Error(
                    `Circuit breaker ${this.name} is OPEN. Service unavailable.`
                );
            }
        }
        try {
            const result = await fn();
            this.onSuccess();
            return result;
        } catch (error) {
            this.onFailure();
            throw error;
        }
    }

    onSuccess() {
        this.failureCount = 0;
        if (this.state === CircuitState.HALF_OPEN) {
            this.successCount++;
            if (this.successCount >= this.successThreshold) {
                this.transitionTo(CircuitState.CLOSED);
                logger.info(`Circuit breaker ${this.name} closed`);
            }
        }
    }

    /**
     * Handle failure
     */
    onFailure() {
        this.failureCount++;
        this.lastFailureTime = Date.now();
        if (this.state === CircuitState.HALF_OPEN) {
            this.transitionTo(CircuitState.OPEN);
            logger.warn(`Circuit breaker ${this.name} reopened`);
        } else if (this.failureCount >= this.failureThreshold) {
            this.transitionTo(CircuitState.OPEN);
            logger.warn(`Circuit breaker ${this.name} opened`);
        }
    }

    /**
     * Transition state
     */
    transitionTo(newState) {
            this.state = newState;
            if (newState === CircuitState.CLOSED) {
                this.failureCount = 0;
                this.successCount = 0;
            } else if (newState === CircuitState.HALF_OPEN) {
                this.successCount = 0;
            }
        }
        /**
         * Get status
         */
    getStatus() {
        return {
            name: this.name,
            state: this.state,
            failureCount: this.failureCount,
            successCount: this.successCount,
            lastFailureTime: this.lastFailureTime,
        };
    }
}
class CircuitBreakerService {

    constructor() {
        this.breakers = new Map();
    }
    createBreaker(name, config = {}) {
        if (!this.breakers.has(name)) {
            this.breakers.set(name, new CircuitBreaker(name, config));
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
module.exports = {
    CircuitBreaker,
    CircuitBreakerService,
    CircuitState,
};