const User = require('../models/User');
const Address = require('../models/Address');

class CustomerService {
    static async getCustomerById(id) {
        return await User.findById(id);
    }

    static async updateProfile(customerId, updates) {
        return await User.findByIdAndUpdate(customerId, updates, { new: true, runValidators: true });
    }

    static async getAddresses(customerId, type) {
        const query = { customerId, isActive: true };
        if (type) query.type = type;
        return await Address.find(query);
    }

    static async createAddress(customerId, data) {
        if (data.isDefault) {
            await Address.updateMany({ customerId, isDefault: true }, { isDefault: false });
        }
        const address = new Address({ customerId, ...data });
        return await address.save();
    }

    static async updateAddress(addressId, data) {
        return await Address.findByIdAndUpdate(addressId, data, { new: true });
    }

    static async deleteAddress(addressId) {
        await Address.findByIdAndUpdate(addressId, { isActive: false });
        return true;
    }
}

module.exports = CustomerService;
