export type UserRole = 'ADMIN' | 'USER' | 'STAFF';


export interface Category {
    id: string;
    name: string;
    slug: string;
    description?: string;
    image?: string;
    isActive: boolean;
    createdAt: string;
}

export interface CategoryInput {
    name: string;
    description?: string;
    image?: any;
    slug: string;
}

export interface CategoryResponse {
    createCategory: Category;
}

export interface Service {
    id: string;
    name: string;
    code?: string;
    image?: string;
    description?: string;
    price?: number;
    serviceRunTime?: number;
    days?: number;
    months?: number;
    years?: number;
    isActive: boolean;
    categoryId?: string;
    createdAt?: string;
}

export interface ServiceInput {
    name: string;
    categoryId: string;
    price: number;
    serviceRunTime?: number;
    days?: number;
    months?: number;
    years?: number;
    description?: string;
    image?: any;
    code?: string;
    isActive?: boolean;
}

export interface ServiceResponse {
    createService: Service;
}

export interface User {
    id: string;
    email: string;
    name: string;
    role: UserRole;
    avatar?: string;
    permissions?: string[];
    username?: string;
}

export interface AuthResponse {
    token: string;
    user: User;
}

export interface AdminRegisterResponse {
    success: boolean;
    message: string;
    accessToken: string;
    refreshToken: string;
    admin: User;
}

export interface AdminLoginResponse {
    success: boolean;
    message: string;
    accessToken: string;
    refreshToken: string;
    admin: {
        id: string;
        email: string;
        role: UserRole;
        username: string;
    };
}

export interface AdminRegisterInput {
    email: string;
    username: string;
    role: string;
    permissions: string[];
}

export interface IAuthService {
    login(email: string, password: string): Promise<AuthResponse>;
    adminLogin(email: string, password: string): Promise<AdminLoginResponse>;
    adminRegister(input: AdminRegisterInput): Promise<AdminRegisterResponse>;
    createCategory(input: CategoryInput): Promise<Category>;
    createService(input: ServiceInput): Promise<Service>;
    logout(): void;
    getCurrentUser(): User | null;
}
