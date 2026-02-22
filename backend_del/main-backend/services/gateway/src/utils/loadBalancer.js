class LoadBalancer {
    static roundRobin(servers = [], counter = 0) {
        if (servers.length === 0) return null;
        const index = counter % servers.length;
        return servers[index];
    }

    static weightedRoundRobin(servers = [], counter = 0) {
        if (servers.length === 0) return null;

        const weighted = [];
        servers.forEach(server => {
            const weight = server.weight || 1;
            for (let i = 0; i < weight; i++) {
                weighted.push(server);
            }
        });

        if (weighted.length === 0) return servers[0];
        return weighted[counter % weighted.length];
    }

    static random(servers = []) {
        if (servers.length === 0) return null;
        return servers[Math.floor(Math.random() * servers.length)];
    }
}

module.exports = LoadBalancer;
