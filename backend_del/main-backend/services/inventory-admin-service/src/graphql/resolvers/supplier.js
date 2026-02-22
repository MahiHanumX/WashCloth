const Supplier = require('../../models/Supplier');
const { GraphQLError } = require('graphql');

const supplierResolvers = {
    Query: {
        getSupplier: async (_, { id }) => Supplier.findById(id),
        getAllSuppliers: async (_, { isActive }) => {
            const query = isActive !== undefined ? { isActive } : {};
            return await Supplier.find(query);
        }
    },
    Mutation: {
        createSupplier: async (_, { input }, { user }) => {
            if (!user || !user.permissions.includes('MANAGE_SUPPLIERS')) {
                throw new GraphQLError('Insufficient permissions', { extensions: { code: 'FORBIDDEN' } });
            }

            const supplier = new Supplier({
                ...input,
                metadata: { createdBy: user.id, updatedBy: user.id }
            });
            await supplier.save();
            return supplier;
        },
        updateSupplier: async (_, { id, input }, { user }) => {
            if (!user || !user.permissions.includes('MANAGE_SUPPLIERS')) {
                throw new GraphQLError('Insufficient permissions', { extensions: { code: 'FORBIDDEN' } });
            }

            return await Supplier.findByIdAndUpdate(
                id,
                { ...input, 'metadata.updatedBy': user.id },
                { new: true }
            );
        }
    }
};

module.exports = supplierResolvers;
