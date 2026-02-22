import React, { useState, useEffect } from 'react';
import { ToastService, UniversalLoader } from '../components/UniversalToast';
import DashboardLayout from '../components/DashboardLayout';
import { motion } from 'framer-motion';
import { Upload, X, Save, ArrowLeft, Loader2 } from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import { ServiceFactory } from '../../core/factories';

const AddCategoryPage: React.FC = () => {
    const navigate = useNavigate();
    const [name, setName] = useState('');
    const [image, setImage] = useState<File | null>(null);
    const [imagePreview, setImagePreview] = useState<string | null>(null);
    const [isLoading, setIsLoading] = useState(false);

    // Cleanup preview URL to prevent memory leaks
    useEffect(() => {
        return () => {
            if (imagePreview) {
                URL.revokeObjectURL(imagePreview);
            }
        };
    }, [imagePreview]);

    const handleImageChange = (e: React.ChangeEvent<HTMLInputElement>) => {
        if (e.target.files && e.target.files[0]) {
            const file = e.target.files[0];
            setImage(file);
            setImagePreview(URL.createObjectURL(file));
        }
    };

    const handleRemoveImage = () => {
        setImage(null);
        setImagePreview(null);
    };

    const handleSubmit = async (e: React.FormEvent) => {
        e.preventDefault();
        setIsLoading(true);
        // Show loading toast
        const toastId = ToastService.loading('Saving category...');

        try {
            let imageUrl: any = image;
            if (image && image instanceof File) {
                const storageService = ServiceFactory.getStorageService();
                imageUrl = await storageService.uploadImage(image);
            }

            const authService = ServiceFactory.getAuthService();
            await authService.createCategory({
                name,
                description: '',
                image: imageUrl,
                slug: name.toLowerCase().replace(/ /g, '-').replace(/[^\w-]+/g, '')
            });

            ToastService.dismiss(toastId);
            ToastService.success('Category created successfully!');
            navigate('/categories');
        } catch (error) {
            console.error('Failed to create category:', error);
            ToastService.dismiss(toastId);
            ToastService.error('Failed to create category. Please try again.');
        } finally {
            setIsLoading(false);
        }
    };

    return (
        <DashboardLayout
            title="Add Category"
            actionLabel=""
            onAction={() => { }}
            showSearch={false}
        >
            <UniversalLoader isLoading={isLoading} message="Creating Category..." />
            <div className="max-w-5xl mx-auto">
                <button
                    onClick={() => navigate('/categories')}
                    className="flex items-center gap-2 text-slate-400 hover:text-white mb-6 transition-colors"
                >
                    <ArrowLeft size={18} />
                    <span>Back to Categories</span>
                </button>

                <motion.div
                    initial={{ opacity: 0, y: 20 }}
                    animate={{ opacity: 1, y: 0 }}
                    className="glass rounded-[2rem] p-8 border border-white/5"
                >
                    <form onSubmit={handleSubmit} className="space-y-6">
                        {/* Image Upload */}
                        <div className="space-y-2">
                            <label className="block text-xs font-bold text-slate-400 uppercase tracking-widest">
                                Category Image
                            </label>
                            <div className="relative group">
                                <div className={`aspect-video w-full rounded-2xl border-2 border-dashed ${imagePreview ? 'border-transparent' : 'border-slate-700 hover:border-blue-500'} bg-black/20 flex flex-col items-center justify-center transition-colors overflow-hidden`}>
                                    {imagePreview ? (
                                        <>
                                            <img
                                                src={imagePreview}
                                                alt="Preview"
                                                className="w-full h-full object-contain"
                                            />
                                            <div className="absolute inset-0 bg-black/50 opacity-0 group-hover:opacity-100 transition-opacity flex items-center justify-center">
                                                <button
                                                    type="button"
                                                    onClick={handleRemoveImage}
                                                    className="bg-red-500 p-2 rounded-full text-white hover:bg-red-600 transition-colors"
                                                >
                                                    <X size={20} />
                                                </button>
                                            </div>
                                        </>
                                    ) : (
                                        <label className="cursor-pointer flex flex-col items-center gap-2 p-6 w-full h-full justify-center">
                                            <Upload className="w-8 h-8 text-slate-500 group-hover:text-blue-500 transition-colors" />
                                            <span className="text-slate-500 font-medium group-hover:text-blue-400 transition-colors">Click to upload image</span>
                                            <input
                                                type="file"
                                                accept="image/*"
                                                className="hidden"
                                                onChange={handleImageChange}
                                            />
                                        </label>
                                    )}
                                </div>
                            </div>
                        </div>

                        {/* Name Input */}
                        <div className="space-y-2">
                            <label htmlFor="name" className="block text-xs font-bold text-slate-400 uppercase tracking-widest">
                                Category Name
                            </label>
                            <input
                                id="name"
                                type="text"
                                value={name}
                                onChange={(e) => setName(e.target.value)}
                                placeholder="e.g., Casual Wear"
                                className="w-full bg-black/20 border border-white/10 rounded-xl px-4 py-3 text-white placeholder:text-slate-600 focus:outline-none focus:border-blue-500 transition-colors"
                                required
                            />
                        </div>

                        {/* Submit Button */}
                        <div className="pt-4">
                            <button
                                type="submit"
                                disabled={isLoading}
                                className={`w-full bg-blue-600 hover:bg-blue-700 text-white font-bold py-3 px-6 rounded-xl flex items-center justify-center gap-2 transition-all ${isLoading ? 'opacity-70 cursor-wait' : 'active:scale-95'}`}
                            >
                                {isLoading ? <Loader2 className="animate-spin" size={20} /> : <Save size={20} />}
                                <span>{isLoading ? 'Saving...' : 'Save Category'}</span>
                            </button>
                        </div>
                    </form>
                </motion.div>
            </div>
        </DashboardLayout>
    );
};

export default AddCategoryPage;
