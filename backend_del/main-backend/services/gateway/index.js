require('./src/utils/tracing');
require('dotenv').config();
const express = require('express');
const redis = require('redis');
const GatewayService = require('./src/services/gatewayService');
const DiscoveryService = require('./src/services/DiscoveryService');
const HealthCheckService = require('./src/services/healthCheckService');
const CacheService = require('./src/services/cacheService');
const { CircuitBreakerService } = require('./src/services/circuitBreakerService');
const MiddlewareFactory = require('./src/middleware/middlewareFactory');
const AuthMiddleware = require('./src/middleware/auth');
const TrackingMiddleware = require('./src/middleware/trackingMiddleware');
const RateLimitingService = require('./src/middleware/rateLimiting');
const MetricsService = require('./src/services/metricsService');
const ErrorHandler = require('./src/middleware/errorHandler');
const MessageQueueService = require('./src/services/messageQueueService');
// const EventService = require('./src/services/eventService'); // TODO: Implement EventService
const logger = require('./src/utils/logger');
const { ApolloServer } = require('@apollo/server');
const { expressMiddleware } = require('@as-integrations/express5');
const compression = require('compression');
const depthLimit = require('graphql-depth-limit');
const { createComplexityLimitRule } = require('graphql-validation-complexity');
const typeDefs = require('./src/graphql/typeDefs');
const resolvers = require('./src/graphql/resolvers');
const createLoaders = require('./src/graphql/loaders');
const { authDirectiveTransformer, logDirectiveTransformer } = require('./src/graphql/directives');


const app = express();
const redisClient = redis.createClient({
    url: `redis://${process.env.REDIS_HOST || 'localhost'}:${process.env.REDIS_PORT || 6379}`,
});

redisClient.on('error', (err) => {
    logger.error('Redis error:', err);
});

redisClient.on('connect', () => {
    logger.info('Connected to Redis');
});

const gateway = new GatewayService({
    app,
    port: process.env.PORT || 3000,
    requestTimeout: parseInt(process.env.REQUEST_TIMEOUT) || 5000,
    allowedOrigins: process.env.ALLOWED_ORIGINS?.split(',') || ['*'],
    consul: {
        host: process.env.CONSUL_HOST || 'localhost',
        port: parseInt(process.env.CONSUL_PORT) || 8500,
    },
});

const cacheService = new CacheService({
    host: process.env.REDIS_HOST || 'localhost',
    port: parseInt(process.env.REDIS_PORT) || 6379,
});

const circuitBreaker = new CircuitBreakerService();
const discovery = new DiscoveryService({
    host: process.env.CONSUL_HOST || 'localhost',
    port: parseInt(process.env.CONSUL_PORT) || 8500,
});

const healthCheck = new HealthCheckService({
    checkInterval: 30000,
    timeout: 5000,
});

const rateLimiter = new RateLimitingService(redisClient);
const messageQueue = new MessageQueueService({
    url: process.env.RABBITMQ_URL || 'amqp://localhost',
});

function setupMiddleware() {
    app.use(MiddlewareFactory.securityMiddleware());
    app.use(MiddlewareFactory.corsMiddleware(
        process.env.ALLOWED_ORIGINS?.split(',') || ['*']
    ));
    app.use(MiddlewareFactory.bodyParserMiddleware());
    app.use(MiddlewareFactory.requestIdMiddleware());
    app.use(MiddlewareFactory.requestLoggingMiddleware());
    app.use(MetricsService.middleware());
    app.use(TrackingMiddleware.track());
    app.use(TrackingMiddleware.performanceMonitoring());
    app.use(AuthMiddleware.verifyJWTOptional);
    app.use(rateLimiter.rateLimit({
        windowMs: parseInt(process.env.RATE_LIMIT_WINDOW) || 60000,
        max: parseInt(process.env.RATE_LIMIT_MAX_REQUESTS) || 100,
    }));
    logger.info('Middleware configured');
}

function registerServices() {
    const servicesConfig = [{
        name: 'order-service',
        url: process.env.ORDER_SERVICE_URL || 'http://localhost:4002',
        health: '/health',
    },
    {
        name: 'user-service',
        url: process.env.USER_SERVICE_URL || 'http://localhost:4001',
        health: '/health',
    },
    {
        name: 'payment-service',
        url: process.env.PAYMENT_SERVICE_URL || 'http://localhost:4003',
        health: '/health',
    },
    {
        name: 'partner-service',
        url: process.env.PARTNER_SERVICE_URL || 'http://localhost:4004',
        health: '/health',
    },
    {
        name: 'inventory-admin-service',
        url: process.env.INVENTORY_ADMIN_SERVICE_URL || 'http://localhost:4005',
        health: '/health',
    },
    ];

    servicesConfig.forEach(({ name, url, health }) => {
        gateway.registerService(name, { url, health, timeout: 5000 });
        healthCheck.registerService(name, `${url}${health}`);
    });
    logger.info('Services registered');
}

// function registerRoutes() {
//     // Removed for pure GraphQL implementation
// }

