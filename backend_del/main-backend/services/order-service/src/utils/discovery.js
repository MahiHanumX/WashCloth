const Consul = require('consul');
const logger = require('./logger');

class DiscoveryService {
    constructor() {
        this.consul = new Consul({
            host: process.env.CONSUL_HOST || 'localhost',
            port: process.env.CONSUL_PORT || 8500,
            promisify: true
        });
        this.serviceId = `order-service-${Math.random().toString(36).substr(2, 9)}`;
    }

    async register() {
        const registration = {
            name: 'order-service',
            id: this.serviceId,
            address: process.env.SERVICE_HOST || 'order-service',
            port: parseInt(process.env.PORT) || 4002,
            check: {
                http: `http://${process.env.SERVICE_HOST || 'order-service'}:${process.env.PORT || 4002}/health`,
                interval: '10s',
                timeout: '5s'
            },
            tags: ['graphql', 'order']
        };

        try {
            await this.consul.agent.service.register(registration);
            logger.info('Order Service registered with Consul');
        } catch (err) {
            logger.error('Failed to register with Consul:', err);
        }
    }

    async deregister() {
        try {
            await this.consul.agent.service.deregister(this.serviceId);
            logger.info('Order Service deregistered from Consul');
        } catch (err) {
            logger.error('Failed to deregister from Consul:', err);
        }
    }
}

module.exports = new DiscoveryService();
