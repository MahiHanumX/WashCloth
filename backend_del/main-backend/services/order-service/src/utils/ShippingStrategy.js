/**
 * Strategy Pattern: Defines a family of algorithms for shipping calculation.
 */

class ShippingStrategy {
    calculate(order) {
        throw new Error('calculate() must be implemented');
    }
}

class StandardShipping extends ShippingStrategy {
    calculate(order) {
        return 5.99; // Flat rate
    }
}

class ExpressShipping extends ShippingStrategy {
    calculate(order) {
        return order.totalAmount * 0.1; // 10% of total
    }
}

class InternationalShipping extends ShippingStrategy {
    calculate(order) {
        return 25.00 + (order.items.length * 2);
    }
}

class ShippingContext {
    constructor(strategy) {
        this.strategy = strategy;
    }

    setStrategy(strategy) {
        this.strategy = strategy;
    }

    calculate(order) {
        return this.strategy.calculate(order);
    }
}

module.exports = {
    StandardShipping,
    ExpressShipping,
    InternationalShipping,
    ShippingContext
};
