class UserMetadata {
    constructor() {
        this.loginCount = 0;
        this.preferredLanguage = 'en';
        this.timezone = 'UTC';
        this.notificationPreferences = {
            emailNotifications: true,
            smsNotifications: true,
            pushNotifications: true
        };
    }

    clone() {
        const clone = new UserMetadata();
        clone.loginCount = this.loginCount;
        clone.preferredLanguage = this.preferredLanguage;
        clone.timezone = this.timezone;
        // Deep clone for nested objects
        clone.notificationPreferences = { ...this.notificationPreferences };
        return clone;
    }
}

// Prototype Registry
class MetadataRegistry {
    constructor() {
        this.defaultMetadata = new UserMetadata();
    }

    createDefault() {
        return this.defaultMetadata.clone();
    }
}

module.exports = new MetadataRegistry();
