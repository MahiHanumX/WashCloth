const mongoose = require('mongoose');

const eventStoreSchema = new mongoose.Schema({
    aggregateType: { type: String, required: true }, // e.g., 'USER'
    aggregateId: { type: String, required: true },
    type: { type: String, required: true }, // e.g., 'USER_CREATED', 'PROFILE_UPDATED'
    payload: { type: mongoose.Schema.Types.Mixed, required: true },
    metadata: {
        timestamp: { type: Date, default: Date.now },
        version: { type: Number, required: true },
        correlationId: String,
        userId: String // Who triggered the change
    }
});

eventStoreSchema.index({ aggregateId: 1, 'metadata.version': 1 }, { unique: true });
eventStoreSchema.index({ aggregateType: 1, type: 1 });

module.exports = mongoose.model('EventStore', eventStoreSchema);
