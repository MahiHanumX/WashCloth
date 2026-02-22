class UserBuilder {
    constructor() {
        this.user = {
            isActive: true,
            tier: 'STANDARD',
            metadata: {
                loginCount: 0,
                preferredLanguage: 'en',
                timezone: 'UTC',
                notificationPreferences: {
                    emailNotifications: true,
                    smsNotifications: true,
                    pushNotifications: true
                }
            }
        };
    }

    withCredentials(email, password) {
        this.user.email = email;
        this.user.password = password; // Will be hashed by model pre-save
        return this;
    }

    withProfile(firstName, lastName, phone) {
        this.user.firstName = firstName;
        this.user.lastName = lastName;
        if (phone) this.user.phone = phone;
        return this;
    }

    withVerificationToken() {
        this.user.emailVerificationToken = 'mock-token-' + Math.random().toString(36).substr(2);
        this.user.emailVerificationExpires = new Date(Date.now() + 24 * 60 * 60 * 1000);
        return this;
    }

    asPremium() {
        this.user.tier = 'PREMIUM';
        return this;
    }

    build() {
        if (!this.user.email || !this.user.password || !this.user.firstName) {
            throw new Error('Missing required fields for User creation');
        }
        return this.user;
    }
}

module.exports = UserBuilder;
