const mongoose = require('mongoose');

const paymentSchema = new mongoose.Schema({
    orderId: { type: mongoose.Schema.Types.ObjectId, required: true },
    customerId: { type: mongoose.Schema.Types.ObjectId, required: true },
    amount: { type: Number, required: true, min: 0 },
    currency: { type: String, default: 'USD' },
    method: {
        type: String,
        enum: ['CREDIT_CARD', 'DEBIT_CARD', 'PAYPAL', 'GOOGLE_PAY', 'APPLE_PAY', 'WALLET', 'BANK_TRANSFER'],
        required: true
    },
    status: {
        type: String,
        enum: ['PENDING', 'PROCESSING', 'COMPLETED', 'FAILED', 'REFUNDED', 'CANCELLED'],
        default: 'PENDING'
    },
    cardLast4: String,
    cardBrand: String,
    transactionId: String,
    receipt: String,
    refundAmount: Number,
    refundReason: String,
    refundedAt: Date
}, {
    timestamps: true
});

module.exports = mongoose.model('Payment', paymentSchema);
