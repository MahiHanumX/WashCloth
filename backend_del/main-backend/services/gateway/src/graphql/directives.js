const { mapSchema, getDirective, MapperKind } = require('@graphql-tools/utils');
const { defaultFieldResolver } = require('graphql');
const AuthorizationService = require('../services/AuthorizationService');
const logger = require('../utils/logger');

/**
 * @auth directive: Controls field access based on roles
 */
const authDirectiveTransformer = (schema, directiveName) => {
    return mapSchema(schema, {
        [MapperKind.OBJECT_FIELD]: (fieldConfig) => {
            const authDirective = getDirective(schema, fieldConfig, directiveName)?.[0];
            if (authDirective) {
                const { requires } = authDirective;
                if (requires) {
                    const { resolve = defaultFieldResolver } = fieldConfig;
                    fieldConfig.resolve = async function (source, args, context, info) {
                        const { user } = context;
                        if (!user || user.role !== requires) {
                            throw new Error(`Unauthorized: Requires ${requires} role`);
                        }
                        return resolve.apply(this, [source, args, context, info]);
                    };
                    return fieldConfig;
                }
            }
        },
    });
};

/**
 * @log directive: Logs execution time of a field
 */
const logDirectiveTransformer = (schema, directiveName) => {
    return mapSchema(schema, {
        [MapperKind.OBJECT_FIELD]: (fieldConfig) => {
            const logDirective = getDirective(schema, fieldConfig, directiveName)?.[0];
            if (logDirective) {
                const { resolve = defaultFieldResolver } = fieldConfig;
                fieldConfig.resolve = async function (source, args, context, info) {
                    const start = Date.now();
                    const result = await resolve.apply(this, [source, args, context, info]);
                    const duration = Date.now() - start;
                    logger.info(`Field Execution: ${info.parentType.name}.${info.fieldName} took ${duration}ms`);
                    return result;
                };
                return fieldConfig;
            }
        },
    });
};

module.exports = {
    authDirectiveTransformer,
    logDirectiveTransformer
};
