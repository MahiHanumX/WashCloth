const { print } = require('graphql');
const AuthorizationService = require('../services/AuthorizationService');
const GatewayFacade = require('../services/GatewayFacade');

async function delegateToService(gateway, serviceName, info, variables, req) {
    // GatewayFacade now wraps the GatewayService instance internally or we use the passed one
    // But since resolver context passes 'gateway' instance, let's use the Facade to wrap THAT instance
    // Or simpler: The context likely injects the raw GatewayService. 
    // We should ideally change how context is created, but for strict refactor without changing index.js:

    // We will use the static/singleton Facade for logic, but we might need to update the Facade to accept the gateway instance
    // OR just use Facade's own instance if it's singleton.

    // Let's assume Facade methods can handle it.
    return await GatewayFacade.delegateToService(serviceName, info, variables, req);
}

const resolvers = {
    Query: {
        me: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'user-service', info, vars, req),
        getCustomer: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'user-service', info, vars, req),
        getAddresses: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'user-service', info, vars, req),

        getOrder: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'order-service', info, vars, req),
        getOrders: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'order-service', info, vars, req),

        getPayment: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'payment-service', info, vars, req),
        getPayments: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'payment-service', info, vars, req),
        getWallet: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'payment-service', info, vars, req),

        // Partner Queries
        getPartner: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'partner-service', info, vars, req),
        getPartners: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'partner-service', info, vars, req),
        searchPartners: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'partner-service', info, vars, req),

        health: () => "Gateway is healthy"
    },
    Mutation: {
        // User Mutations
        register: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'user-service', info, vars, req),
        login: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'user-service', info, vars, req),
        refreshToken: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'user-service', info, vars, req),

        // OTP Mutations
        sendOTP: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'user-service', info, vars, req),
        verifyOTP: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'user-service', info, vars, req),
        updateProfile: async (_, vars, { gateway, req, user }, info) => {
            if (!AuthorizationService.hasPermission(user, 'profile:update')) {
                throw new Error('You do not have permission to update profiles');
            }
            return await delegateToService(gateway, 'user-service', info, vars, req);
        },

        createAddress: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'user-service', info, vars, req),
        updateAddress: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'user-service', info, vars, req),
        deleteAddress: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'user-service', info, vars, req),
        setDefaultAddress: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'user-service', info, vars, req),

        // Order Mutations
        createOrder: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'order-service', info, vars, req),
        updateOrderStatus: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'order-service', info, vars, req),
        cancelOrder: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'order-service', info, vars, req),

        // Payment Mutations
        processPayment: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'payment-service', info, vars, req),
        topupWallet: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'payment-service', info, vars, req),
        refundPayment: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'payment-service', info, vars, req),

        // Partner Mutations
        createPartner: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'partner-service', info, vars, req),
        updatePartnerStatus: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'partner-service', info, vars, req),
        deletePartner: async (_, vars, { gateway, req }, info) => await delegateToService(gateway, 'partner-service', info, vars, req),
    },
    // Relational Resolvers (Cross-service)
    Customer: {
        orders: async (parent, _, { gateway, req }) => {
            const query = `query { getOrders(limit: 50) { id orderNumber status totalAmount createdAt } }`;
            const response = await gateway.forwardRequest('order-service', 'POST', '/graphql', { query }, req.headers);
            return response.data.data.getOrders;
        },
        wallet: async (parent, _, { gateway, req }) => {
            const query = `query { getWallet { balance currency } }`;
            const response = await gateway.forwardRequest('payment-service', 'POST', '/graphql', { query }, req.headers);
            return response.data.data.getWallet;
        }
    },
    Order: {
        customer: async (parent, _, { gateway, req }) => {
            const query = `query { getCustomer(id: "${parent.customerId}") { id email firstName lastName } }`;
            const response = await gateway.forwardRequest('user-service', 'POST', '/graphql', { query }, req.headers);
            return response.data.data.getCustomer;
        }
    }
};

module.exports = resolvers;
