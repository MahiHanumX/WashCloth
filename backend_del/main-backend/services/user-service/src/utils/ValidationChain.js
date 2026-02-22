/**
 * Chain of Responsibility Pattern: Processes a request through a series of handlers.
 */

class ValidationHandler {
    constructor() {
        this.nextHandler = null;
    }

    setNext(handler) {
        this.nextHandler = handler;
        return handler;
    }

    async handle(request) {
        if (this.nextHandler) {
            return await this.nextHandler.handle(request);
        }
        return true;
    }
}

class RequiredFieldsHandler extends ValidationHandler {
    async handle(request) {
        if (!request.email || !request.password) {
            throw new Error('Email and password are required');
        }
        return await super.handle(request);
    }
}

class EmailFormatHandler extends ValidationHandler {
    async handle(request) {
        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        if (!emailRegex.test(request.email)) {
            throw new Error('Invalid email format');
        }
        return await super.handle(request);
    }
}

class PasswordStrengthHandler extends ValidationHandler {
    async handle(request) {
        if (request.password.length < 8) {
            throw new Error('Password must be at least 8 characters');
        }
        return await super.handle(request);
    }
}

module.exports = {
    RequiredFieldsHandler,
    EmailFormatHandler,
    PasswordStrengthHandler
};
