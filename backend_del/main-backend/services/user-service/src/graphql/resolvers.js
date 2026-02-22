const { DateTimeResolver, JSONResolver } = require('graphql-scalars');
const AuthService = require('../services/AuthService');
const CustomerQueryService = require('../services/CustomerQueryService');
const CustomerCommandService = require('../services/CustomerCommandService');

const resolvers = {
    DateTime: DateTimeResolver,
    JSON: JSONResolver,

    SearchResult: {
        __resolveType(obj) {
            if (obj.email) return 'Customer';
            if (obj.addressLine1 || obj.building) return 'Address';
            return null;
        }
    },
    Query: {
        me: async (_, __, context) => {
            if (!context.user) return null;
            return await CustomerQueryService.getCustomerById(context.user.id);
        },
        getCustomer: async (_, { id }) => await CustomerQueryService.getCustomerById(id),
        getAddresses: async (_, { type }, context) => {
            if (!context.user) throw new Error('Unauthorized');
            return await CustomerQueryService.getAddresses(context.user.id, type);
        },
        health: () => 'User Service is up and running',
    },
    Customer: {
        addresses: async (parent, { type }) => await CustomerQueryService.getAddresses(parent.id, type),
    },
    CustomerAuthResult: {
        __resolveReference: async (reference) => await AuthService.resolveAuthToken(reference)
    },
    Mutation: {
        register: async (_, { input }) => await AuthService.register(input),
        login: async (_, { input }) => await AuthService.login(input.email, input.password),
        refreshToken: async (_, { token }) => await AuthService.refreshToken(token),

        updateProfile: async (_, args, context) => {
            if (!context.user) throw new Error('Unauthorized');
            return await CustomerCommandService.updateProfile(context.user.id, args);
        },

        sendOTP: async (_, { phone }) => await AuthService.sendOTP(phone),
        verifyOTP: async (_, { phone, code, input }) => await AuthService.verifyOTP(phone, code, input),

        createAddress: async (_, { input }, context) => {
            if (!context.user) throw new Error('Unauthorized');
            return await CustomerCommandService.createAddress(context.user.id, input);
        },
        updateAddress: async (_, { id, input }) => await CustomerCommandService.updateAddress(id, input),
        deleteAddress: async (_, { id }) => await CustomerCommandService.deleteAddress(id),
        setDefaultAddress: async (_, { id }, context) => {
            if (!context.user) throw new Error('Unauthorized');
            return await CustomerCommandService.setDefaultAddress(context.user.id, id);
        },
    },
};

module.exports = resolvers;
