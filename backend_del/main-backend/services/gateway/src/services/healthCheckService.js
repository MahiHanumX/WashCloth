const axios = require('axios');
const winston = require('winston');
const logger = winston.createLogger({
    level: 'info',
    format: winston.format.json(),
    transports: [new winston.transports.Console()],
});
class HealthCheckService {
    constructor(config = {}) {
        this.services = new Map();
        this.healthStatus = new Map();
        this.checkInterval = config.checkInterval || 30000; // 30 seconds
        this.timeout = config.timeout || 5000;
    }
    registerService(serviceName, healthUrl) {
        this.services.set(serviceName, {
            name: serviceName,
            healthUrl,
            lastCheck: null,
            status: 'unknown',
            responseTime: 0,
            failureCount: 0,
        });
    }
    async checkServiceHealth(serviceName) {
        const service = this.services.get(serviceName);
        if (!service) {
            throw new Error(`Service not registered: ${serviceName}`);
        }
        const startTime = Date.now();
        try {
            const response = await axios.get(service.healthUrl, {
                timeout: this.timeout,
            });
            const responseTime = Date.now() - startTime;
            service.lastCheck = new Date();
            service.status = 'healthy';
            service.responseTime = responseTime;
            service.failureCount = 0;
            logger.info(`Health check passed for ${serviceName}`, {
                responseTime: `${responseTime}ms`,
            });
            return {
                status: 'healthy',
                responseTime,
                timestamp: service.lastCheck,
            };
        } catch (error) {
            service.failureCount++;
            service.lastCheck = new Date();
            // Mark as unhealthy after 3 consecutive failures
            if (service.failureCount >= 3) {
                service.status = 'unhealthy';
            }
            logger.warn(`Health check failed for ${serviceName}:`, {
                error: error.message,
                failureCount: service.failureCount,
            });
            return {
                status: 'unhealthy',
                error: error.message,
                failureCount: service.failureCount,
                timestamp: service.lastCheck,
            };
        }
    }
    async checkAllServices() {
        const results = {};
        for (const [serviceName] of this.services) {
            results[serviceName] = await this.checkServiceHealth(serviceName);
        }
        return results;
    }
    startPeriodicChecks() {
        setInterval(async () => {
            const results = await this.checkAllServices();
            this.healthStatus = new Map(Object.entries(results));
            logger.info('Periodic health check completed', {
                services: results,
            });
        }, this.checkInterval);
        logger.info(`Periodic health checks started (interval: ${this.checkInterval}ms)`);
    }
    getServiceStatus(serviceName) {
        const service = this.services.get(serviceName);
        return service ? service.status : 'unknown';
    }
    getAllServicesStatus() {
        const status = {};
        for (const [serviceName, service] of this.services) {
            status[serviceName] = {
                status: service.status,
                lastCheck: service.lastCheck,
                responseTime: service.responseTime,
                failureCount: service.failureCount,
            };
        }
        return status;
    }
    isServiceHealthy(serviceName) {
        return this.getServiceStatus(serviceName) === 'healthy';
    }
}
module.exports = HealthCheckService;