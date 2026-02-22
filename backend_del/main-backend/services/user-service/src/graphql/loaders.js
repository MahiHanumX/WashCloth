const DataLoader = require('dataloader');
const User = require('../models/User');
const Address = require('../models/Address');

/**
 * Creates DataLoaders for a single request
 */
const createLoaders = () => {
    return {
        // Batch load users by ID
        user: new DataLoader(async (ids) => {
            const users = await User.find({ _id: { $in: ids } });
            // Map results back to the order of IDs
            const userMap = users.reduce((acc, user) => {
                acc[user._id.toString()] = user;
                return acc;
            }, {});
            return ids.map(id => userMap[id.toString()] || null);
        }),

        // Batch load default addresses for users
        defaultAddress: new DataLoader(async (customerIds) => {
            const addresses = await Address.find({
                customerId: { $in: customerIds },
                isDefault: true
            });
            const addressMap = addresses.reduce((acc, addr) => {
                acc[addr.customerId.toString()] = addr;
                return acc;
            }, {});
            return customerIds.map(id => addressMap[id.toString()] || null);
        })
    };
};

module.exports = createLoaders;
