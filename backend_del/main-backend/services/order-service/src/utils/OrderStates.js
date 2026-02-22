class OrderState {
    constructor(order) {
        this.order = order;
    }

    async next() {
        throw new Error('Not implemented');
    }

    async cancel() {
        throw new Error('Not implemented');
    }
}

class PendingState extends OrderState {
    async next() {
        this.order.status = 'PAID';
        await this.order.save();
        this.order.setState(new PaidState(this.order));
    }

    async cancel() {
        this.order.status = 'CANCELLED';
        await this.order.save();
        this.order.setState(new CancelledState(this.order));
    }
}

class PaidState extends OrderState {
    async next() {
        this.order.status = 'SHIPPED';
        await this.order.save();
        this.order.setState(new ShippedState(this.order));
    }

    async cancel() {
        throw new Error('Cannot cancel a paid order without a refund process');
    }
}

class ShippedState extends OrderState {
    async next() {
        this.order.status = 'DELIVERED';
        await this.order.save();
        this.order.setState(new DeliveredState(this.order));
    }

    async cancel() {
        throw new Error('Cannot cancel a shipped order');
    }
}

class DeliveredState extends OrderState {
    async next() {
        console.log('Order already delivered');
    }

    async cancel() {
        throw new Error('Cannot cancel a delivered order');
    }
}

class CancelledState extends OrderState {
    async next() {
        throw new Error('Cannot proceed with a cancelled order');
    }

    async cancel() {
        console.log('Order already cancelled');
    }
}

module.exports = { PendingState, PaidState, ShippedState, DeliveredState, CancelledState };
