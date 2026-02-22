import { Toaster as HotToaster, toast } from 'react-hot-toast';
import { Loader2 } from 'lucide-react';

/**
 * Singleton Toast Service
 */
export class ToastService {
    static success(message: string) {
        toast.success(message, {
            style: {
                background: '#10B981',
                color: '#fff',
                padding: '16px',
                borderRadius: '12px',
            },
            iconTheme: {
                primary: '#fff',
                secondary: '#10B981',
            },
        });
    }

    static error(message: string) {
        toast.error(message, {
            style: {
                background: '#EF4444',
                color: '#fff',
                padding: '16px',
                borderRadius: '12px',
            },
            iconTheme: {
                primary: '#fff',
                secondary: '#EF4444',
            },
        });
    }

    static loading(message: string) {
        return toast.loading(message, {
            style: {
                background: '#374151',
                color: '#fff',
                padding: '16px',
                borderRadius: '12px',
            },
        });
    }

    static dismiss(toastId?: string) {
        toast.dismiss(toastId);
    }
}

/**
 * Universal Toaster Component
 * Place this in the root of your app
 */
export const Toaster = () => (
    <HotToaster
        position="top-right"
        toastOptions={{
            duration: 4000,
        }}
    />
);

/**
 * Universal Full-Screen Loader Component
 */
export const UniversalLoader = ({ isLoading, message = 'Loading...' }: { isLoading: boolean; message?: string }) => {
    if (!isLoading) return null;

    return (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 backdrop-blur-sm">
            <div className="bg-white/10 p-8 rounded-3xl flex flex-col items-center gap-4 border border-white/20 shadow-2xl animate-in fade-in zoom-in duration-200">
                <Loader2 className="w-12 h-12 text-blue-500 animate-spin" />
                <span className="text-white font-medium text-lg tracking-wide">{message}</span>
            </div>
        </div>
    );
};
