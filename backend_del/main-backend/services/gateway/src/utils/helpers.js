const crypto = require('crypto');
const { v4: uuidv4 } = require('uuid');

class Helpers {
    static generateUUID() {
        return uuidv4();
    }

    static generateToken(length = 32) {
        return crypto.randomBytes(length).toString('hex');
    }

    static hashPassword(password) {
        return crypto
            .createHash('sha256')
            .update(password)
            .digest('hex');
    }

    static comparePassword(password, hash) {
        return this.hashPassword(password) === hash;
    }

    static deepClone(obj) {
        if (obj === null || typeof obj !== 'object') return obj;
        if (obj instanceof Date) return new Date(obj.getTime());
        if (obj instanceof Array) return obj.map(item => this.deepClone(item));
        if (obj instanceof Object) {
            const clonedObj = {};
            for (const key in obj) {
                if (obj.hasOwnProperty(key)) {
                    clonedObj[key] = this.deepClone(obj[key]);
                }
            }
            return clonedObj;
        }
    }

    static mergeObjects(...objects) {
        return Object.assign({}, ...objects);
    }

    static flattenObject(obj, prefix = '') {
        const flattened = {};

        for (const key in obj) {
            if (obj.hasOwnProperty(key)) {
                const value = obj[key];
                const newKey = prefix ? `${prefix}.${key}` : key;

                if (value !== null && typeof value === 'object' && !Array.isArray(value)) {
                    Object.assign(flattened, this.flattenObject(value, newKey));
                } else {
                    flattened[newKey] = value;
                }
            }
        }

        return flattened;
    }

    static async retry(fn, maxRetries = 3, delayMs = 100) {
        for (let attempt = 1; attempt <= maxRetries; attempt++) {
            try {
                return await fn();
            } catch (error) {
                if (attempt === maxRetries) throw error;

                const delay = delayMs * Math.pow(2, attempt - 1);
                await new Promise(resolve => setTimeout(resolve, delay));
            }
        }
    }

    static createRateLimiter(maxRequests, windowMs) {
        const store = {};

        return (key) => {
            const now = Date.now();
            const entry = store[key] || { count: 0, resetTime: now + windowMs };

            if (now > entry.resetTime) {
                entry.count = 0;
                entry.resetTime = now + windowMs;
            }

            entry.count++;
            store[key] = entry;

            return {
                allowed: entry.count <= maxRequests,
                remaining: Math.max(0, maxRequests - entry.count),
                resetTime: entry.resetTime,
            };
        };
    }

    static chunkArray(array, size) {
        const chunks = [];
        for (let i = 0; i < array.length; i += size) {
            chunks.push(array.slice(i, i + size));
        }
        return chunks;
    }

    static groupBy(array, key) {
        return array.reduce((result, item) => {
            const group = item[key];
            if (!result[group]) result[group] = [];
            result[group].push(item);
            return result;
        }, {});
    }
}

module.exports = Helpers;