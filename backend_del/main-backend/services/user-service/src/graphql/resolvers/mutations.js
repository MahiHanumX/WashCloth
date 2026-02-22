const AuthService = require('../../services/AuthService');
const AuthFacade = require('../../services/AuthFacade');
const CustomerCommandService = require('../../services/CustomerCommandService');

const mutations = {
    register: async (_, { input }) => await AuthFacade.registerUser(input),
    login: async (_, { input }) => await AuthFacade.login(input),
    refreshToken: async (_, { token }) => await AuthFacade.refreshToken(token),

    // OTP Mutations
    sendOTP: async (_, { phone }) => await AuthFacade.sendOTP(phone),
    verifyOTP: async (_, { phone, code, input }) => await AuthFacade.loginWithOTP(phone, code, input),

    updateProfile: async (_, args, { user }) => {
        if (!user) throw new Error('Unauthorized');
        return await CustomerCommandService.updateProfile(user.id, args);
    },

    createAddress: async (_, { input }, { user }) => {
        if (!user) throw new Error('Unauthorized');
        return await CustomerCommandService.createAddress(user.id, input);
    },
    updateAddress: async (_, { id, input }) => await CustomerCommandService.updateAddress(id, input),
    deleteAddress: async (_, { id }) => await CustomerCommandService.deleteAddress(id),
    setDefaultAddress: async (_, { id }, { user }) => {
        if (!user) throw new Error('Unauthorized');
        return await CustomerCommandService.setDefaultAddress(user.id, id);
    },
};

module.exports = mutations;
