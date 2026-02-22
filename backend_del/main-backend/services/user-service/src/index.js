// require('./utils/tracing');
require('dotenv').config();
const express = require('express');
const { ApolloServer } = require('@apollo/server');
const { expressMiddleware } = require('@as-integrations/express5');
const mongoose = require('mongoose');
const jwt = require('jsonwebtoken');
const { buildSubgraphSchema } = require('@apollo/subgraph');

const { typeDefs, resolvers, context, plugins } = require('./graphql');
const logger = require('./utils/logger');
const { setupSecurityMiddleware } = require('./middleware/security');
const BaseService = require('./services/BaseService');

class UserService extends BaseService {
    constructor() {
        super('user-service', process.env.PORT || 4001);
        this.app = express();
    }

    async setupGraphQL() {
        this.server = new ApolloServer({
            schema: buildSubgraphSchema({ typeDefs, resolvers }),
            plugins: plugins,
            formatError: (formattedError, error) => {
                logger.error('GraphQL Error:', error);
                return formattedError;
            }
        });
        await this.server.start();
    }

    async initializeMiddleware() {
        setupSecurityMiddleware(this.app);
        this.app.use(express.json());
    }

    async startServer() {
        this.app.use('/graphql', expressMiddleware(this.server, {
            context: context,
        }));

        this.app.get('/health', (req, res) => {
            res.status(200).json({ status: 'UP', service: 'user-service', timestamp: new Date() });
        });

        this.serverInstance = this.app.listen(this.port, () => {
            logger.info(`User Service running at http://localhost:${this.port}/graphql`);
            const outboxWorker = require('./services/OutboxWorker');
            outboxWorker.start();
        });
    }

    async registerDiscovery() {
        const DiscoveryService = require('./services/DiscoveryService');
        const discovery = new DiscoveryService({
            host: process.env.CONSUL_HOST,
            port: process.env.CONSUL_PORT
        });
        // We simplified the register call in BaseService to use this.port
        await discovery.registerService(this.serviceName, this.port);
    }
}

const service = new UserService();
service.start();

// Graceful shutdown
process.on('SIGTERM', () => {
    logger.info('SIGTERM signal received');
    service.serverInstance.close(() => {
        mongoose.connection.close(false, () => {
            logger.info('MongoDB connection closed');
            process.exit(0);
        });
    });
});
