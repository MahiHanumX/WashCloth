const winston = require('winston');
const logger = winston.createLogger({
    level: 'info',
    format: winston.format.json(),
    transports: [new winston.transports.Console()],
});
class TrackingMiddleware {
    /**
     * Request tracking middleware
     */
    static track() {
        return (req, res, next) => {
            // Store original send function
            const originalSend = res.send;
            // Override send function
            res.send = function (data) {
                const duration = Date.now() - req.startTime;
                const logData = {
                    requestId: req.id,
                    method: req.method,
                    path: req.path,
                    statusCode: res.statusCode,
                    duration: `${duration}ms`,
                    userAgent: req.headers['user-agent'],
                    remoteIp: req.ip,
                    userId: req.user?.id || 'anonymous',
                    timestamp: new Date().toISOString(),
                };
                if (res.statusCode >= 400) {
                    logger.error('Request failed', logData);
                } else {
                    logger.info('Request completed', logData);
                }
                // Call original send
                return originalSend.call(this, data);
            };
            next();
        };
    }
    static performanceMonitoring() {
        return (req, res, next) => {
            res.on('finish', () => {
                const duration = Date.now() - req.startTime;
                // Alert if response time exceeds threshold
                if (duration > 3000) {
                    logger.warn('Slow request detected', {
                        path: req.path,
                        duration: `${duration}ms`,
                        statusCode: res.statusCode,
                    });
                }
            });
            next();
        };
    }
    static requestSizeMonitoring() {
        return (req, res, next) => {
            let size = 0;
            // Calculate request size
            if (req.headers['content-length']) {
                size = parseInt(req.headers['content-length']);
            }
            if (size > 10 * 1024 * 1024) {
                // 10MB limit
                return res.status(413).json({
                    error: 'Payload too large',
                    maxSize: '10MB',
                    receivedSize: `${(size / 1024 / 1024).toFixed(2)}MB`,
                });
            }
            next();
        };
    }
}
module.exports = TrackingMiddleware;