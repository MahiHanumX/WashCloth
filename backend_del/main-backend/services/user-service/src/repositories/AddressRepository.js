const Address = require('../models/Address');

class AddressRepository {
    async findById(id) {
        return await Address.findById(id);
    }

    async findByCustomerId(customerId, type) {
        const query = { customerId, isActive: true };
        if (type) query.type = type;
        return await Address.find(query);
    }

    async create(addressData) {
        const address = new Address(addressData);
        return await address.save();
    }

    async update(id, updateData) {
        return await Address.findByIdAndUpdate(id, updateData, { new: true });
    }

    async delete(id) {
        return await Address.findByIdAndUpdate(id, { isActive: false }, { new: true });
    }

    async clearDefault(customerId) {
        return await Address.updateMany(
            { customerId, isDefault: true },
            { isDefault: false }
        );
    }
}

module.exports = new AddressRepository();
