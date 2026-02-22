const amqp = require('amqplib/callback_api');
const winston = require('winston');
const logger = winston.createLogger({
    level: 'info',
    format: winston.format.json(),
    transports: [new winston.transports.Console()],
});

class MessageQueueService {
    constructor(config = {}) {
        this.url = config.url || process.env.RABBITMQ_URL || 'amqp://localhost';
        this.connection = null;
        this.channel = null;
        this.consumers = new Map();
    }

    connect() {
        return new Promise((resolve, reject) => {
            amqp.connect(this.url, (err, conn) => {
                if (err) {
                    logger.error('RabbitMQ connection failed:', err);
                    reject(err);
                } else {
                    this.connection = conn;
                    conn.createChannel((err, ch) => {
                        if (err) {
                            logger.error('Channel creation failed:', err);
                            reject(err);
                        } else {
                            this.channel = ch;
                            logger.info('Connected to RabbitMQ');
                            resolve();
                        }
                    });
                }
            });
        });
    }
    async publish(queue, message) {
        return new Promise((resolve, reject) => {
            this.channel.assertQueue(queue, { durable: true }, (err) => {
                if (err) {
                    logger.error(`Queue assertion failed for ${queue}:`, err);
                    reject(err);
                } else {
                    const sent = this.channel.sendToQueue(
                        queue,
                        Buffer.from(JSON.stringify(message)), { persistent: true }
                    );
                    if (sent) {
                        logger.info(`Message published to queue: ${queue}`);
                        resolve();
                    } else {
                        logger.error(`Failed to publish message to queue: ${queue}`);
                        reject(new Error('Queue full'));
                    }
                }
            });
        });
    }
    async subscribe(queue, handler) {
        return new Promise((resolve, reject) => {
            this.channel.assertQueue(queue, { durable: true }, (err) => {
                if (err) {
                    logger.error(`Queue assertion failed for ${queue}:`, err);
                    reject(err);
                } else {
                    this.channel.consume(
                        queue,
                        async(msg) => {
                            try {
                                const content = JSON.parse(msg.content.toString());
                                await handler(content);
                                this.channel.ack(msg);
                                logger.info(`Message processed from queue: ${queue}`);
                            } catch (error) {
                                logger.error(`Error processing message from ${queue}:`, error);
                                this.channel.nack(msg, false, true); // Requeue on error
                            }
                        }, { noAck: false }
                    );
                    logger.info(`Subscribed to queue: ${queue}`);
                    resolve();
                }
            });
        });
    }
    async publishToExchange(exchange, routingKey, message) {
        return new Promise((resolve, reject) => {
            this.channel.assertExchange(exchange, 'topic', { durable: true }, (err) => {
                if (err) {
                    logger.error(`Exchange assertion failed for ${exchange}:`, err);
                    reject(err);
                } else {
                    const sent = this.channel.publish(
                        exchange,
                        routingKey,
                        Buffer.from(JSON.stringify(message)), { persistent: true }
                    );
                    if (sent) {
                        logger.info(`Message published to exchange: ${exchange} (${routingKey})`);
                        resolve();
                    } else {
                        reject(new Error('Exchange full'));
                    }
                }
            });
        });
    }
    async close() {
        return new Promise((resolve, reject) => {
            if (this.channel) {
                this.channel.close(() => {
                    if (this.connection) {
                        this.connection.close(() => {
                            logger.info('RabbitMQ connection closed');
                            resolve();
                        });
                    } else {
                        resolve();
                    }
                });
            } else {
                resolve();
            }
        });
    }
}
module.exports = MessageQueueService;