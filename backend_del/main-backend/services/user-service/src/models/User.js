const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const userSchema = new mongoose.Schema({
    email: {
        type: String,
        unique: true,
        lowercase: true,
        sparse: true,
        required: function () { return !this.phone; }
    },
    phone: { type: String, unique: true, sparse: true },
    firstName: { type: String, default: 'User' },
    lastName: { type: String, default: '' },
    password: {
        type: String,
        select: false,
        required: function () { return !this.phone; }
    },
    avatar: { type: String },
    bio: { type: String, maxlength: 500 },
    isEmailVerified: { type: Boolean, default: false },
    isPhoneVerified: { type: Boolean, default: false },
    isActive: { type: Boolean, default: true },
    tier: { type: String, enum: ['STANDARD', 'PREMIUM', 'VIP'], default: 'STANDARD' },
    metadata: {
        loginCount: { type: Number, default: 0 },
        lastLogin: { type: Date },
        preferredLanguage: { type: String, default: 'en' },
        timezone: { type: String, default: 'UTC' },
        totalOrdersCount: { type: Number, default: 0 },
        totalSpentAmount: { type: Number, default: 0 },
        averageOrderValue: { type: Number, default: 0 },
        lastOrderDate: { type: Date },
        accountStatus: { type: String, default: 'active' },
        notificationPreferences: {
            emailNotifications: { type: Boolean, default: true },
            smsNotifications: { type: Boolean, default: true },
            pushNotifications: { type: Boolean, default: true },
            orderUpdates: { type: Boolean, default: true },
            promotionalEmails: { type: Boolean, default: false },
            weeklyNewsletter: { type: Boolean, default: false }
        }
    },
    emailVerificationToken: String,
    emailVerificationExpires: Date,
    passwordResetToken: String,
    passwordResetExpires: Date,
    lastLoginAt: Date
}, {
    timestamps: true
});

// Pre-save middleware for password hashing
userSchema.pre('save', async function (next) {
    if (!this.isModified('password')) return next();
    this.password = await bcrypt.hash(this.password, 12);
    next();
});

// Method to compare passwords
userSchema.methods.comparePassword = async function (candidatePassword) {
    return await bcrypt.compare(candidatePassword, this.password);
};

module.exports = mongoose.model('User', userSchema);
