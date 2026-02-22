const { RedisPubSub } = require('graphql-redis-subscriptions');
const Redis = require('ioredis');

const options = {
    host: process.env.REDIS_HOST || 'localhost',
    port: process.env.REDIS_PORT || 6379
};

const pubsub = new RedisPubSub({
    publisher: new Redis(options),
    subscriber: new Redis(options)
});

module.exports = {
    pubsub,
    EVENTS: {
        PAYMENT_STATUS_UPDATED: 'PAYMENT_STATUS_UPDATED'
    }
};
