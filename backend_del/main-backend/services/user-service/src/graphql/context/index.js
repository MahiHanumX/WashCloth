const jwt = require('jsonwebtoken');
const logger = require('../../utils/logger');
const createLoaders = require('../loaders');

const context = async ({ req }) => {
    const token = req.headers.authorization?.replace('Bearer ', '');
    let user = null;
    if (token) {
        try {
            const decoded = jwt.verify(token, process.env.JWT_SECRET || 'your-secret-key');
            user = { id: decoded.customerId, role: decoded.role || 'CUSTOMER' };
        } catch (err) {
            logger.warn('Invalid token attempt');
        }
    }
    return {
        user,
        logger,
        loaders: createLoaders()
    };
};

module.exports = context;
