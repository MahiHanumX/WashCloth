const mongoose = require('mongoose');

const partnerSchema = new mongoose.Schema({
    name: { type: String, required: true },
    email: { type: String, required: true, unique: true },
    type: { type: String, enum: ['RESTAURANT', 'DELIVERY'], required: true },
    status: { type: String, enum: ['ACTIVE', 'INACTIVE', 'PENDING'], default: 'PENDING' },
    rating: { type: Number, default: 0 },
    location: {
        address: String,
        coordinates: {
            lat: Number,
            lng: Number
        }
    },
    contactPhone: String,
    joinedAt: { type: Date, default: Date.now },
    metadata: mongoose.Schema.Types.Mixed
});

module.exports = mongoose.model('Partner', partnerSchema);
