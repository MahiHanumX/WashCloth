const mongoose = require('mongoose');

const orderItemSchema = new mongoose.Schema({
    productId: { type: mongoose.Schema.Types.ObjectId, required: true },
    productName: { type: String, required: true },
    productImage: String,
    quantity: { type: Number, required: true, min: 1 },
    unitPrice: { type: Number, required: true, min: 0 },
    discount: { type: Number, default: 0, min: 0 },
    subtotal: { type: Number, required: true, min: 0 },
    selectedOptions: mongoose.Schema.Types.Mixed
});

const orderSchema = new mongoose.Schema({
    orderNumber: { type: String, unique: true, required: true },
    customerId: { type: mongoose.Schema.Types.ObjectId, ref: 'Customer', required: true },
    items: [orderItemSchema],
    subtotal: { type: Number, required: true, min: 0 },
    taxAmount: { type: Number, required: true, min: 0 },
    shippingAmount: { type: Number, required: true, min: 0 },
    discountAmount: { type: Number, default: 0, min: 0 },
    totalAmount: { type: Number, required: true, min: 0 },
    status: {
        type: String,
        enum: ['PENDING', 'CONFIRMED', 'PROCESSING', 'SHIPPED', 'IN_TRANSIT', 'DELIVERED', 'CANCELLED', 'REFUNDED'],
        default: 'PENDING'
    },
    statusHistory: [{
        status: String,
        timestamp: { type: Date, default: Date.now },
        message: String,
        location: String
    }],
    deliveryAddressId: { type: mongoose.Schema.Types.ObjectId, required: true },
    billingAddressId: { type: mongoose.Schema.Types.ObjectId },
    expectedDeliveryDate: Date,
    actualDeliveryDate: Date,
    paymentId: { type: mongoose.Schema.Types.ObjectId },
    paymentMethod: String,
    notes: String,
    customerNotes: String,
    trackingNumber: String
}, {
    timestamps: true
});

orderSchema.methods.setState = function (state) {
    this._state = state;
};

orderSchema.methods.nextState = async function () {
    if (!this._state) {
        const { PendingState, PaidState, ShippedState, DeliveredState, CancelledState } = require('../utils/OrderStates');
        const states = {
            'PENDING': PendingState,
            'PAID': PaidState,
            'SHIPPED': ShippedState,
            'DELIVERED': DeliveredState,
            'CANCELLED': CancelledState
        };
        const StateClass = states[this.status] || PendingState;
        this._state = new StateClass(this);
    }
    await this._state.next();
};

orderSchema.methods.cancelOrder = async function () {
    if (!this._state) {
        const { PendingState, PaidState, ShippedState, DeliveredState, CancelledState } = require('../utils/OrderStates');
        const states = {
            'PENDING': PendingState,
            'PAID': PaidState,
            'SHIPPED': ShippedState,
            'DELIVERED': DeliveredState,
            'CANCELLED': CancelledState
        };
        const StateClass = states[this.status] || PendingState;
        this._state = new StateClass(this);
    }
    await this._state.cancel();
};

module.exports = mongoose.model('Order', orderSchema);

