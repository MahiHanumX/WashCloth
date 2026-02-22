const CustomerQueryService = require('../../services/CustomerQueryService');

const queries = {
    me: async (_, __, { user }) => {
        if (!user) throw new Error('Not authenticated');
        return await CustomerQueryService.getCustomerById(user.id);
    },
    getCustomer: async (_, { id }) => {
        return await CustomerQueryService.getCustomerById(id);
    },
    getAddresses: async (_, { type }, { user }) => {
        if (!user) throw new Error('Not authenticated');
        return await CustomerQueryService.getAddresses(user.id, type);
    },
    health: () => "User Service is healthy"
};

module.exports = queries;
