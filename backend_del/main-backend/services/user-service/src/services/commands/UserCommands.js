const UserRepository = require('../../repositories/UserRepositoryProxy');

// Memento
class UserMemento {
    constructor(state) {
        this.state = JSON.parse(JSON.stringify(state)); // Deep copy
    }

    getState() {
        return this.state;
    }
}

// Command Interface
class Command {
    async execute() { throw new Error('Not implemented'); }
    async undo() { throw new Error('Not implemented'); }
}

// Concrete Command: Update Profile
class UpdateProfileCommand extends Command {
    constructor(userId, newProfileData) {
        super();
        this.userId = userId;
        this.newProfileData = newProfileData;
        this.backup = null; // Memento
    }

    async execute() {
        const user = await UserRepository.findById(this.userId);
        if (!user) throw new Error('User not found');

        // Save state before update
        this.backup = new UserMemento(user);

        // Perform update
        return await UserRepository.update(this.userId, this.newProfileData);
    }

    async undo() {
        if (!this.backup) return;

        const previousState = this.backup.getState();
        // Restore specific fields or full object? Ideally full object restore logic
        // For mongo, we might map specific fields back

        // Simplified restore:
        return await UserRepository.update(this.userId, previousState);
    }
}

// Invoker
class CommandInvoker {
    constructor() {
        this.history = [];
    }

    async executeCommand(command) {
        this.history.push(command);
        return await command.execute();
    }

    async undoLast() {
        if (this.history.length > 0) {
            const command = this.history.pop();
            return await command.undo();
        }
    }
}

module.exports = { UpdateProfileCommand, CommandInvoker };
