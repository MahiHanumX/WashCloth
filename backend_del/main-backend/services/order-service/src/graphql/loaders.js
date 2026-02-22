const DataLoader = require('dataloader');
const Order = require('../models/Order');

const createLoaders = () => {
    return {
        order: new DataLoader(async (ids) => {
            const orders = await Order.find({ _id: { $in: ids } });
            const orderMap = orders.reduce((acc, order) => {
                acc[order._id.toString()] = order;
                return acc;
            }, {});
            return ids.map(id => orderMap[id.toString()] || null);
        })
    };
};

module.exports = createLoaders;
