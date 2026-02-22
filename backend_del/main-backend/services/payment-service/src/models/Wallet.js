const mongoose = require('mongoose');

const walletTransactionSchema = new mongoose.Schema({
    type: { type: String, enum: ['CREDIT', 'DEBIT', 'REFUND', 'BONUS'], required: true },
    amount: { type: Number, required: true },
    reason: { type: String, required: true },
    relatedOrderId: mongoose.Schema.Types.ObjectId,
    relatedPaymentId: mongoose.Schema.Types.ObjectId,
    balanceBefore: { type: Number, required: true },
    balanceAfter: { type: Number, required: true },
    timestamp: { type: Date, default: Date.now }
});

const walletSchema = new mongoose.Schema({
    customerId: { type: mongoose.Schema.Types.ObjectId, required: true, unique: true },
    balance: { type: Number, default: 0, min: 0 },
    currency: { type: String, default: 'USD' },
    transactions: [walletTransactionSchema]
}, {
    timestamps: true
});

module.exports = mongoose.model('Wallet', walletSchema);
