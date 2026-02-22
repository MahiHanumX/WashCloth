class Validators {
    static isValidEmail(email) {
        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        return emailRegex.test(email);
    }

    static isValidPhone(phone) {
        const phoneRegex = /^[0-9]{10,15}$/;
        return phoneRegex.test(phone.replace(/\D/g, ''));
    }

    static isValidUUID(uuid) {
        const uuidRegex = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
        return uuidRegex.test(uuid);
    }

    static isValidDate(dateString) {
        const date = new Date(dateString);
        return date instanceof Date && !isNaN(date);
    }

    static isValidPagination(page, limit) {
        return (
            Number.isInteger(page) &&
            Number.isInteger(limit) &&
            page >= 1 &&
            limit >= 1 &&
            limit <= 100
        );
    }

    static validateRequestBody(body, schema) {
        const errors = [];

        for (const [key, rules] of Object.entries(schema)) {
            const value = body[key];

            if (rules.required && (value === undefined || value === null || value === '')) {
                errors.push(`${key} is required`);
                continue;
            }

            if (value !== undefined && value !== null) {
                if (rules.type === 'email' && !this.isValidEmail(value)) {
                    errors.push(`${key} must be valid email`);
                }
                if (rules.type === 'number' && typeof value !== 'number') {
                    errors.push(`${key} must be number`);
                }
                if (rules.type === 'string' && typeof value !== 'string') {
                    errors.push(`${key} must be string`);
                }
                if (rules.type === 'array' && !Array.isArray(value)) {
                    errors.push(`${key} must be array`);
                }

                if (rules.minLength && value.length < rules.minLength) {
                    errors.push(`${key} must be at least ${rules.minLength} characters`);
                }

                if (rules.maxLength && value.length > rules.maxLength) {
                    errors.push(`${key} must be at most ${rules.maxLength} characters`);
                }

                if (rules.min !== undefined && value < rules.min) {
                    errors.push(`${key} must be at least ${rules.min}`);
                }

                if (rules.max !== undefined && value > rules.max) {
                    errors.push(`${key} must be at most ${rules.max}`);
                }
            }
        }

        return {
            valid: errors.length === 0,
            errors,
        };
    }
}

module.exports = Validators;