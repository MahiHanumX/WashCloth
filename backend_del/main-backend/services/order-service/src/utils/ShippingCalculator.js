const { StandardShipping, ExpressShipping, InternationalShipping, ShippingContext } = require('./ShippingStrategy');

class ShippingCalculator {
    static calculate(order, method = 'STANDARD') {
        const strategies = {
            'STANDARD': new StandardShipping(),
            'EXPRESS': new ExpressShipping(),
            'INTERNATIONAL': new InternationalShipping()
        };

        const context = new ShippingContext(strategies[method] || strategies.STANDARD);
        return context.calculate(order);
    }
}

module.exports = ShippingCalculator;
