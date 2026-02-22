const Outbox = require('../models/Outbox');
const logger = require('../utils/logger');
const emailAdapter = require('../adapters/EmailAdapter');

class OutboxWorker {
    constructor(options = {}) {
        this.interval = options.interval || 5000;
        this.running = false;
    }

    start() {
        if (this.running) return;
        this.running = true;
        this.processEntries();
        logger.info('Outbox worker started');
    }

    async processEntries() {
        if (!this.running) return;

        try {
            const entries = await Outbox.find({ status: 'PENDING' })
                .sort({ createdAt: 1 })
                .limit(10);

            for (const entry of entries) {
                try {
                    await this.processEntry(entry);
                    entry.status = 'PROCESSED';
                    entry.processedAt = new Date();
                } catch (err) {
                    logger.error(`Failed to process outbox entry ${entry._id}: ${err.message}`);
                    entry.status = 'FAILED';
                    entry.error = err.message;
                }
                await entry.save();
            }
        } catch (err) {
            logger.error(`Outbox worker error: ${err.message}`);
        }

        setTimeout(() => this.processEntries(), this.interval);
    }

    async processEntry(entry) {
        switch (entry.type) {
            case 'USER_REGISTERED':
                await emailAdapter.sendEmail(
                    entry.payload.email,
                    'Welcome!',
                    `Hi ${entry.payload.firstName}, welcome to our service.`
                );
                break;
            default:
                logger.warn(`Unknown outbox entry type: ${entry.type}`);
        }
    }

    stop() {
        this.running = false;
    }
}

module.exports = new OutboxWorker();
