class ProtocolAdapter {
    static adaptError(error) {
        // Adapt Axios/HTTP errors to GraphQL-friendly errors
        if (error.response) {
            // Upstream service returned an error
            return {
                message: error.response.data?.message || error.message,
                statusCode: error.response.status,
                original: error
            };
        } else if (error.request) {
            // No response received
            return {
                message: 'No response from upstream service',
                statusCode: 503,
                original: error
            };
        } else {
            // Setup error
            return {
                message: error.message,
                statusCode: 500,
                original: error
            };
        }
    }

    static adaptResponse(response) {
        // Standardize response format if needed
        return response.data; // Axios puts body in .data
    }
}

module.exports = ProtocolAdapter;
