const CheckoutSaga = require('./CheckoutSaga');
const logger = require('../utils/logger');

/**
 * Facade for Order Fulfillment process
 */
class OrderFulfillmentFacade {
    constructor(gateway) {
        this.gateway = gateway;
    }

    async processOrder(orderData, userData) {
        logger.info('Starting order fulfillment facade...');

        // 1. Run the Saga for distributed transaction
        const checkoutSaga = new CheckoutSaga(this.gateway);
        const results = await checkoutSaga.execute(orderData, userData);

        // 2. Additional background tasks (e.g., notify analytics)
        // This hides the complexity of multi-step processes from the gateway index

        return results;
    }
}

module.exports = OrderFulfillmentFacade;
