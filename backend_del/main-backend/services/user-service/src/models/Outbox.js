const mongoose = require('mongoose');

const outboxSchema = new mongoose.Schema({
    aggregateType: { type: String, required: true },
    aggregateId: { type: String, required: true },
    type: { type: String, required: true },
    payload: { type: mongoose.Schema.Types.Mixed, required: true },
    status: { type: String, enum: ['PENDING', 'PROCESSED', 'FAILED'], default: 'PENDING' },
    error: String,
    createdAt: { type: Date, default: Date.now },
    processedAt: Date
});

outboxSchema.index({ status: 1, createdAt: 1 });

module.exports = mongoose.model('Outbox', outboxSchema);
