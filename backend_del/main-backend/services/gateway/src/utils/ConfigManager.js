class ConfigManager {
    constructor() {
        if (ConfigManager.instance) {
            throw new Error('ConfigManager is a singleton. Use getInstance()');
        }

        this.config = {
            PORT: process.env.PORT || 3000,
            ENV: process.env.NODE_ENV || 'development',
            CONSUL: {
                host: process.env.CONSUL_HOST || 'localhost',
                port: process.env.CONSUL_PORT || 8500
            },
            REDIS: {
                host: process.env.REDIS_HOST || 'localhost',
                port: process.env.REDIS_PORT || 6379,
                password: process.env.REDIS_PASSWORD
            },
            REQUEST_TIMEOUT: parseInt(process.env.REQUEST_TIMEOUT) || 5000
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
