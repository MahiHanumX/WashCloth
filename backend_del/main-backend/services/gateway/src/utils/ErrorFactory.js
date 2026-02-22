class AppError extends Error {
    constructor(message, statusCode) {
        super(message);
        this.statusCode = statusCode;
        this.isOperational = true;
    }
}

class UpstreamError extends AppError {
    constructor(serviceName, originalError) {
        super(`Upstream service ${serviceName} failed: ${originalError}`, 502);
    }
}

class ServiceUnavailableError extends AppError {
    constructor(serviceName) {
        super(`Service ${serviceName} is unavailable`, 503);
    }
}

class RateLimitError extends AppError {
    constructor() {
        super('Too many requests, please try again later.', 429);
    }
}

class AuthError extends AppError {
    constructor(message = 'Unauthorized') {
        super(message, 401);
    }
}

class ErrorFactory {
    static createError(type, ...args) {
        switch (type) {
            case 'UPSTREAM':
                return new UpstreamError(...args);
            case 'SERVICE_UNAVAILABLE':
                return new ServiceUnavailableError(...args);
            case 'RATE_LIMIT':
                return new RateLimitError();
            case 'AUTH':
                return new AuthError(...args);
            default:
                return new AppError(args[0] || 'Internal Server Error', 500);
        }
    }
}

module.exports = { ErrorFactory, AppError };
