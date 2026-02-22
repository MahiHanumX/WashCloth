const mongoose = require('mongoose');

const serviceSchema = new mongoose.Schema({
    name: {
        type: String,
        required: true,
        trim: true
    },
    code: {
        type: String,
        required: true,
        unique: true,
        trim: true,
        uppercase: true
    },
    category: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Category',
        required: true
    },
    description: {
        type: String
    },
    price: {
        type: Number,
        required: true,
        min: 0
    },
    currency: {
        type: String,
        default: 'USD'
    },
    duration: {
        type: Number, // in minutes
        default: 60
    },
    serviceRunTime: {
        type: String, // e.g. "1 hour", "3 days"
        trim: true
    },
    days: {
        type: Number,
        min: 0
    },
    months: {
        type: Number,
        min: 0
    },
    years: {
        type: Number,
        min: 0
    },
    image: {
        type: String, // URL to the image
        trim: true
    },
    isActive: {
        type: Boolean,
        default: true
    },
    metadata: {
        createdBy: { type: mongoose.Schema.Types.ObjectId, ref: 'Admin' },
        updatedBy: { type: mongoose.Schema.Types.ObjectId, ref: 'Admin' }
    }
}, {
    timestamps: true
});

module.exports = mongoose.model('Service', serviceSchema);
