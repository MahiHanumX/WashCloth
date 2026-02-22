const InventoryItem = require('../../models/InventoryItem');
const { GraphQLError } = require('graphql');

const inventoryResolvers = {
    Query: {
        getInventoryItem: async (_, { id }, { user }) => {
            if (!user || !user.permissions.includes('READ_INVENTORY')) {
                throw new GraphQLError('Insufficient permissions', { extensions: { code: 'FORBIDDEN' } });
            }
            return await InventoryItem.findById(id).populate('category').populate('supplier');
        },
        getInventoryItemBySKU: async (_, { sku }, { user }) => {
            if (!user || !user.permissions.includes('READ_INVENTORY')) {
                throw new GraphQLError('Insufficient permissions', { extensions: { code: 'FORBIDDEN' } });
            }
            return await InventoryItem.findOne({ sku }).populate('category').populate('supplier');
        },
        getAllInventoryItems: async (_, { status, categoryId, search, limit = 20, offset = 0 }, { user }) => {
            if (!user || !user.permissions.includes('READ_INVENTORY')) {
                throw new GraphQLError('Insufficient permissions', { extensions: { code: 'FORBIDDEN' } });
            }

            const query = {};
            if (status) query.status = status;
            if (categoryId) query.category = categoryId;
            if (search) {
                query.$text = { $search: search };
            }

            return await InventoryItem.find(query)
                .populate('category')
                .populate('supplier')
                .skip(offset)
                .limit(limit)
                .sort({ createdAt: -1 });
        },
        getLowStockItems: async (_, __, { user }) => {
            if (!user || !user.permissions.includes('READ_INVENTORY')) {
                throw new GraphQLError('Insufficient permissions', { extensions: { code: 'FORBIDDEN' } });
            }
            return await InventoryItem.find({
                $expr: { $lte: ["$stock.quantity", "$stock.minStockLevel"] }
            }).populate('category').populate('supplier');
        }
    },
    Mutation: {
        createInventoryItem: async (_, { input }, { user }) => {
            if (!user || !user.permissions.includes('CREATE_INVENTORY')) {
                throw new GraphQLError('Insufficient permissions', { extensions: { code: 'FORBIDDEN' } });
            }

            const newItem = new InventoryItem({
                ...input,
                category: input.categoryId,
                supplier: input.supplierId,
                metadata: {
                    createdBy: user.id,
                    updatedBy: user.id
                }
            });

            await newItem.save();
            return await newItem.populate(['category', 'supplier']);
        },
        updateInventoryItem: async (_, { id, input }, { user }) => {
            if (!user || !user.permissions.includes('UPDATE_INVENTORY')) {
                throw new GraphQLError('Insufficient permissions', { extensions: { code: 'FORBIDDEN' } });
            }

            const item = await InventoryItem.findByIdAndUpdate(
                id,
                {
                    ...input,
                    category: input.categoryId,
                    supplier: input.supplierId,
                    'metadata.updatedBy': user.id
                },
                { new: true }
            ).populate(['category', 'supplier']);

            if (!item) throw new GraphQLError('Item not found', { extensions: { code: 'NOT_FOUND' } });
            return item;
        },
        deleteInventoryItem: async (_, { id }, { user }) => {
            if (!user || !user.permissions.includes('DELETE_INVENTORY')) {
                throw new GraphQLError('Insufficient permissions', { extensions: { code: 'FORBIDDEN' } });
            }
            const result = await InventoryItem.findByIdAndDelete(id);
            return !!result;
        },
        updateStock: async (_, { id, quantity }, { user }) => {
            if (!user || !user.permissions.includes('UPDATE_INVENTORY')) {
                throw new GraphQLError('Insufficient permissions', { extensions: { code: 'FORBIDDEN' } });
            }
            const item = await InventoryItem.findByIdAndUpdate(
                id,
                {
                    $set: { 'stock.quantity': quantity },
                    'metadata.updatedBy': user.id,
                    'metadata.lastStockUpdate': new Date()
                },
                { new: true }
            ).populate(['category', 'supplier']);
            if (!item) throw new GraphQLError('Item not found', { extensions: { code: 'NOT_FOUND' } });
            return item;
        },
        updateInventoryStatus: async (_, { id, status }, { user }) => {
            if (!user || !user.permissions.includes('UPDATE_INVENTORY')) {
                throw new GraphQLError('Insufficient permissions', { extensions: { code: 'FORBIDDEN' } });
            }
            const item = await InventoryItem.findByIdAndUpdate(
                id,
                {
                    status,
                    'metadata.updatedBy': user.id
                },
                { new: true }
            ).populate(['category', 'supplier']);
            if (!item) throw new GraphQLError('Item not found', { extensions: { code: 'NOT_FOUND' } });
            return item;
        }
    }
};

module.exports = inventoryResolvers;
