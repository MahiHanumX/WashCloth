const GatewayService = require('./gatewayService');
const GatewayDecorator = require('../utils/decorators/GatewayDecorator');

class GatewayFacade {
    constructor() {
        // In a real app, we might get the singleton or inject it
        const gateway = new GatewayService();
        // Decorate it
        this.gateway = GatewayDecorator(gateway, 'GatewayService');
    }

    async delegateToService(serviceName, info, variables, req) {
        const query = req.body.query;
        // Facade simplifies the call signature for resolvers
        const response = await this.gateway.forwardRequest(serviceName, 'POST', '/graphql', {
            query,
            variables
        }, req.headers);

        if (response.data.errors) {
            throw new Error(response.data.errors[0].message);
        }

        const fieldName = info.fieldName;
        return response.data.data[fieldName];
    }

    async forwardRaw(serviceName, method, path, data, headers) {
        return await this.gateway.forwardRequest(serviceName, method, path, data, headers);
    }
}

module.exports = new GatewayFacade();
