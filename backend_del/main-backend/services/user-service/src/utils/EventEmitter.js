const logger = require('./logger');

class EventEmitter {
    constructor() {
        this.observers = new Map();
    }

    subscribe(event, observer) {
        if (!this.observers.has(event)) {
            this.observers.set(event, []);
        }
        this.observers.get(event).push(observer);
        logger.debug(`New observer subscribed to: ${event}`);
    }

    unsubscribe(event, observer) {
        if (!this.observers.has(event)) return;
        const index = this.observers.get(event).indexOf(observer);
        if (index > -1) {
            this.observers.get(event).splice(index, 1);
        }
    }

    async emit(event, data) {
        if (!this.observers.has(event)) return;
        const executions = this.observers.get(event).map(observer => {
            try {
                return observer.update(event, data);
            } catch (err) {
                logger.error(`Observer failed for event ${event}: ${err.message}`);
                return null;
            }
        });
        return await Promise.all(executions);
    }
}

module.exports = new EventEmitter();
