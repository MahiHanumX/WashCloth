const typeDefs = require('./schema');
const resolvers = require('./resolvers');
const context = require('./context');
const plugins = require('./plugins');
const { pubsub } = require('./pubsub');

module.exports = {
    typeDefs,
    resolvers,
    context,
    plugins,
    pubsub
};
