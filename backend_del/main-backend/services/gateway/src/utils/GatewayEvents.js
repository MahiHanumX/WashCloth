const EventEmitter = require('events');

class GatewayEvents extends EventEmitter {
    constructor() {
        super();
        this.EVENTS = {
            SERVICE_DOWN: 'SERVICE_DOWN',
            HIGH_LATENCY: 'HIGH_LATENCY',
            REQUEST_FAILED: 'REQUEST_FAILED'
        };
    }

    emitServiceDown(serviceName, error) {
        this.emit(this.EVENTS.SERVICE_DOWN, { service: serviceName, error });
    }

    emitHighLatency(serviceName, duration) {
        this.emit(this.EVENTS.HIGH_LATENCY, { service: serviceName, duration });
    }
}

// Singleton
module.exports = new GatewayEvents();
