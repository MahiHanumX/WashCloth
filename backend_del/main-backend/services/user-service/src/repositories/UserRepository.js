const User = require('../models/User');

class UserRepository {
    async findById(id) {
        return await User.findById(id);
    }

    async findByEmail(email) {
        return await User.findOne({ email }).select('+password');
    }

    async findByPhone(phone) {
        return await User.findOne({ phone }).select('+password');
    }

    async create(userData, options = {}) {
        const EventStore = require('../models/EventStore');
        const user = new User(userData);
        const savedUser = await user.save(options);

        // Event Sourcing: Record the creation event
        await EventStore.create([{
            aggregateType: 'USER',
            aggregateId: savedUser._id.toString(),
            type: 'USER_CREATED',
            payload: userData,
            metadata: { version: 1 }
        }], options);

        return savedUser;
    }

    async update(id, updateData, options = {}) {
        const EventStore = require('../models/EventStore');
        const updatedUser = await User.findByIdAndUpdate(id, updateData, { new: true, ...options });

        // Event Sourcing: Append update event
        const lastEvent = await EventStore.findOne({ aggregateId: id }).sort({ 'metadata.version': -1 });
        const version = lastEvent ? lastEvent.metadata.version + 1 : 1;

        await EventStore.create([{
            aggregateType: 'USER',
            aggregateId: id,
            type: 'USER_UPDATED',
            payload: updateData,
            metadata: { version }
        }], options);

        return updatedUser;
    }

    async delete(id) {
        return await User.findByIdAndDelete(id);
    }

    async search(criteria) {
        return await User.find(criteria);
    }
}

module.exports = new UserRepository();
