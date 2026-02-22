const UserRepository = require('../repositories/UserRepository');
const AddressRepository = require('../repositories/AddressRepository');
const { logAudit } = require('../utils/decorators');

class CustomerQueryService {
    async getCustomerById(id, currentUser) {
        const user = await UserRepository.findById(id);
        if (!user) return null;

        const UserSecurityProxy = require('../utils/UserSecurityProxy');
        return new UserSecurityProxy(user, currentUser?.role || 'CUSTOMER');
    }

    async getAddresses(customerId, type) {
        return await AddressRepository.findByCustomerId(customerId, type);
    }
}

logAudit(CustomerQueryService);
module.exports = new CustomerQueryService();
