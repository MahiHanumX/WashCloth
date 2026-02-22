const request = require('supertest');
const express = require('express');
const { ApolloServer } = require('@apollo/server');
const { expressMiddleware } = require('@as-integrations/express5');
const typeDefs = require('../src/graphql/typeDefs');
const resolvers = require('../src/graphql/resolvers');

describe('User Service GraphQL', () => {
    let app;
    let server;

    beforeAll(async () => {
        app = express();
        app.use(express.json());

        server = new ApolloServer({
            typeDefs,
            resolvers,
        });

        await server.start();
        app.use('/graphql', expressMiddleware(server));
    });

    afterAll(async () => {
        await server.stop();
    });

    it('should return health status', async () => {
        const response = await request(app)
            .post('/graphql')
            .send({
                query: '{ health }'
            });

        expect(response.status).toBe(200);
        expect(response.body.data.health).toBe('User Service is up and running');
    });
});
