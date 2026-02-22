const DataLoader = require('dataloader');
const Wallet = require('../models/Wallet');

const createLoaders = () => {
    return {
        wallet: new DataLoader(async (customerIds) => {
            const wallets = await Wallet.find({ customerId: { $in: customerIds } });
            const walletMap = wallets.reduce((acc, wallet) => {
                acc[wallet.customerId.toString()] = wallet;
                return acc;
            }, {});
            return customerIds.map(id => walletMap[id.toString()] || null);
        })
    };
};

module.exports = createLoaders;
