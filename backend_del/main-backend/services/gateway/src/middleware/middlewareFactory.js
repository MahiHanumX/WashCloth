const winston = require('winston');
const helmet = require('helmet');
const cors = require('cors');
const morgan = require('morgan');
const express = require('express');
const { v4: uuidv4 } = require('uuid');

const logger = winston.createLogger({
    level: 'info',
    format: winston.format.json(),
    transports: [new winston.transports.Console()],
});
class MiddlewareFactory {
    static securityMiddleware() {
        return helmet({
            contentSecurityPolicy: {
                directives: {
                    defaultSrc: ["'self'"],
                    styleSrc: ["'self'", "'unsafe-inline'"],
                    scriptSrc: ["'self'"],
                    imgSrc: ["'self'", 'data:', 'https:'],
                },
            },
            hsts: {
                maxAge: 31536000,
                includeSubDomains: true,
            },
        });
    }

    static corsMiddleware(allowedOrigins = ['*']) {
        // If wildcard is present, allow all origins by reflecting the request origin
        // This is necessary because 'Access-Control-Allow-Origin: *' cannot be used with 'Access-Control-Allow-Credentials: true'
        const origin = allowedOrigins.includes('*') ? true : allowedOrigins;

        return cors({
            origin: origin,
            credentials: true,
            methods: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH', 'OPTIONS'],
            allowedHeaders: ['Content-Type', 'Authorization', 'X-Requested-With', 'apollo-require-preflight'],
            maxAge: 86400,
        });
    }

    static requestLoggingMiddleware() {
        return morgan(
            ':remote-addr - :remote-user [:date[clf]] ":method :url HTTP/:http-version" :status', {
            stream: {
                write: (message) => logger.info(message.trim()),
            },
        }
        );
    }


    static requestIdMiddleware() {
        return (req, res, next) => {
            req.id = req.headers['x-request-id'] || uuidv4();
            req.startTime = Date.now();
            res.setHeader('X-Request-ID', req.id);
            next();
        };
    }

    static bodyParserMiddleware() {
        return [
            express.json({ limit: '50mb' }),
            express.urlencoded({ limit: '50mb', extended: true }),
        ];
    }


    static rateLimitMiddleware(config = {}) {
        const {
            windowMs = 15 * 60 * 1000,
            max = 100,
            message = 'Too many requests',
            statusCode = 429,
        } = config;
        return rateLimit({
            windowMs,
            max,
            message,
            statusCode,
            standardHeaders: true,
            legacyHeaders: false,
            skip: (req) => req.path === '/health',
        });
    }
}
module.exports = MiddlewareFactory;