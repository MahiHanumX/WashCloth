// Visitor Interface
class Visitor {
    visitRole(role) { }
    visitPermission(permission) { }
}

// Concrete Visitor: Audit Report
class AuditVisitor extends Visitor {
    constructor() {
        super();
        this.report = [];
    }

    visitRole(role) {
        this.report.push(`[Role] ${role.name}`);
    }

    visitPermission(permission) {
        this.report.push(`  - [Perm] ${permission.name}`);
    }

    getReport() {
        return this.report.join('\n');
    }
}

// Iterator Interface
class Iterator {
    hasNext() { }
    next() { }
}

// Concrete Iterator for PermissionComposite (DFS)
class PermissionIterator extends Iterator {
    constructor(root) {
        super();
        this.stack = [root];
    }

    hasNext() {
        return this.stack.length > 0;
    }

    next() {
        if (!this.hasNext()) return null;
        const current = this.stack.pop();

        // If it's a Role, add children to stack (reverse for correct order)
        if (current.children) {
            for (let i = current.children.length - 1; i >= 0; i--) {
                this.stack.push(current.children[i]);
            }
        }
        return current;
    }
}

// Update Composite to accept Visitor
// We need to Monkey-Patch or update the original file. 
// For this example, I'll provide a wrapper function to demonstrate visiting.

function traverseAndVisit(rootComponent, visitor) {
    const iterator = new PermissionIterator(rootComponent);
    while (iterator.hasNext()) {
        const component = iterator.next();
        if (component.children) {
            visitor.visitRole(component);
        } else {
            visitor.visitPermission(component);
        }
    }
}

module.exports = { AuditVisitor, PermissionIterator, traverseAndVisit };
