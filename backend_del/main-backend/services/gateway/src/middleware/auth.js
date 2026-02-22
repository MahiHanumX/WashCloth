const jwt = require('jsonwebtoken');
const winston = require('winston');
const logger = winston.createLogger({
    level: 'info',
    format: winston.format.json(),
    transports: [new winston.transports.Console()],
});
class AuthMiddleware {
    /**
     * JWT verification middleware
     */
    static verifyJWT(req, res, next) {
        try {
            const authHeader = req.headers.authorization;
            if (!authHeader) {
                return res.status(401).json({
                    error: 'Missing authorization header',
                });
            }
            const token = authHeader.replace('Bearer ', '');
            const decoded = jwt.verify(token, process.env.JWT_SECRET);
            req.user = decoded;
            logger.info(`User authenticated: ${decoded.id}`);
            next();
        } catch (error) {
            logger.warn(`Authentication failed: ${error.message}`);
            res.status(401).json({
                error: 'Invalid token',
                message: error.message,
            });
        }
    }
    /**
     * Optional JWT verification (doesn't fail if missing)
     */
    static verifyJWTOptional(req, res, next) {
        try {
            const authHeader = req.headers.authorization;
            if (authHeader) {
                const token = authHeader.replace('Bearer ', '');
                const decoded = jwt.verify(token, process.env.JWT_SECRET);
                req.user = decoded;
            }
            next();
        } catch (error) {
            logger.warn(`Optional authentication failed: ${error.message}`);
            next(); // Continue even if token is invalid
        }
    }
    /**
     * API key authentication
     */
    static verifyAPIKey(req, res, next) {
        const apiKey = req.headers['x-api-key'];
        if (!apiKey) {
            return res.status(401).json({
                error: 'Missing API key',
            });
        }
        // Validate API key (in production, check against database)
        const validApiKeys = process.env.VALID_API_KEYS?.split(',') || [];
        if (!validApiKeys.includes(apiKey)) {
            return res.status(401).json({
                error: 'Invalid API key',
            });
        }
        req.apiKey = apiKey;
        logger.info(`API key autthenticated: ${apiKey}`);
        next();
    }
    /**
     * Role-based access control
     */
    static requireRole(...roles) {
        return (req, res, next) => {
            if (!req.user) {
                return res.status(401).json({
                    error: 'User not authenticated',
                });
            }
            if (!req.user.roles || !req.user.roles.some((role) => roles.includes(role))) {
                return res.status(403).json({
                    error: 'Insufficient permissions',
                    required: roles,
                    have: req.user.roles || [],
                });
            }
            logger.info(`Role check passed for user ${req.user.id}: ${roles.join(', ')}`);
            next();
        };
    }
    /**
     * Scope-based access control
     */
    static requireScope(...scopes) {
        return (req, res, next) => {
            if (!req.user) {
                return res.status(401).json({
                    error: 'User not authenticated',
                });
            }
            if (!req.user.scopes || !req.user.scopes.some((scope) => scopes.includes(scope))) {
                return res.status(403).json({
                    error: 'Insufficient scopes',
                    required: scopes,
                    have: req.user.scopes || [],
                });
            }
            logger.info(`Scope check passed for user ${req.user.id}: ${scopes.join(', ')}`);
            next();
        };
    }
}
module.exports = AuthMiddleware;