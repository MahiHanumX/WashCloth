const logger = require('../utils/logger');

const loggingPlugin = {
    // Request lifecycle
    async requestDidStart(requestContext) {
        const startTime = Date.now();

        return {
            async didResolveOperation(operationContext) {
                logger.info({
                    operation: operationContext.operationName,
                    variables: operationContext.operation.variableDefinitions?.map(
                        (v) => v.variable.name.value
                    ),
                });
            },

            async willSendResponse(responseContext) {
                const duration = Date.now() - startTime;

                logger.info({
                    operation: responseContext.operationName,
                    duration,
                    errors: responseContext.errors?.length || 0,
                    hasErrors: !!responseContext.errors,
                });

                // Alert on slow queries
                if (duration > 1000) {
                    logger.warn({
                        message: 'Slow query detected',
                        operation: responseContext.operationName,
                        duration,
                    });
                }
            },

            async didEncounterErrors(errorContext) {
                logger.error({
                    message: 'GraphQL errors',
                    operation: errorContext.operationName,
                    errors: errorContext.errors,
                });
            },
        };
    },
};

module.exports = { loggingPlugin };
