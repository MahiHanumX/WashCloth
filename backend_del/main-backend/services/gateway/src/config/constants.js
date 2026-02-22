const API_CONSTANTS = {
    HTTP: {
        OK: 200,
        CREATED: 201,
        ACCEPTED: 202,
        NO_CONTENT: 204,
        BAD_REQUEST: 400,
        UNAUTHORIZED: 401,
        FORBIDDEN: 403,
        NOT_FOUND: 404,
        CONFLICT: 409,
        UNPROCESSABLE: 422,
        TOO_MANY_REQUESTS: 429,
        INTERNAL_ERROR: 500,
        NOT_IMPLEMENTED: 501,
        SERVICE_UNAVAILABLE: 503,
    },

    ERRORS: {
        INVALID_REQUEST: 'INVALID_REQUEST',
        UNAUTHORIZED: 'UNAUTHORIZED',
        FORBIDDEN: 'FORBIDDEN',
        NOT_FOUND: 'NOT_FOUND',
        CONFLICT: 'CONFLICT',
        VALIDATION_ERROR: 'VALIDATION_ERROR',
        RATE_LIMIT_EXCEEDED: 'RATE_LIMIT_EXCEEDED',
        SERVICE_UNAVAILABLE: 'SERVICE_UNAVAILABLE',
        TIMEOUT: 'TIMEOUT',
        INTERNAL_ERROR: 'INTERNAL_ERROR',
    },

    ROLES: {
        ADMIN: 'admin',
        USER: 'user',
        GUEST: 'guest',
        SUPPORT: 'support',
    },

    SCOPES: {
        READ: 'read',
        WRITE: 'write',
        DELETE: 'delete',
        ADMIN: 'admin',
    },

    CACHE: {
        USER_PREFIX: 'user:',
        ORDER_PREFIX: 'order:',
        PARTNER_PREFIX: 'partner:',
        SESSION_PREFIX: 'session:',
    },

    MESSAGE_TYPES: {
        ORDER_CREATED: 'order.created',
        ORDER_UPDATED: 'order.updated',
        ORDER_DELETED: 'order.deleted',
        USER_CREATED: 'user.created',
        USER_UPDATED: 'user.updated',
        PAYMENT_PROCESSED: 'payment.processed',
    },

    QUEUES: {
        ORDERS: 'orders',
        USERS: 'users',
        PAYMENTS: 'payments',
        NOTIFICATIONS: 'notifications',
    },

    PAGINATION: {
        DEFAULT_PAGE: 1,
        DEFAULT_LIMIT: 20,
        MAX_LIMIT: 100,
    },

    HEADERS: {
        CONTENT_TYPE: 'Content-Type',
        AUTHORIZATION: 'Authorization',
        X_REQUEST_ID: 'X-Request-ID',
        X_API_KEY: 'X-API-Key',
        X_RATE_LIMIT: 'X-RateLimit-Limit',
        X_RATE_LIMIT_REMAINING: 'X-RateLimit-Remaining',
        X_RATE_LIMIT_RESET: 'X-RateLimit-Reset',
    },

    TIMEOUTS: {
        SHORT: 2000,
        MEDIUM: 5000,
        LONG: 15000,
        HEALTH_CHECK: 5000,
    },

    RETRY: {
        MAX_ATTEMPTS: 3,
        INITIAL_DELAY: 100,
        MAX_DELAY: 10000,
    },
};

module.exports = API_CONSTANTS;