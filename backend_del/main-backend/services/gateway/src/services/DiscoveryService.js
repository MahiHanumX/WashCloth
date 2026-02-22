const consul = require('consul');
const winston = require('winston');
const logger = winston.createLogger({
    level: 'info',
    format: winston.format.json(),
    transports: [new winston.transports.Console()],
});
class DiscoveryService {
    constructor(config = {}) {
        this.consul = new consul({
            host: config.host || process.env.CONSUL_HOST || 'localhost',
            port: config.port || process.env.CONSUL_PORT || 8500,
        });
        this.serviceCache = new Map();
        this.cacheTTL = config.cacheTTL || 30000; // 30 seconds
    }
    /**
     * Register gateway service with Consul
     */
    async registerService(serviceName, servicePort, serviceHost = 'localhost') {
        try {
            const serviceId = `${serviceName}-${serviceHost}:${servicePort}`;
            await this.consul.agent.service.register({
                id: serviceId,
                name: serviceName,
                address: serviceHost,
                port: servicePort,
                meta: {
                    version: process.env.SERVICE_VERSION || '1.0.0',
                    environment: process.env.NODE_ENV || 'development',
                },
                check: {
                    http: `http://${serviceHost}:${servicePort}/health`,
                    interval: '10s',
                    timeout: '5s',
                    deregister: '30s',
                },
            });
            logger.info(`Service registered: ${serviceName}`);
        } catch (error) {
            logger.error(`Error registering service ${serviceName}:`, error);
        }
    }
    /**
     * Deregister service from Consul
     */
    async deregisterService(serviceName, serviceHost = 'localhost', servicePort) {
        try {
            const serviceId = `${serviceName}-${serviceHost}:${servicePort}`;
            await this.consul.agent.service.deregister(serviceId);
            logger.info(`Service deregistered: ${serviceName}`);
        } catch (error) {
            logger.error(`Error deregistering service ${serviceName}:`, error);
        }
    }
    /**
     * Get healthy service instances
     */
    async getServiceInstances(serviceName) {
        try {
            // Check cache first
            const cacheKey = `service:${serviceName}`;
            const cachedData = this.serviceCache.get(cacheKey);
            if (cachedData && Date.now() - cachedData.timestamp < this.cacheTTL) {
                return cachedData.instances;
            }
            // Query Consul
            const result = await this.consul.health.service({
                service: serviceName,
                passing: true,
            });
            const instances = result.map((entry) => {
                const { Service } = entry;
                return {
                    id: Service.ID,
                    name: Service.Service,
                    host: Service.Address,
                    port: Service.Port,
                    meta: Service.Meta,
                };
            });
            this.serviceCache.set(cacheKey, {
                instances,
                timestamp: Date.now(),
            });
            return instances;
        } catch (error) {
            logger.error(`Error getting service instances for ${serviceName}:`, error);
            return [];
        }
    }
    async getServiceInstance(serviceName) {
        const instances = await this.getServiceInstances(serviceName);
        if (instances.length === 0) {
            return null;
        }
        // Simple round-robin
        const instance = instances[Math.floor(Math.random() * instances.length)];
        return instance;
    }

    async getServiceUrl(serviceName) {
        const instance = await this.getServiceInstance(serviceName);
        if (!instance) {
            return null;
        }
        return `http://${instance.host}:${instance.port}`;
    }

    watchService(serviceName, callback) {
        const opts = {
            method: 'GET',
            path: `/v1/health/service/${serviceName}?passing`,
        };
        const query = this.consul.watch({
            method: 'GET',
            key: `/v1/health/service/${serviceName}?passing`,
        });
        query.on('change', (data) => {
            const instances = data.map((entry) => ({
                id: entry.Service.ID,
                address: entry.Service.Address,
                port: entry.Service.Port,
            }));
            callback(instances);
            logger.info(`Service instances updated for ${serviceName}:`, instances);
        });

        query.on('error', (error) => {
            logger.error(`Error watching service ${serviceName}:`, error);
        });
        return query;
    }
    async getConfig(key) {
        try {
            const result = await this.consul.kv.get(key);
            if (!result) return null;
            return JSON.parse(result.Value);
        } catch (error) {
            logger.error(`Error getting config for key ${key}:`, error);
            return null;
        }
    }

    async setConfig(key, value) {
        try {
            await this.consul.kv.set(key, JSON.stringify(value));
            logger.info(`Config set for key: ${key}`);
        } catch (error) {
            logger.error(`Error setting config for key ${key}:`, error);
        }
    }
}

module.exports = DiscoveryService;