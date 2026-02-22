// Abstract Expression
class Expression {
    interpret(context) { throw new Error('Not implemented'); }
}

// Terminal Expression
class FieldExpression extends Expression {
    constructor(field, value) {
        super();
        this.field = field;
        this.value = value;
    }

    interpret(mongoQuery) {
        // "tier:VIP" -> { tier: 'VIP' }
        if (this.value === 'true') mongoQuery[this.field] = true;
        else if (this.value === 'false') mongoQuery[this.field] = false;
        else mongoQuery[this.field] = this.value;
    }
}

// Non-Terminal Expression (AND)
class AndExpression extends Expression {
    constructor(expr1, expr2) {
        super();
        this.expr1 = expr1;
        this.expr2 = expr2;
    }

    interpret(mongoQuery) {
        this.expr1.interpret(mongoQuery);
        this.expr2.interpret(mongoQuery);
    }
}

class SearchInterpreter {
    // Parse "tier:VIP AND verified:true"
    static parse(queryString) {
        const tokens = queryString.split(' AND ');
        let root = null;

        for (const token of tokens) {
            const [key, value] = token.split(':');
            const expr = new FieldExpression(key.trim(), value.trim());

            if (!root) {
                root = expr;
            } else {
                root = new AndExpression(root, expr);
            }
        }
        return root;
    }

    static toMongo(queryString) {
        const mongoQuery = {};
        const expr = this.parse(queryString);
        if (expr) {
            expr.interpret(mongoQuery);
        }
        return mongoQuery;
    }
}

module.exports = SearchInterpreter;
