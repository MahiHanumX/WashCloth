class AccountState {
    constructor(userContext) {
        this.context = userContext;
    }

    login() { throw new Error('Method not implemented'); }
    updateProfile() { throw new Error('Method not implemented'); }
}

class ActiveState extends AccountState {
    login() {
        console.log('User is active. Login allowed.');
        return true;
    }

    updateProfile() {
        console.log('User is active. Profile update allowed.');
        return true;
    }
}

class SuspendedState extends AccountState {
    login() {
        throw new Error('Account is SUSPENDED. Contact support.');
    }

    updateProfile() {
        throw new Error('Account is SUSPENDED. Cannot update profile.');
    }
}

class PendingState extends AccountState {
    login() {
        throw new Error('Account is PENDING verification. Please verify email/phone.');
    }

    updateProfile() {
        // Maybe allow updates to fix email?
        console.log('User pending. Profile update allowed restrictedly.');
        return true;
    }
}

// Context
class UserContext {
    constructor(user) {
        this.user = user;
        this.setState(user.accountStatus || 'active');
    }

    setState(status) {
        switch (status.toLowerCase()) {
            case 'active': this.state = new ActiveState(this); break;
            case 'suspended': this.state = new SuspendedState(this); break;
            case 'pending': this.state = new PendingState(this); break;
            default: this.state = new ActiveState(this);
        }
    }

    login() { return this.state.login(); }
    updateProfile() { return this.state.updateProfile(); }
}

module.exports = { UserContext, ActiveState, SuspendedState, PendingState };
