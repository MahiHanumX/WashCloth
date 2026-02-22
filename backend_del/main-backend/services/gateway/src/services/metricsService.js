const prometheus = require('prom-client');
const winston = require('winston');
const logger = winston.createLogger({
    level: 'info',
    format: winston.format.json(),
    transports: [new winston.transports.Console()],
});
class MetricsService {
    static initializeMetrics() {
        prometheus.collectDefaultMetrics();
        this.httpRequestDuration = new prometheus.Histogram({
            name: 'http_request_duration_seconds',
            help: 'Duration of HTTP requests in seconds',
            labelNames: ['method', 'route', 'status'],
            buckets: [0.1, 0.5, 1, 2, 5],
        });
        this.httpRequestTotal = new prometheus.Counter({
            name: 'http_requests_total',
            help: 'Total HTTP requests',
            labelNames: ['method', 'route', 'status'],
        });
        this.serviceRequestDuration = new prometheus.Histogram({
            name: 'service_request_duration_seconds',
            help: 'Duration of requests to backend services',
            labelNames: ['service', 'endpoint', 'status'],
            buckets: [0.1, 0.5, 1, 2, 5],
        });
        this.circuitBreakerState = new prometheus.Gauge({
            name: 'circuit_breaker_state',
            help: 'Circuit breaker state (0=CLOSED, 1=OPEN, 2=HALF_OPEN)',
            labelNames: ['service'],
        });
        this.cacheHits = new prometheus.Counter({
            name: 'cache_hits_total',
            help: 'Total cache hits',
            labelNames: ['key'],
        });
        this.cacheMisses = new prometheus.Counter({
            name: 'cache_misses_total',
            help: 'Total cache misses',
            labelNames: ['key'],
        });
        logger.info('Prometheus metrics initialized');
    }
    static middleware() {
        return (req, res, next) => {
            const start = Date.now();
            res.on('finish', () => {
                const duration = (Date.now() - start) / 1000;
                const route = req.route?.path || req.path;
                this.httpRequestDuration
                    .labels(req.method, route, res.statusCode)
                    .observe(duration);
                this.httpRequestTotal
                    .labels(req.method, route, res.statusCode)
                    .inc();
            });
            next();
        };
    }
    static metricsEndpoint(req, res) {
        res.set('Content-Type', prometheus.register.contentType);
        res.end(prometheus.register.metrics());
    }
}
MetricsService.initializeMetrics();
module.exports = MetricsService;