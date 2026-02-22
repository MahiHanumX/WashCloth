class AppError extends Error {
    constructor(message, statusCode) {
        super(message);
        this.statusCode = statusCode;
        this.isOperational = true;
    }
}

class ValidationError extends AppError {
    constructor(message) {
        super(message, 400);
    }
}

class AuthenticationError extends AppError {
    constructor(message) {
        super(message, 401);
    }
}

class NotFoundError extends AppError {
    constructor(message) {
        super(message, 404);
    }
}

class ErrorFactory {
    static createError(type, message) {
        switch (type) {
            case 'VALIDATION':
                return new ValidationError(message);
            case 'AUTH':
                return new AuthenticationError(message);
            case 'NOT_FOUND':
                return new NotFoundError(message);
            default:
                return new AppError(message, 500);
        }
    }
}

module.exports = { ErrorFactory, AppError };
