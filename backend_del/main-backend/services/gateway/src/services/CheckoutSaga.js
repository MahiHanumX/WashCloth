const SagaOrchestrator = require('./SagaOrchestrator');
const logger = require('../utils/logger');

class CheckoutSaga {
    constructor(gateway) {
        this.gateway = gateway;
    }

    async execute(orderData, userData) {
        const saga = new SagaOrchestrator(this.gateway);

        // Step 1: Reserve Inventory / Validate Order in Order Service
        saga.addStep({
            name: 'ValidateOrder',
            execute: async () => {
                const response = await this.gateway.forwardRequest('order-service', 'POST', '/orders/validate', { orderData });
                return response.data;
            },
            compensate: async (result) => {
                await this.gateway.forwardRequest('order-service', 'POST', '/orders/invalidate', { orderId: result.id });
            }
        });

        // Step 2: Deduct Balance / Process Payment in Payment Service
        saga.addStep({
            name: 'ProcessPayment',
            execute: async () => {
                const response = await this.gateway.forwardRequest('payment-service', 'POST', '/payments/process', {
                    userId: userData.id,
                    amount: orderData.total
                });
                return response.data;
            },
            compensate: async (result) => {
                await this.gateway.forwardRequest('payment-service', 'POST', '/payments/refund', { paymentId: result.id });
            }
        });

        // Step 3: Finalize Order
        saga.addStep({
            name: 'FinalizeOrder',
            execute: async () => {
                const response = await this.gateway.forwardRequest('order-service', 'POST', '/orders/finalize', { orderId: '...' });
                return response.data;
            }
        });

        return await saga.run();
    }
}

module.exports = CheckoutSaga;
