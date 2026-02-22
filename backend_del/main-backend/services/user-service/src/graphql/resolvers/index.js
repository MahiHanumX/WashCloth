const { DateTimeResolver, JSONResolver } = require('graphql-scalars');
const queries = require('./queries');
const mutations = require('./mutations');
const CustomerQueryService = require('../../services/CustomerQueryService');

const resolvers = {
    DateTime: DateTimeResolver,
    JSON: JSONResolver,

    Query: queries,
    Mutation: mutations,

    Customer: {
        addresses: async (parent, { type }) => await CustomerQueryService.getAddresses(parent.id, type),
    }
};

module.exports = resolvers;
