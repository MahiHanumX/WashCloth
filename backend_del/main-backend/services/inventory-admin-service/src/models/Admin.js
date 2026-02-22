const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const adminSchema = new mongoose.Schema({
    email: {
        type: String,
        required: true,
        unique: true,
        lowercase: true,
        trim: true
    },
    username: {
        type: String,
        required: true,
        unique: true,
        trim: true
    },
    password: {
        type: String,
        required: true,
        select: false
    },
    firstName: {
        type: String,
        required: true
    },
    lastName: {
        type: String,
        required: true
    },
    role: {
        type: String,
        enum: ['SUPER_ADMIN', 'ADMIN', 'INVENTORY_MANAGER', 'VIEWER'],
        default: 'VIEWER',
        required: true
    },
    permissions: [{
        type: String,
        enum: [
            'READ_INVENTORY',
            'CREATE_INVENTORY',
            'UPDATE_INVENTORY',
            'DELETE_INVENTORY',
            'MANAGE_CATEGORIES',
            'MANAGE_SUPPLIERS',
            'VIEW_REPORTS',
            'MANAGE_ADMINS',
            'MANAGE_ROLES'
        ]
    }],
    isActive: {
        type: Boolean,
        default: true
    },
    isEmailVerified: {
        type: Boolean,
        default: false
    },
    phone: {
        type: String,
        sparse: true
    },
    avatar: {
        type: String
    },
    department: {
        type: String
    },
    metadata: {
        loginCount: { type: Number, default: 0 },
        lastLogin: { type: Date },
        lastPasswordChange: { type: Date },
        failedLoginAttempts: { type: Number, default: 0 },
        accountLockedUntil: { type: Date },
        createdBy: { type: mongoose.Schema.Types.ObjectId, ref: 'Admin' },
        updatedBy: { type: mongoose.Schema.Types.ObjectId, ref: 'Admin' }
    },
    passwordResetToken: String,
    passwordResetExpires: Date,
    emailVerificationToken: String,
    emailVerificationExpires: Date,
    lastLoginAt: Date
}, {
    timestamps: true
});

// Pre-save middleware for password hashing
adminSchema.pre('save', async function (next) {
    if (!this.isModified('password')) return next();
    this.password = await bcrypt.hash(this.password, 12);
    next();
});

// Method to compare passwords
adminSchema.methods.comparePassword = async function (candidatePassword) {
    return await bcrypt.compare(candidatePassword, this.password);
};

// Method to check if admin has specific permission
adminSchema.methods.hasPermission = function (permission) {
    return this.permissions.includes(permission);
};

// Method to check if admin has any of the specified permissions
adminSchema.methods.hasAnyPermission = function (permissionList) {
    return permissionList.some(permission => this.permissions.includes(permission));
};

// Static method to assign default permissions based on role
adminSchema.statics.getDefaultPermissions = function (role) {
    const permissionMap = {
        'SUPER_ADMIN': [
            'READ_INVENTORY', 'CREATE_INVENTORY', 'UPDATE_INVENTORY', 'DELETE_INVENTORY',
            'MANAGE_CATEGORIES', 'MANAGE_SUPPLIERS', 'VIEW_REPORTS', 'MANAGE_ADMINS', 'MANAGE_ROLES'
        ],
        'ADMIN': [
            'READ_INVENTORY', 'CREATE_INVENTORY', 'UPDATE_INVENTORY', 'DELETE_INVENTORY',
            'MANAGE_CATEGORIES', 'MANAGE_SUPPLIERS', 'VIEW_REPORTS'
        ],
        'INVENTORY_MANAGER': [
            'READ_INVENTORY', 'CREATE_INVENTORY', 'UPDATE_INVENTORY',
            'MANAGE_CATEGORIES', 'VIEW_REPORTS'
        ],
        'VIEWER': ['READ_INVENTORY', 'VIEW_REPORTS']
    };
    return permissionMap[role] || [];
};

module.exports = mongoose.model('Admin', adminSchema);
