const UserRepository = require('../repositories/UserRepository');

class RegisterUserCommand {
    constructor(userData) {
        this.userData = userData;
    }

    async execute() {
        const AuthService = require('./AuthService');
        return await AuthService.register(this.userData);
    }
}
class UpdateProfileCommand {
    constructor(userId, updates) {
        this.userId = userId;
        this.updates = updates;
    }

    async execute() {
        const CustomerCommandService = require('./CustomerCommandService');
        return await CustomerCommandService.updateProfile(this.userId, this.updates);
    }
}
module.exports = { RegisterUserCommand, UpdateProfileCommand };
