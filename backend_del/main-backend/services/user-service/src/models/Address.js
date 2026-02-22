const mongoose = require('mongoose');

const addressSchema = new mongoose.Schema({
    customerId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    type: { type: String, enum: ['HOME', 'WORK', 'OTHER'], default: 'HOME' },
    name: { type: String },
    street: { type: String, required: true },
    building: { type: String },
    floor: { type: String },
    city: { type: String, required: true },
    state: { type: String, required: true },
    postalCode: { type: String, required: true },
    country: { type: String, required: true },
    latitude: { type: Number },
    longitude: { type: Number },
    isDefault: { type: Boolean, default: false },
    isActive: { type: Boolean, default: true },
    instructions: { type: String }
}, {
    timestamps: true
});

module.exports = mongoose.model('Address', addressSchema);
