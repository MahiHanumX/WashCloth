const DataLoader = require('dataloader');

const createLoaders = (gateway) => {
    return {
        // Fetch customers for multiple orders/payments
        customer: new DataLoader(async (ids) => {
            // In a real app, you'd add a "batchGetCustomers" query to the user-service
            // For now, we'll fetch them individually but DataLoader ensures only one call per ID
            const customers = await Promise.all(ids.map(id =>
                gateway.forwardRequest('user-service', '/graphql', 'POST', {
                    query: 'query($id: ID!) { getCustomer(id: $id) { id firstName lastName email phone tier } }',
                    variables: { id }
                }).then(res => res.data.getCustomer)
            ));
            return customers;
        }),

        // Fetch orders for multiple customers
        orders: new DataLoader(async (customerIds) => {
            const orders = await Promise.all(customerIds.map(id =>
                gateway.forwardRequest('order-service', '/graphql', 'POST', {
                    query: 'query { getOrders }', // Mock: should be filter by customerId
                    variables: {}
                }).then(res => res.data.getOrders)
            ));
            return orders;
        })
    };
};

module.exports = createLoaders;
