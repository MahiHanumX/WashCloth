const config = {
    node_env: process.env.NODE_ENV || 'development',
    port: parseInt(process.env.PORT) || 3000,
    log_level: process.env.LOG_LEVEL || 'info',

    service: {
        name: process.env.SERVICE_NAME || 'gateway-service',
        version: process.env.SERVICE_VERSION || '1.0.0',
        host: process.env.SERVICE_HOST || 'localhost',
        port: parseInt(process.env.SERVICE_PORT) || 3000,
    },

    consul: {
        host: process.env.CONSUL_HOST || 'localhost',
        port: parseInt(process.env.CONSUL_PORT) || 8500,
        datacenter: process.env.CONSUL_DATACENTER || 'dc1',
    },

    redis: {
        host: process.env.REDIS_HOST || 'localhost',
        port: parseInt(process.env.REDIS_PORT) || 6379,
        db: parseInt(process.env.REDIS_DB) || 0,
    },

    rabbitmq: {
        url: process.env.RABBITMQ_URL || 'amqp://localhost',
    },

    services: {
        order: process.env.ORDER_SERVICE_URL || 'http://localhost:3001',
        user: process.env.USER_SERVICE_URL || 'http://localhost:3002',
        payment: process.env.PAYMENT_SERVICE_URL || 'http://localhost:3003',
        partner: process.env.PARTNER_SERVICE_URL || 'http://localhost:3004',
    },

    request: {
        timeout: parseInt(process.env.REQUEST_TIMEOUT) || 5000,
        retries: parseInt(process.env.REQUEST_RETRIES) || 3,
        max_size: process.env.MAX_REQUEST_SIZE || '50mb',
    },

    auth: {
        jwt_secret: process.env.JWT_SECRET,
        jwt_algorithm: process.env.JWT_ALGORITHM || 'HS256',
        jwt_expiry: process.env.JWT_EXPIRY || '24h',
        api_key_validation: process.env.API_KEY_VALIDATION === 'true',
    },

    cors: {
        allowed_origins: (process.env.ALLOWED_ORIGINS || '*').split(','),
        credentials: true,
    },

    rate_limit: {
        window: parseInt(process.env.RATE_LIMIT_WINDOW) || 60000,
        max_requests: parseInt(process.env.RATE_LIMIT_MAX_REQUESTS) || 100,
        enabled: process.env.RATE_LIMIT_ENABLED === 'true',
    },

    cache: {
        enabled: process.env.CACHE_ENABLED === 'true',
        ttl: parseInt(process.env.CACHE_TTL) || 3600,
        max_size: parseInt(process.env.CACHE_MAX_SIZE) || 1000,
    },

    logging: {
        file_path: process.env.LOG_FILE_PATH || './logs/combined.log',
        error_file_path: process.env.LOG_ERROR_FILE_PATH || './logs/error.log',
        dir: process.env.LOG_DIR || './logs',
    },

    features: {
        circuit_breaker: process.env.ENABLE_CIRCUIT_BREAKER === 'true',
        health_checks: process.env.ENABLE_HEALTH_CHECKS === 'true',
        monitoring: process.env.ENABLE_MONITORING === 'true',
        caching: process.env.ENABLE_CACHING === 'true',
        rate_limiting: process.env.ENABLE_RATE_LIMITING === 'true',
    },

    metrics: {
        enabled: process.env.METRICS_ENABLED === 'true',
        port: parseInt(process.env.METRICS_PORT) || 9090,
    },

    circuit_breaker: {
        failure_threshold: parseInt(process.env.CIRCUIT_BREAKER_FAILURE_THRESHOLD) || 5,
        success_threshold: parseInt(process.env.CIRCUIT_BREAKER_SUCCESS_THRESHOLD) || 2,
        timeout: parseInt(process.env.CIRCUIT_BREAKER_TIMEOUT) || 60000,
    },

    health_check: {
        interval: parseInt(process.env.HEALTH_CHECK_INTERVAL) || 30000,
        timeout: parseInt(process.env.HEALTH_CHECK_TIMEOUT) || 5000,
    },
};

module.exports = config;