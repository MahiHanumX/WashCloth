const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const cors = require('cors');

function setupSecurityMiddleware(app) {
    // Helmet for security headers
    app.use(helmet({
        contentSecurityPolicy: process.env.NODE_ENV === 'production' ? undefined : false,
        crossOriginEmbedderPolicy: process.env.NODE_ENV === 'production' ? undefined : false,
    }));

    // Rate limiting
    const limiter = rateLimit({
        windowMs: 15 * 60 * 1000, // 15 minutes
        max: 100, // limit each IP to 100 requests per windowMs
        message: 'Too many requests from this IP, please try again later.'
    });

    app.use('/graphql', limiter);

    // CORS configuration
    app.use(cors({
        origin: process.env.CORS_ORIGIN?.split(',') || 'http://localhost:3000',
        credentials: true,
        optionsSuccessStatus: 200
    }));

    // Prevent query batching attacks
    app.use('/graphql', (req, res, next) => {
        if (Array.isArray(req.body)) {
            return res.status(400).json({ error: 'Batched queries not allowed' });
        }
        next();
    });
}

module.exports = { setupSecurityMiddleware };