function setupHealthEndpoints() {
    app.get('/health', (req, res) => {
        res.status(200).json({
            status: 'healthy',
            service: 'Gateway Service',
            timestamp: new Date().toISOString(),
            uptime: process.uptime(),
        });
    });

    app.get('/health/detailed', async (req, res) => {
        try {
            const status = await healthCheck.getHealthStatus();
            const statusCode = status.status === 'healthy' ? 200 : 503;
            res.status(statusCode).json(status);
        } catch (error) {
            logger.error('Health check error:', error);
            res.status(500).json({ error: 'Health check failed' });
        }
    });

    logger.info('Health endpoints configured');
}

function setupMetricsEndpoint() {
    app.get('/metrics', (req, res) => {
        MetricsService.metricsEndpoint(req, res);
    });

    logger.info('Metrics endpoint configured');
}

const { ApolloGateway, IntrospectionQuery, RemoteGraphQLDataSource } = require('@apollo/gateway');

async function setupGraphQL() {
    try {
        const gateway = new ApolloGateway({
            serviceList: [
                { name: 'user-service', url: process.env.USER_SERVICE_URL || 'http://localhost:4001/graphql' },
                { name: 'order-service', url: process.env.ORDER_SERVICE_URL || 'http://localhost:4002/graphql' },
                { name: 'inventory-admin-service', url: process.env.INVENTORY_ADMIN_SERVICE_URL || 'http://localhost:4005/graphql' },
            ],
            buildService({ name, url }) {
                return new RemoteGraphQLDataSource({
                    url,
                    willSendRequest({ request, context }) {
                        if (context.req && context.req.headers && context.req.headers.authorization) {
                            request.http.headers.set('authorization', context.req.headers.authorization);
                        }
                    }
                });
            }
        });

        const server = new ApolloServer({
            gateway,
            validationRules: [
                depthLimit(5),
                createComplexityLimitRule(1000, {
                    onCost: (cost) => console.log('Query cost:', cost)
                })
            ],
        });
        await server.start();
        app.use('/graphql', expressMiddleware(server, {
            context: async ({ req }) => {
                const userAgent = req.headers['user-agent'] || '';
                const isMobile = /mobile/i.test(userAgent);

                return {
                    req,
                    user: req.user,
                    clientInfo: {
                        device: isMobile ? 'MOBILE' : 'WEB',
                        version: req.headers['x-app-version'] || '1.0.0'
                    }
                };
            },
        }));
        logger.info('GraphQL Gateway configured with Apollo Federation');
    } catch (error) {
        logger.error('Error setting up GraphQL Gateway:', error);
        throw error;
    }
}

function setupErrorHandling() {
    app.use((req, res) => {
        ErrorHandler.notFound(req, res);
    });

    app.use((err, req, res, next) => {
        ErrorHandler.handle(err, req, res, next);
    });

    logger.info('Error handling configured');
}

async function startServices() {
    try {
        await redisClient.connect();
        logger.info('Connected to Redis');

        await messageQueue.connect();
        logger.info('Message queue connected');

        healthCheck.startPeriodicChecks();
        logger.info('Health checks started');

        const serviceName = process.env.SERVICE_NAME || 'gateway-service';
        const servicePort = parseInt(process.env.PORT) || 3000;
        const serviceHost = process.env.SERVICE_HOST || 'localhost';

        await discovery.registerService(serviceName, servicePort, serviceHost);
        logger.info(`Service ${serviceName} registered with discovery`);
    } catch (error) {
        logger.warn('Error starting optional services (Redis/RabbitMQ/Consul). Service will continue in degraded mode.', error.message);
        // Do not exit, allow the gateway to start and listen on port
    }
}

async function start() {
    try {
        setupMiddleware();
        registerServices();
        setupHealthEndpoints();
        setupMetricsEndpoint();
        await setupGraphQL();
        setupErrorHandling();

        await startServices();

        // gateway.setupRouting(); // Removed for pure GraphQL implementation

        const port = parseInt(process.env.PORT) || 3000;
        app.listen(port, () => {
            logger.info(`🚀 Gateway Service started on port ${port}`);
            console.log(`
╔════════════════════════════════════════╗
║   Gateway Service Running               ║
╠════════════════════════════════════════╣
║ Port:     ${port}                           ║
║ Env:      ${process.env.NODE_ENV || 'development'}                  ║
║ Status:   ✓ Ready                      ║
╚════════════════════════════════════════╝
      `);
        });
    } catch (error) {
        logger.error('Failed to start server:', error);
        process.exit(1);
    }
}

function setupGracefulShutdown() {
    process.on('SIGTERM', async () => {
        logger.info('SIGTERM received, shutting down gracefully...');

        try {
            await messageQueue.close();
            logger.info('Message queue closed');
        } catch (error) {
            logger.error('Error closing message queue:', error);
        }

        process.exit(0);
    });

    process.on('SIGINT', async () => {
        logger.info('SIGINT received, shutting down gracefully...');

        try {
            await messageQueue.close();
            logger.info('Message queue closed');
        } catch (error) {
            logger.error('Error closing message queue:', error);
        }

        process.exit(0);
    });
}

setupGracefulShutdown();
start();

module.exports = { app, gateway };