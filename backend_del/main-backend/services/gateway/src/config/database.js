const mongoose = require('mongoose');
const logger = require('../utils/logger');

class Database {
    static instance = null;

    static async getInstance() {
        if (!this.instance) {
            this.instance = await this.connect();
        }
        return this.instance;
    }

    static async connect() {
        try {
            const mongoUrl = process.env.MONGODB_URL || 'mongodb://localhost:27017/gateway';

            await mongoose.connect(mongoUrl, {
                useNewUrlParser: true,
                useUnifiedTopology: true,
            });

            logger.info('Connected to MongoDB');
            return mongoose.connection;
        } catch (error) {
            logger.error('MongoDB connection failed:', error);
            throw error;
        }
    }

    static async disconnect() {
        try {
            await mongoose.disconnect();
            logger.info('Disconnected from MongoDB');
        } catch (error) {
            logger.error('MongoDB disconnection failed:', error);
            throw error;
        }
    }

    static getStatus() {
        return mongoose.connection.readyState;
    }
}

module.exports = Database;