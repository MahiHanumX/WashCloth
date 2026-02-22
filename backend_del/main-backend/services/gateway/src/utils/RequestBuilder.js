const { v4: uuidv4 } = require('uuid');

class RequestBuilder {
    constructor() {
        this.request = {
            method: 'GET',
            headers: {
                'Content-Type': 'application/json',
                'X-Request-ID': uuidv4()
            },
            timeout: 5000,
            data: null
        };
    }

    setMethod(method) {
        this.request.method = method;
        return this;
    }

    setUrl(url) {
        this.request.url = url;
        return this;
    }

    setHeaders(headers) {
        this.request.headers = { ...this.request.headers, ...headers };
        return this;
    }

    setBody(data) {
        this.request.data = data;
        return this;
    }

    setTimeout(timeout) {
        this.request.timeout = timeout;
        return this;
    }

    addCorrelationId(id) {
        if (id) {
            this.request.headers['X-Correlation-ID'] = id;
        }
        return this;
    }

    build() {
        if (!this.request.url) {
            throw new Error('URL is required for building a request');
        }
        return this.request;
    }
}

module.exports = RequestBuilder;
