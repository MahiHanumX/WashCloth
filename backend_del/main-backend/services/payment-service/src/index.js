require('dotenv').config();
const express = require('express');
const { ApolloServer } = require('@apollo/server');
const { expressMiddleware } = require('@as-integrations/express5');
const mongoose = require('mongoose');
const { createServer } = require('http');
const { ApolloServer } = require('@apollo/server');
const { expressMiddleware } = require('@apollo/server/express4');
const { ApolloServerPluginDrainHttpServer } = require('@apollo/server/plugin/drainHttpServer');
const { makeExecutableSchema } = require('@graphql-tools/schema');
const { WebSocketServer } = require('ws');
const { useServer } = require('graphql-ws/lib/use/ws');
const express = require('express');
const mongoose = require('mongoose');
const jwt = require('jsonwebtoken');
const typeDefs = require('./graphql/typeDefs');
const resolvers = require('./graphql/resolvers');
const createLoaders = require('./graphql/loaders');
const logger = require('./utils/logger');
const discovery = require('./utils/discovery');

async function startServer() {
    const app = express();
    const httpServer = createServer(app);
    const port = process.env.PORT || 4003;

    try {
        const mongoUrl = process.env.MONGODB_URL || 'mongodb://localhost:27017/payment-service';
        await mongoose.connect(mongoUrl);
        logger.info(`Connected to MongoDB at ${mongoUrl}`);
    } catch (err) {
        logger.error('MongoDB connection error:', err);
        process.exit(1);
    }

    const schema = makeExecutableSchema({ typeDefs, resolvers });

    const wsServer = new WebSocketServer({
        server: httpServer,
        path: '/graphql',
    });

    const serverCleanup = useServer({ schema }, wsServer);

    const server = new ApolloServer({
        schema,
        plugins: [
            ApolloServerPluginDrainHttpServer({ httpServer }),
            {
                async serverWillStart() {
                    return {
                        async drainServer() {
                            await serverCleanup.dispose();
                        },
                    };
                },
            },
        ],
        formatError: (formattedError, error) => {
            logger.error('GraphQL Error:', error);
            return formattedError;
        }
    });

    await server.start();

    app.use(express.json());
    app.use('/graphql', expressMiddleware(server, {
        context: async ({ req }) => {
            const token = req.headers.authorization?.replace('Bearer ', '');
            let user = null;
            if (token) {
                try {
                    const decoded = jwt.verify(token, process.env.JWT_SECRET || 'your-secret-key');
                    user = { id: decoded.customerId };
                } catch (err) {
                    logger.warn('Invalid token attempt');
                }
            }
            return { user, logger, loaders: createLoaders() };
        },
    }));

    app.get('/health', (req, res) => res.status(200).json({ status: 'UP', service: 'payment-service' }));

    httpServer.listen(port, async () => {
        logger.info(`Payment Service running at http://localhost:${port}/graphql`);
        await discovery.register();
    });

    const shutdown = async () => {
        await discovery.deregister();
        httpServer.close(() => {
            mongoose.connection.close(false, () => {
                logger.info('Payment Service closed');
                process.exit(0);
            });
        });
    };

    process.on('SIGTERM', shutdown);
    process.on('SIGINT', shutdown);
}

startServer();
