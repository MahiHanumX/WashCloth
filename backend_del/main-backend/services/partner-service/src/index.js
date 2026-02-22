const { createServer } = require('http');
const { ApolloServer } = require('@apollo/server');
const { expressMiddleware } = require('@apollo/server/express4');
const { ApolloServerPluginDrainHttpServer } = require('@apollo/server/plugin/drainHttpServer');
const { makeExecutableSchema } = require('@graphql-tools/schema');
const express = require('express');
const mongoose = require('mongoose');
const typeDefs = require('./graphql/typeDefs');
const resolvers = require('./graphql/resolvers');
const logger = require('./utils/logger');
const discovery = require('./utils/discovery');

async function startServer() {
    const app = express();
    const httpServer = createServer(app);
    const port = process.env.PORT || 4004;

    try {
        const mongoUrl = process.env.MONGODB_URL || 'mongodb://localhost:27017/partner-service';
        await mongoose.connect(mongoUrl);
        logger.info(`Connected to MongoDB at ${mongoUrl}`);
    } catch (err) {
        logger.error('MongoDB connection error:', err);
        process.exit(1);
    }

    const schema = makeExecutableSchema({ typeDefs, resolvers });

    const server = new ApolloServer({
        schema,
        plugins: [ApolloServerPluginDrainHttpServer({ httpServer })],
        formatError: (formattedError, error) => {
            logger.error('GraphQL Error:', error);
            return formattedError;
        }
    });

    await server.start();

    app.use(express.json());
    app.use('/graphql', expressMiddleware(server, {
        context: async ({ req }) => ({
            logger,
            headers: req.headers
        }),
    }));

    app.get('/health', (req, res) => res.status(200).json({ status: 'UP', service: 'partner-service' }));

    httpServer.listen(port, async () => {
        logger.info(`Partner Service running at http://localhost:${port}/graphql`);
        await discovery.register();
    });

    const shutdown = async () => {
        await discovery.deregister();
        httpServer.close(() => {
            mongoose.connection.close(false, () => {
                logger.info('Partner Service closed');
                process.exit(0);
            });
        });
    };

    process.on('SIGTERM', shutdown);
    process.on('SIGINT', shutdown);
}

startServer();
