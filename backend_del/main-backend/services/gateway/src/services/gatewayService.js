const { v4: uuidv4 } = require('uuid');
const express = require('express');
const winston = require('winston');
const axios = require('axios');
const http = require('http');

const { CircuitBreakerService } = require('./circuitBreakerService');
const DiscoveryService = require('./DiscoveryService');
const cacheProxy = require('./cacheService');
const { withRetry } = require('../utils/retryUtils');

const ConfigManager = require('../utils/ConfigManager');
const { RoundRobinStrategy } = require('./strategies/LoadBalancingStrategy');
const RequestPipeline = require('./pipeline/RequestPipeline');
const gatewayEvents = require('../utils/GatewayEvents');
const RequestBuilder = require('../utils/RequestBuilder');

class GatewayService {
    constructor(config = {}) {
        this.configManager = ConfigManager.getInstance();

        this.app = config.app || express();
        this.port = this.configManager.get('PORT');

        this.logger = this.initializeLogger();
        this.circuitBreaker = new CircuitBreakerService();
        this.discovery = new DiscoveryService(this.configManager.get('CONSUL'));
        this.cache = new cacheProxy(this.configManager.get('REDIS'));

        this.requestTimeout = this.configManager.get('REQUEST_TIMEOUT');
        this.services = new Map();

        // Strategies & Pipelines
        this.loadBalancer = new RoundRobinStrategy();
        this.commonPipeline = new RequestPipeline();
    }

    initializeLogger() {
        return winston.createLogger({
            level: process.env.LOG_LEVEL || 'info',
            format: winston.format.json(),
            transports: [
                new winston.transports.Console({ format: winston.format.simple() }),
            ],
        });
    }

    registerService(serviceName, config) {
        this.services.set(serviceName, {
            name: serviceName,
            url: config.url, // Default URL if discovery fails
            health: config.health || '/health',
            retries: config.retries || 3,
            timeout: config.timeout || this.requestTimeout,
            circuitBreaker: this.circuitBreaker.createBreaker(serviceName),
        });
    }

    async forwardRequest(serviceName, method, path, data = null, headers = {}) {
        const service = this.services.get(serviceName);
        if (!service) throw new Error(`Service not found: ${serviceName}`);

        // Extract correlation ID for tracing
        const correlationId = headers['x-correlation-id'] || uuidv4();
        headers['x-correlation-id'] = correlationId;

        // Pipeline Execution (Auth, RateLimit)
        await this.commonPipeline.run({ serviceName, method, path, headers });

        // Bulkhead
        if (!this.httpAgents) this.httpAgents = new Map();
        if (!this.httpAgents.has(serviceName)) {
            this.httpAgents.set(serviceName, new http.Agent({ maxSockets: 100, keepAlive: true }));
        }

        return await withRetry(async () => {
            // Load Balancing via Discovery
            const serviceUrl = await this.discovery.getServiceUrl(serviceName) || service.url;
            const targetUrl = this.loadBalancer.getNextUrl(serviceName, [serviceUrl]);

            this.logger.info(`[Pro] Forwarding ${method} to ${serviceName} at ${targetUrl}${path}`, { correlationId });

            const requestOptions = new RequestBuilder()
                .setMethod(method)
                .setUrl(`${targetUrl}${path}`)
                .setBody(data)
                .setHeaders(headers)
                .setTimeout(service.timeout)
                .build();

            requestOptions.httpAgent = this.httpAgents.get(serviceName);

            try {
                const response = await service.circuitBreaker.execute(() => axios(requestOptions));
                return response;
            } catch (error) {
                this.logger.error(`[Pro] Service ${serviceName} request failed: ${error.message}`, { correlationId });
                gatewayEvents.emitServiceDown(serviceName, error.message);
                throw error;
            }
        }, { retries: service.retries });
    }
}

module.exports = GatewayService;