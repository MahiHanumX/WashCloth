import { ApolloClient, InMemoryCache } from '@apollo/client';
import UploadHttpLink from 'apollo-upload-client/UploadHttpLink.mjs';
import { setContext } from '@apollo/client/link/context';

/**
 * Singleton Pattern: Apollo Client Instance
 */
class ApolloClientManager {
    private static instance: ApolloClient;

    private constructor() { }

    public static getInstance(): ApolloClient {
        if (!ApolloClientManager.instance) {
            const uploadLink = new UploadHttpLink({
                uri: 'http://localhost:4005/graphql',
                headers: {
                    'Apollo-Require-Preflight': 'true',
                }
            });

            const authLink = setContext((_, { headers }) => {
                const token = localStorage.getItem('auth_token');
                return {
                    headers: {
                        ...headers,
                        authorization: token ? `Bearer ${token}` : '',
                    },
                };
            });

            ApolloClientManager.instance = new ApolloClient({
                link: authLink.concat(uploadLink),
                cache: new InMemoryCache(),
            });
        }
        return ApolloClientManager.instance;
    }
}

export default ApolloClientManager;
