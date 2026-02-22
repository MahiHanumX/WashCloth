/**
 * Proxy Pattern: Controls access to sensitive user data.
 */

class UserSecurityProxy {
    constructor(user, currentUserRole) {
        this.user = user;
        this.role = currentUserRole;
    }

    get email() {
        return this.user.email;
    }

    get phone() {
        if (this.role === 'ADMIN' || this.role === 'OWNER') {
            return this.user.phone;
        }
        return '***-***-****'; // Masked
    }

    get ssn() {
        if (this.role === 'ADMIN') {
            return this.user.ssn;
        }
        return undefined; // Hide completely
    }

    toJSON() {
        return {
            id: this.user.id,
            email: this.email,
            phone: this.phone,
            // SSN only if permitted
            ...(this.role === 'ADMIN' ? { ssn: this.user.ssn } : {})
        };
    }
}

module.exports = UserSecurityProxy;
