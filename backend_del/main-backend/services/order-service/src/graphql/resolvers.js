const { DateTimeResolver, JSONResolver } = require('graphql-scalars');
const Order = require('../models/Order');
const { pubsub, EVENTS } = require('./pubsub');
const { withFilter } = require('graphql-subscriptions');

const resolvers = {
    DateTime: DateTimeResolver,
    JSON: JSONResolver,

    Query: {
        getOrder: async (_, { id }) => await Order.findById(id),
        getOrders: async (_, { status, limit = 10, skip = 0 }, context) => {
            if (!context.user) throw new Error('Unauthorized');
            const query = { customerId: context.user.id };
            if (status) query.status = status;
            return await Order.find(query).sort({ createdAt: -1 }).limit(limit).skip(skip);
        },
    },
    Mutation: {
        createOrder: async (_, { input }, context) => {
            if (!context.user) throw new Error('Unauthorized');

            const subtotal = input.items.reduce((sum, item) => sum + (item.unitPrice * item.quantity), 0);
            const shippingAmount = 10.0; // Mock fixed shipping
            const taxAmount = subtotal * 0.1; // 10% tax
            const totalAmount = subtotal + taxAmount + shippingAmount;

            const order = new Order({
                ...input,
                orderNumber: 'ORD-' + Date.now(),
                customerId: context.user.id,
                subtotal,
                taxAmount,
                shippingAmount,
                totalAmount,
                status: 'PENDING',
                statusHistory: [{
                    status: 'PENDING',
                    message: 'Order received and is pending confirmation.'
                }]
            });

            await order.save();
            return order;
        },
        updateOrderStatus: async (_, { id, status, message }) => {
            const order = await Order.findById(id);
            if (!order) throw new Error('Order not found');

            order.status = status;
            order.statusHistory.push({
                status,
                message: message || `Order status updated to ${status}`
            });

            return await order.save();
        },
        cancelOrder: async (_, { id, reason }) => {
            const order = await Order.findById(id);
            if (!order) throw new Error('Order not found');

            order.status = 'CANCELLED';
            order.statusHistory.push({
                status: 'CANCELLED',
                message: reason || 'Order cancelled by user'
            });

            return await order.save();
        }
    }
};

module.exports = resolvers;
