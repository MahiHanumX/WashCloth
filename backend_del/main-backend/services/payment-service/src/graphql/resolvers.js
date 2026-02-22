const { DateTimeResolver, JSONResolver } = require('graphql-scalars');
const Payment = require('../models/Payment');
const Wallet = require('../models/Wallet');
const { pubsub, EVENTS } = require('./pubsub');

const resolvers = {
    DateTime: DateTimeResolver,
    JSON: JSONResolver,

    Query: {
        getPayment: async (_, { id }) => await Payment.findById(id),
        getPayments: async (_, { limit = 10 }, context) => {
            if (!context.user) throw new Error('Unauthorized');
            return await Payment.find({ customerId: context.user.id }).limit(limit).sort({ createdAt: -1 });
        },
        getWallet: async (_, __, context) => {
            if (!context.user) throw new Error('Unauthorized');
            let wallet = await Wallet.findOne({ customerId: context.user.id });
            if (!wallet) {
                wallet = new Wallet({ customerId: context.user.id, balance: 0 });
                await wallet.save();
            }
            return wallet;
        }
    },
    Mutation: {
        processPayment: async (_, { input }, context) => {
            if (!context.user) throw new Error('Unauthorized');

            const payment = new Payment({
                ...input,
                customerId: context.user.id,
                status: 'COMPLETED', // Mock immediate success
                transactionId: 'TXN-' + Date.now()
            });

            await payment.save();
            return payment;
        },
        topupWallet: async (_, { amount }, context) => {
            if (!context.user) throw new Error('Unauthorized');

            let wallet = await Wallet.findOne({ customerId: context.user.id });
            if (!wallet) {
                wallet = new Wallet({ customerId: context.user.id });
            }

            const balanceBefore = wallet.balance;
            wallet.balance += amount;
            wallet.transactions.push({
                type: 'CREDIT',
                amount,
                reason: 'Wallet Top-up',
                balanceBefore,
                balanceAfter: wallet.balance
            });

            await wallet.save();
            return wallet;
        },
        refundPayment: async (_, { paymentId, reason }) => {
            const payment = await Payment.findById(paymentId);
            if (!payment) throw new Error('Payment not found');

            payment.status = 'REFUNDED';
            payment.refundReason = reason;
            payment.refundedAt = new Date();
            payment.refundAmount = payment.amount;

            await payment.save();
            return payment;
        }
    }
};

module.exports = resolvers;
