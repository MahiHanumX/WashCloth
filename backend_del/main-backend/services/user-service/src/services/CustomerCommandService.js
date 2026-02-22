const UserRepository = require('../repositories/UserRepository');
const AddressRepository = require('../repositories/AddressRepository');
const { logAudit } = require('../utils/decorators');

class CustomerCommandService {
    async updateProfile(customerId, updates) {
        return await UserRepository.update(customerId, updates);
    }

    async createAddress(customerId, data) {
        if (data.isDefault) {
            await AddressRepository.clearDefault(customerId);
        }
        return await AddressRepository.create({ customerId, ...data });
    }

    async updateAddress(addressId, data) {
        return await AddressRepository.update(addressId, data);
    }

    async deleteAddress(addressId) {
        await AddressRepository.delete(addressId);
        return true;
    }

    async setDefaultAddress(customerId, addressId) {
        await AddressRepository.clearDefault(customerId);
        return await AddressRepository.update(addressId, { isDefault: true });
    }
}

logAudit(CustomerCommandService);
module.exports = new CustomerCommandService();
