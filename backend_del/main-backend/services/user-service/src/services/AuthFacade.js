const AuthService = require('./AuthService');
const { AuthStrategyContext } = require('./strategies/LoginStrategy');
const UserBuilder = require('../models/builders/UserBuilder');
const { LoggingDecorator } = require('../utils/decorators/ServiceDecorator');
const UserRepository = require('../repositories/UserRepositoryProxy');

// Facade to simplify interactions with the Auth subsystem
class AuthFacade {
    constructor() {
        this.strategyContext = new AuthStrategyContext();
        // Decorate internal service for logging
        this.authService = LoggingDecorator(AuthService, 'AuthService');
    }

    async registerUser(input) {
        // Use Builder for complex creation if needed, or delegate to service which now might use builder internally
        // For now, we keep the original register but could refactor it to use Builder here.
        return await this.authService.register(input);
    }

    async login(input) {
        // Decide strategy
        const strategyType = 'PASSWORD';
        const strategy = this.strategyContext.getStrategy(strategyType);

        // Execute strategy to get user
        const user = await strategy.authenticate(input);

        // Generate tokens (still helper in service)
        return await this.authService.generateTokensForUser(user);
    }

    async loginWithOTP(phone, code, userData) {
        const strategy = this.strategyContext.getStrategy('OTP');
        const user = await strategy.authenticate({ phone, code, userData });
        return await this.authService.generateTokensForUser(user);
    }

    async sendOTP(phone) {
        return await this.authService.sendOTP(phone);
    }

    async refreshToken(token) {
        return await this.authService.refreshToken(token);
    }
}

module.exports = new AuthFacade();
