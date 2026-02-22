const UserRepository = require('./UserRepository');
const CacheProxy = require('../utils/CacheProxy');
const logger = require('../utils/logger');

class UserRepositoryProxy {
    constructor() {
        this.cacheTTL = 300; // 5 minutes
    }

    async findById(id) {
        const key = `user:${id}`;
        return await CacheProxy.wrap(key, this.cacheTTL, async () => {
            logger.info(`Cache Miss for ${key}, fetching from DB`);
            return await UserRepository.findById(id);
        });
    }

    async findByEmail(email) {
        const key = `user:email:${email}`;
        return await CacheProxy.wrap(key, this.cacheTTL, async () => {
            logger.info(`Cache Miss for ${key}, fetching from DB`);
            return await UserRepository.findByEmail(email);
        });
    }

    async findByPhone(phone) {
        // Phone lookups for OTP are critical and often change state (isPhoneVerified), 
        // maybe we cache for shorter time or invalidate on update.
        const key = `user:phone:${phone}`;
        return await CacheProxy.wrap(key, 60, async () => {
            return await UserRepository.findByPhone(phone);
        });
    }

    // Write-through or Write-around: Invalidating cache on updates
    async create(userData, options = {}) {
        const user = await UserRepository.create(userData, options);
        // Cache immediately if needed, or just let next read cache it.
        return user;
    }

    async update(id, updateData, options = {}) {
        const user = await UserRepository.update(id, updateData, options);

        // Invalidate caches
        await CacheProxy.del(`user:${id}`);
        if (user.email) await CacheProxy.del(`user:email:${user.email}`);
        if (user.phone) await CacheProxy.del(`user:phone:${user.phone}`);

        return user;
    }

    // Delegate other methods directly
    async delete(id) {
        await CacheProxy.del(`user:${id}`);
        return await UserRepository.delete(id);
    }

    async search(criteria) {
        return await UserRepository.search(criteria);
    }
}

module.exports = new UserRepositoryProxy();
