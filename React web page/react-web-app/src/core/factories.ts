import { GraphQLAuthService } from '../infrastructure/repositories/GraphQLAuthService';
import { StorageService } from '../infrastructure/services/StorageService';
import type { IStorageService } from '../infrastructure/services/StorageService';
import type { IAuthService } from '../domain/entities/User';

/**
 * Factory Design Pattern: Service Factory
 */
export class ServiceFactory {
    private static authService: IAuthService;

    public static getAuthService(): IAuthService {
        if (!this.authService) {
            // We can easily swap implementations here (e.g., MockAuthService for testing)
            this.authService = new GraphQLAuthService();
        }
        return this.authService;
    }

    private static storageService: IStorageService;

    public static getStorageService(): IStorageService {
        if (!this.storageService) {
            this.storageService = new StorageService();
        }
        return this.storageService;
    }
}

/**
 * Abstract Factory Pattern: UI Component Factory
 * Creates UI elements based on roles or themes
 */
export interface IButtonProps {
    label: string;
    onClick: () => void;
    variant?: 'primary' | 'secondary' | 'danger';
}

export class UIFactory {
    public static createButton(props: IButtonProps, role?: string) {
        // For example, ADMINs might see a different button style automatically
        const baseStyle = "px-6 py-3 rounded-xl font-semibold transition-all shadow-lg active:scale-95 flex items-center justify-center gap-2";

        // In a real app, these would be actual React components
        return {
            className: `${baseStyle} ${props.variant === 'danger' ? 'bg-red-500 hover:bg-red-600' :
                role === 'ADMIN' ? 'bg-indigo-600 hover:bg-indigo-700' :
                    'bg-blue-500 hover:bg-blue-600'
                } text-white`,
            ...props
        };
    }
}
