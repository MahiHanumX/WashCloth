const Consul = require('consul');
const logger = require('./logger');

class DiscoveryService {
    constructor() {
        this.consul = new Consul({
            host: process.env.CONSUL_HOST || 'localhost',
            port: process.env.CONSUL_PORT || 8500,
            promisify: true
        });
        this.serviceId = `user-service-${Math.random().toString(36).substr(2, 9)}`;
    }

    async register() {
        const registration = {
            name: 'user-service',
            id: this.serviceId,
            address: process.env.SERVICE_ADDRESS || 'localhost',
            port: parseInt(process.env.PORT) || 4001,
            check: {
                http: `http://${process.env.SERVICE_ADDRESS || 'localhost'}:${process.env.PORT || 4001}/health`,
                interval: '10s',
                timeout: '5s'
            },
            tags: ['graphql', 'user']
        };

        try {
            await this.consul.agent.service.register(registration);
            logger.info('User Service registered with Consul');
        } catch (err) {
            logger.error('Failed to register with Consul:', err);
        }
    }

    async deregister() {
        try {
            await this.consul.agent.service.deregister(this.serviceId);
            logger.info('User Service deregistered from Consul');
        } catch (err) {
            logger.error('Failed to deregister from Consul:', err);
        }
    }
}

module.exports = new DiscoveryService();
