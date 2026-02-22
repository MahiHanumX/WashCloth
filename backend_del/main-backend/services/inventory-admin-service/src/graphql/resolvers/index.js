const adminResolvers = require('./admin');
const inventoryResolvers = require('./inventory');
const categoryResolvers = require('./category');
const supplierResolvers = require('./supplier');
const serviceResolvers = require('./service');
const { mergeResolvers } = require('@graphql-tools/merge');

const resolvers = mergeResolvers([
    adminResolvers,
    inventoryResolvers,
    categoryResolvers,
    supplierResolvers,
    serviceResolvers
]);

module.exports = resolvers;
