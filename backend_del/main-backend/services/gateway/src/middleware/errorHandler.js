// src/middleware/errorHandler.js
const winston = require('winston');
const logger = winston.createLogger({
    level: 'info',
    format: winston.format.json(),
    transports: [
        new winston.transports.File({ filename: 'logs/error.log', level: 'error' }),
        new winston.transports.Console(),
    ],
})
class ErrorHandler {
    /**
     * Error handling middleware
     */
    static handle(err, req, res, next) {
        const duration = Date.now() - req.startTime;

        const code = err.code || 'INTERNAL_ERROR';
        const status = err.status || 500;
        const isProduction = process.env.NODE_ENV === 'production';
        const message = (status === 500 && isProduction) ? 'Internal Server Error' : err.message || 'Internal server error';

        const errorResponse = {
            error: {
                code: code,
                message: message,
                status: status,
                details: err.details || {},
                timestamp: new Date().toISOString(),
                requestId: req.headers['x-request-id'] || req.id, // Use x-request-id if available, fallback to req.id
            },
        };
        // Log error
        logger.error(`Request failed: ${req.method} ${req.path}`, {
            ...errorResponse.error,
            duration: `${duration}ms`,
            stack: process.env.NODE_ENV === 'development' ? err.stack : undefined,
        });
        const statusCode = err.status || 500;
        res.status(statusCode).json(errorResponse);
    }
    /**
     * 404 handler
     */
    static notFound(req, res) {
        res.status(404).json({
            error: {
                code: 'NOT_FOUND',
                message: 'Route not found',
                path: req.path,
                method: req.method,
            },
        });
    }
}
module.exports = ErrorHandler;