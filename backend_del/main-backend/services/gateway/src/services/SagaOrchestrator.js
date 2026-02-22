const logger = require('../utils/logger');

class SagaOrchestrator {
    constructor(gateway) {
        this.gateway = gateway;
        this.steps = [];
        this.compensations = [];
    }

    addStep({ name, execute, compensate }) {
        this.steps.push({ name, execute, compensate });
    }

    async run() {
        const results = [];
        try {
            for (let i = 0; i < this.steps.length; i++) {
                const step = this.steps[i];
                logger.info(`Saga step: ${step.name}`);
                const result = await step.execute();
                results.push(result);
                // Record compensation for this step
                this.compensations.unshift(step.compensate);
            }
            return results;
        } catch (error) {
            logger.error(`Saga failed at step: ${this.steps[results.length].name}. Error: ${error.message}`);
            await this.rollback(results);
            throw error;
        }
    }

    async rollback(results) {
        logger.info('Starting saga rollback...');
        for (let i = 0; i < this.compensations.length; i++) {
            const compensate = this.compensations[i];
            if (compensate) {
                try {
                    await compensate(results[results.length - 1 - i]);
                } catch (err) {
                    logger.error(`Failed to compensate step. Error: ${err.message}`);
                }
            }
        }
        logger.info('Saga rollback completed.');
    }
}

module.exports = SagaOrchestrator;
