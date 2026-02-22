const winston = require('winston');
const logger = winston.createLogger({
    level: 'info',
    format: winston.format.json(),
    transports: [new winston.transports.Console()],
});
class TransformationMiddleware {

    static transformRequest(config = {}) {
        return (reqres, next) => {
            try {
                const { addHeaders = {}, addBody = {}, removeFields = [] } = config;
                // Add headers
                Object.entries(addHeaders).forEach(([key, value]) => {
                    req.headers[key] = typeof value === 'function' ? value(req) : value;
                });
                // Add body fields
                Object.entries(addBody).forEach(([key, value]) => {
                    req.body[key] = typeof value === 'function' ? value(req) : value;
                });
                // Remove fields
                removeFields.forEach((field) => {
                    delete req.body[field];
                });
                logger.debug('Request transformed');
                next();
            } catch (error) {
                logger.error('Request transformation error:', error);
                res.status(400).json({
                    error: 'Invalid request format',
                    message: error.message,
                });
            }
        };
    }
    static transformResponse(config = {}) {
        return (req, res, next) => {
            const originalSend = res.send;
            res.send = function(data) {
                try {
                    let response = data;
                    // Parse JSON if needed
                    if (typeof data === 'string') {
                        response = JSON.parse(data);
                    }
                    // Add metadata
                    if (config.addMetadata) {
                        response = {
                            data: response,
                            meta: {
                                timestamp: new Date().toISOString(),
                                requestId: req.id,
                            },
                        };
                    }
                    if (config.envelope) {
                        response = {
                            [config.envelope]: response,
                        };
                    }
                    // Convert back to string if needed
                    const result = typeof response === 'string' ?
                        response :
                        JSON.stringify(response);

                    logger.debug('Response transformed');

                    return originalSend.call(this, result);
                } catch (error) {
                    logger.error('Response transformation error:', error);
                    return originalSend.call(this, data);
                }
            };
            next();
        };
    }
    static filterFields(config = {}) {
        return (req, res, next) => {
            const originalSend = res.send;
            res.send = function(data) {
                try {
                    let response = data;
                    if (typeof data === 'string') {
                        response = JSON.parse(data);
                    }
                    if (config.include) {
                        // Keep only specified fields
                        response = this.pickFields(response, config.include);
                    } else if (config.exclude) {
                        // Remove specified fields
                        response = this.omitFields(response, config.exclude);
                    }
                    const result = JSON.stringify(response);
                    return originalSend.call(this, result);
                } catch (error) {
                    logger.error('Field filtering error:', error);
                    return originalSend.call(this, data);
                }
            };
            next();
        };
    }
    static pickFields(obj, fields) {
            if (Array.isArray(obj)) {
                return obj.map((item) => this.pickFields(item, fields));
            }
            if (typeof obj !== 'object' || obj === null) {
                return obj;
            }
            const result = {};
            fields.forEach((field) => {
                if (field in obj) {
                    result[field] = obj[field];
                }
            });
            return result;
        }
        /**
         * Omit specified fields
         */
    static omitFields(obj, fields) {
        if (Array.isArray(obj)) {
            return obj.map((item) => this.omitFields(item, fields));
        }
        if (typeof obj !== 'object' || obj === null) {
            return obj;
        }
        const result = {...obj };
        fields.forEach((field) => {
            delete result[field];
        });
        return result;
    }
}
module.exports = TransformationMiddleware;