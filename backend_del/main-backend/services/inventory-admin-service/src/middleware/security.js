const jwt = require('jsonwebtoken');

const setupSecurityMiddleware = (app) => {
    // Basic security headers
    app.disable('x-powered-by');

    // Auth Middleware to populate user in request
    app.use((req, res, next) => {
        const authHeader = req.headers.authorization;
        if (authHeader) {
            const token = authHeader.split(' ')[1];
            try {
                const user = jwt.verify(token, process.env.JWT_SECRET);
                req.user = user;
            } catch (err) {
                // Invalid token - just don't set user
            }
        }
        next();
    });
};

module.exports = { setupSecurityMiddleware };
