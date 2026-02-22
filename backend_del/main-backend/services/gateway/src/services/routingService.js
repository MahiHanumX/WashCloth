const winston = require('winston');
const logger = winston.createLogger({
    level: 'info',
    format: winston.format.json(),
    transports: [new winston.transports.Console()],
});
class RoutingService {
    constructor() {
        this.routes = [];
        this.routeCache = new Map();
    }

    addRoute(config) {
        const {
            method = 'GET',
            path,
            service,
            middleware = [],
            transform = null,
            cache = null,
            rateLimit = null,
            auth = true,
        } = config;
        const route = {
            method: method.toUpperCase(),
            path,
            service,
            middleware,
            transform,
            cache,
            rateLimit,
            auth,
            pattern: this.compilePattern(path),
        };
        this.routes.push(route);
        logger.info(`Route registered: ${method.toUpperCase()} ${path} -&gt; ${service}`);
    }

    compilePattern(path) {
        // Convert /api/v1/orders/:id/items/:itemId to regex
        const pattern = path
            .split('/')
            .map((segment) => {
                if (segment.startsWith(':')) {
                    const param = segment.slice(1);
                    return `(?&lt;${param}&gt;[^/]+)`;
                }
                return segment;
            })
            .join('\\/');
        return {
            regex: new RegExp(`^${pattern}$`),
            params: (path.match(/:\w+/g) || []).map((p) => p.slice(1)),
        };
    }

    findRoute(method, path) {
        const cacheKey = `${method}:${path}`;
        // Check cache
        if (this.routeCache.has(cacheKey)) {
            return this.routeCache.get(cacheKey);
        }
        // Find matching route
        for (const route of this.routes) {
            if (route.method !== method.toUpperCase()) continue;
            const match = path.match(route.pattern.regex);
            if (match) {
                const result = {
                    ...route,
                    params: match.groups || {},
                };
                // Cache result
                this.routeCache.set(cacheKey, result);
                return result;
            }
        }
        return null;
    }

    getAllRoutes() {
        return this.routes.map((route) =>
        ({
            method: route.method,
            path: route.path,
            service: route.service,
            middleware: route.middleware.map((m) => m.name || 'anonymous'),
        }));
    }
    /**
     * Clear route cache
     */
    clearCache() {
        this.routeCache.clear();
    }
}
module.exports = RoutingService;