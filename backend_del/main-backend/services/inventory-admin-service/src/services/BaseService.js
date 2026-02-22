const express = require('express');
const mongoose = require('mongoose');
const logger = require('../utils/logger');
const DiscoveryService = require('./DiscoveryService');

class BaseService {
    constructor(serviceName, port) {
        this.serviceName = serviceName;
        this.port = port;
        this.app = express();
        this.discovery = new DiscoveryService();
    }

    async connectDatabase() {
        try {
            await mongoose.connect(process.env.MONGODB_URI);
            logger.info('Connected to MongoDB');
        } catch (error) {
            logger.error('MongoDB connection error:', error);
            process.exit(1);
        }
    }

    async registerDiscovery() {
        await this.discovery.registerService(this.serviceName, this.port);
    }

    async start() {
        try {
            await this.connectDatabase();

            if (this.setupGraphQL) {
                await this.setupGraphQL();
            }

            if (this.initializeMiddleware) {
                await this.initializeMiddleware();
            }

            if (this.startServer) {
                await this.startServer();
            } else {
                // Default start server implementation
                this.serverInstance = this.app.listen(this.port, () => {
                    logger.info(`${this.serviceName} running on port ${this.port}`);
                    this.registerDiscovery();
                });
            }
        } catch (error) {
            logger.error('Failed to start service:', error);
            process.exit(1);
        }
    }
}

module.exports = BaseService;
