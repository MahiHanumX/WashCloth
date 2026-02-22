class LoadBalancingStrategy {
    getNextUrl(serviceName, urls) { throw new Error('Not implemented'); }
}

class RoundRobinStrategy extends LoadBalancingStrategy {
    constructor() {
        super();
        this.counters = new Map();
    }

    getNextUrl(serviceName, urls) {
        if (!urls || urls.length === 0) return null;
        if (urls.length === 1) return urls[0];

        let index = this.counters.get(serviceName) || 0;
        const url = urls[index % urls.length];

        index = (index + 1) % urls.length;
        this.counters.set(serviceName, index);

        return url;
    }
}

class RandomStrategy extends LoadBalancingStrategy {
    getNextUrl(serviceName, urls) {
        if (!urls || urls.length === 0) return null;
        return urls[Math.floor(Math.random() * urls.length)];
    }
}

module.exports = { RoundRobinStrategy, RandomStrategy };
