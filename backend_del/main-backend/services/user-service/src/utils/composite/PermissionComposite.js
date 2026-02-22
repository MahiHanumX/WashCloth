// Component
class AuthComponent {
    constructor(name) {
        this.name = name;
    }

    hasAccess(permission) {
        throw new Error('Not implemented');
    }
}

// Leaf
class Permission extends AuthComponent {
    hasAccess(permissionName) {
        return this.name === permissionName;
    }
}

// Composite
class Role extends AuthComponent {
    constructor(name) {
        super(name);
        this.children = [];
    }

    add(component) {
        this.children.push(component);
    }

    hasAccess(permissionName) {
        for (const child of this.children) {
            if (child.hasAccess(permissionName)) {
                return true;
            }
        }
        return false;
    }
}

module.exports = { Permission, Role };
