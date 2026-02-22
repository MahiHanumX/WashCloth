class OrderBuilder {
    constructor() {
        this.order = {};
    }

    setCustomer(customerId) {
        this.order.customerId = customerId;
        return this;
    }

    setItems(items) {
        this.order.items = items;
        this.order.totalAmount = items.reduce((sum, item) => sum + (item.price * item.quantity), 0);
        return this;
    }

    setShippingAddress(address) {
        this.order.shippingAddress = address;
        return this;
    }

    setPaymentMethod(method) {
        this.order.paymentMethod = method;
        return this;
    }

    build() {
        if (!this.order.customerId || !this.order.items || this.order.items.length === 0) {
            throw new Error('Incomplete order information');
        }
        return this.order;
    }
}

module.exports = OrderBuilder;
