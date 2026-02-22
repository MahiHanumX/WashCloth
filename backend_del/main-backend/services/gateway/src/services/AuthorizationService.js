class AuthorizationService {
    /**
     * Check if user has specific permission (supporting wildcards)
     */
    static hasPermission(user, requiredPermission) {
        if (!user || !user.permissions) return false;

        // Exact match
        if (user.permissions.includes(requiredPermission)) return true;

        // Wildcard match (e.g., 'orders:*' matches 'orders:create')
        const parts = requiredPermission.split(':');
        const wildcardPermission = parts[0] + ':*';
        return user.permissions.includes(wildcardPermission);
    }

    /**
     * Check if user has specific role
     */
    static hasRole(user, requiredRole) {
        if (!user || !user.roles) return false;
        return user.roles.includes(requiredRole);
    }

    /**
     * Check resource ownership
     */
    static isOwner(user, resource) {
        if (!user || !resource) return false;
        const userId = user.id || user._id;
        return userId.toString() === (resource.userId || resource.customerId || resource.ownerId)?.toString();
    }

    static isAdmin(user) {
        return this.hasRole(user, 'ADMIN') || user.tier === 'VIP';
    }
}

module.exports = AuthorizationService;
