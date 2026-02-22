const mongoose = require('mongoose');
const logger = require('../utils/logger');
const DiscoveryService = require('./DiscoveryService');

/**
 * Template Method Pattern: Defines the skeleton of service initialization.
 */
class BaseService {
    constructor(serviceName, port) {
        this.serviceName = serviceName;
        this.port = port;
        this.discovery = new DiscoveryService();
    }

    async start() {
        try {
            await this.connectDB();
            await this.initializeMiddleware();
            await this.setupGraphQL();
            await this.startServer();
            await this.registerDiscovery();
            this.onStarted();
        } catch (error) {
            logger.error(`Failed to start ${this.serviceName}:`, error);
            process.exit(1);
        }
    }

    async connectDB() {
        const mongoUrl = process.env.MONGODB_URL || `mongodb://localhost:27017/${this.serviceName}`;
        logger.info(`Attempting to connect to MongoDB at: ${mongoUrl}`);
        try {
            await mongoose.connect(mongoUrl);
            logger.info(`Successfully connected to MongoDB for ${this.serviceName}`);
        } catch (error) {
            logger.error(`Error connecting to MongoDB at ${mongoUrl}:`, error);
            throw error;
        }
    }

    async initializeMiddleware() {
        // Default middleware implementation
    }

    async setupGraphQL() {
        throw new Error('setupGraphQL must be implemented by subclass');
    }

    async startServer() {
        // Default express start logic
    }

    async registerDiscovery() {
        await this.discovery.registerService(this.serviceName, this.port);
    }

    onStarted() {
        logger.info(`${this.serviceName} is fully operational.`);
    }
}

module.exports = BaseService;
