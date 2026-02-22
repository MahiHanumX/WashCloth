import { gql } from '@apollo/client';
import ApolloClientManager from '../api/ApolloClient';
import type { IAuthService, AuthResponse, User, AdminRegisterInput, AdminRegisterResponse, AdminLoginResponse, CategoryInput, Category, ServiceInput, Service } from '../../domain/entities/User';

/**
 * GraphQL Mutations
 */
const LOGIN_MUTATION = gql`
  mutation Login($email: String!, $password: String!) {
    login(email: $email, password: $password) {
      token
      user {
        id
        email
        name
        role
        avatar
      }
    }
  }
`;

const ADMIN_LOGIN_MUTATION = gql`
  mutation AdminLogin($email: String!, $password: String!) {
    adminLogin(input: {
      email: $email,
      password: $password
    }) {
      success
      message
      accessToken
      refreshToken
      admin {
        id
        email
        role
        username
      }
    }
  }
`;

const ADMIN_REGISTER_MUTATION = gql`
  mutation AdminRegister($input: AdminRegisterInput!) {
    adminRegister(input: $input) {
      success
      message
      accessToken
      refreshToken
      admin {
        id
        email
        username
        role
        permissions
      }
    }
  }
`;

const CREATE_CATEGORY_MUTATION = gql`
  mutation CreateCategory($input: CategoryInput!) {
    createCategory(input: $input) {
      id
      name
      slug
      description
      image
      isActive
      createdAt
    }
  }
`;

const CREATE_SERVICE_MUTATION = gql`
  mutation CreateService($input: ServiceInput!) {
    createService(input: $input) {
      id
      name
      code
      price
      description
      image
      serviceRunTime
      days
      months
      years
      isActive
      createdAt
    }
  }
`;

/**
 * Infrastructure implementation of AuthService using GraphQL
 */
export class GraphQLAuthService implements IAuthService {
  private client = ApolloClientManager.getInstance();

  async adminLogin(email: string, password: string): Promise<AdminLoginResponse> {
    const { data } = await this.client.mutate<{ adminLogin: AdminLoginResponse }>({
      mutation: ADMIN_LOGIN_MUTATION,
      variables: { email, password },
    });

    if (data && data.adminLogin) {
      if (data.adminLogin.success) {
        localStorage.setItem('auth_token', data.adminLogin.accessToken);
        localStorage.setItem('refresh_token', data.adminLogin.refreshToken);

        // Map admin to User format and store
        const user = {
          ...data.adminLogin.admin,
          name: data.adminLogin.admin.username // Map username to name as required by User interface
        };
        localStorage.setItem('user', JSON.stringify(user));
        return data.adminLogin;
      }
    }
    throw new Error('Admin login failed');
  }

  async login(email: string, password: string): Promise<AuthResponse> {
    const { data } = await this.client.mutate<{ login: AuthResponse }>({
      mutation: LOGIN_MUTATION,
      variables: { email, password },
    });

    if (data && data.login) {
      localStorage.setItem('auth_token', data.login.token);
      localStorage.setItem('user', JSON.stringify(data.login.user));
      return data.login;
    }

    throw new Error('Login failed');
  }

  async adminRegister(input: AdminRegisterInput): Promise<AdminRegisterResponse> {
    const { data } = await this.client.mutate<{ adminRegister: AdminRegisterResponse }>({
      mutation: ADMIN_REGISTER_MUTATION,
      variables: { input },
    });

    if (data && data.adminRegister) {
      if (data.adminRegister.success) {
        // Store tokens and user details similar to login
        localStorage.setItem('auth_token', data.adminRegister.accessToken);
        // We map 'admin' from response to standard 'user' structure in local storage
        localStorage.setItem('user', JSON.stringify(data.adminRegister.admin));
      }
      return data.adminRegister;
    }

    throw new Error('Admin registration failed');
  }

  logout(): void {
    localStorage.removeItem('auth_token');
    localStorage.removeItem('user');
    this.client.clearStore();
  }

  private isTokenExpired(token: string): boolean {
    try {
      const base64Url = token.split('.')[1];
      if (!base64Url) {
        console.error('Core: Token is not a valid JWT (missing payload).');
        return true;
      }
      const base64 = base64Url.replace(/-/g, '+').replace(/_/g, '/');
      const jsonPayload = decodeURIComponent(atob(base64).split('').map(function (c) {
        return '%' + ('00' + c.charCodeAt(0).toString(16)).slice(-2);
      }).join(''));

      const { exp } = JSON.parse(jsonPayload);
      if (!exp) return false;

      const isExpired = Date.now() >= exp * 1000;
      if (isExpired) {
        console.warn(`Core: Token expired. Exp: ${new Date(exp * 1000).toLocaleString()} vs Now: ${new Date().toLocaleString()}`);
      }
      return isExpired;
    } catch (error) {
      console.error('Core: Token validation error:', error);
      return true;
    }
  }

  getCurrentUser(): User | null {
    const token = localStorage.getItem('auth_token');
    const userJson = localStorage.getItem('user');

    if (!token || !userJson) {
      if (token || userJson) {
        this.logout();
      }
      return null;
    }

    if (this.isTokenExpired(token)) {
      this.logout();
      return null;
    }

    try {
      return JSON.parse(userJson);
    } catch (e) {
      this.logout();
      return null;
    }
  }
  async createCategory(input: CategoryInput): Promise<Category> {
    const { data } = await this.client.mutate<{ createCategory: Category }>({
      mutation: CREATE_CATEGORY_MUTATION,
      variables: { input },
    });

    if (data?.createCategory) {
      return data.createCategory;
    }
    throw new Error('Failed to create category');
  }

  async createService(input: ServiceInput): Promise<Service> {
    const { data } = await this.client.mutate<{ createService: Service }>({
      mutation: CREATE_SERVICE_MUTATION,
      variables: { input },
    });

    if (data?.createService) {
      return data.createService;
    }
    throw new Error('Failed to create service');
  }
}
