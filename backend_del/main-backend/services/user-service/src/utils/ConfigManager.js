class ConfigManager {
    constructor() {
        if (ConfigManager.instance) {
            throw new Error('ConfigManager is a singleton. Use getInstance()');
        }

        this.config = {
            PORT: process.env.PORT || 4001,
            JWT_SECRET: process.env.JWT_SECRET || 'your-secret-key',
            MONGODB_URL: process.env.MONGODB_URL,
            REDIS_HOST: process.env.REDIS_HOST || 'localhost',
            ENV: process.env.NODE_ENV || 'development'
        };

        ConfigManager.instance = this;
    }

    static getInstance() {
        if (!ConfigManager.instance) {
            ConfigManager.instance = new ConfigManager();
        }
        return ConfigManager.instance;
    }

    get(key) {
        return this.config[key];
    }
}

module.exports = ConfigManager;
