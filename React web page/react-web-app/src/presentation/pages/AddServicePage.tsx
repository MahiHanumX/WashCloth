import React, { useState, useEffect } from 'react';
import { ToastService, UniversalLoader } from '../components/UniversalToast';
import DashboardLayout from '../components/DashboardLayout';
import { motion } from 'framer-motion';
import { Upload, X, Save, ArrowLeft, DollarSign, Clock, Loader2 } from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import { ServiceFactory } from '../../core/factories';

const categories = ['Everyday Wear', 'Delicates', 'Outerwear', 'Household'];

const AddServicePage: React.FC = () => {
    const navigate = useNavigate();
    const [name, setName] = useState('');
    const [category, setCategory] = useState(categories[0]);
    const [price, setPrice] = useState('');
    const [serviceRunTime, setServiceRunTime] = useState('');
    const [days, setDays] = useState('');
    const [months, setMonths] = useState('');
    const [years, setYears] = useState('');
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
        const toastId = ToastService.loading('Saving service...');

        try {
            let imageUrl: any = image;
            if (image && image instanceof File) {
                const storageService = ServiceFactory.getStorageService();
                imageUrl = await storageService.uploadImage(image);
            }

            const authService = ServiceFactory.getAuthService();

            await authService.createService({
                name,
                categoryId: category,
                price: parseFloat(price) || 0,
                serviceRunTime: parseInt(serviceRunTime) || 0,
                days: parseInt(days) || 0,
                months: parseInt(months) || 0,
                years: parseInt(years) || 0,
                description: '',
                image: imageUrl || '',
                isActive: true
            });
            ToastService.dismiss(toastId);
            ToastService.success('Service created successfully!');
            navigate('/services');
        } catch (error) {
            console.error('Failed to create service:', error);
            ToastService.dismiss(toastId);
            ToastService.error('Failed to create service.');
        } finally {
            setIsLoading(false);
        }
    };

    return (
        <DashboardLayout
            title="Add Service"
            actionLabel=""
            onAction={() => { }}
            showSearch={false}
        >
            <UniversalLoader isLoading={isLoading} message="Creating Service..." />
            <div className="max-w-5xl mx-auto">
                <button
                    onClick={() => navigate('/services')}
                    className="flex items-center gap-2 text-slate-400 hover:text-white mb-6 transition-colors"
                >
                    <ArrowLeft size={18} />
                    <span>Back to Services</span>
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
                                Service Image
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
                                Service Name
                            </label>
                            <input
                                id="name"
                                type="text"
                                value={name}
                                onChange={(e) => setName(e.target.value)}
                                placeholder="e.g., Wash & Fold"
                                className="w-full bg-black/20 border border-white/10 rounded-xl px-4 py-3 text-white placeholder:text-slate-600 focus:outline-none focus:border-blue-500 transition-colors"
                                required
                            />
                        </div>

                        {/* Category Select */}
                        <div className="space-y-2">
                            <label htmlFor="category" className="block text-xs font-bold text-slate-400 uppercase tracking-widest">
                                Category
                            </label>
                            <select
                                id="category"
                                value={category}
                                onChange={(e) => setCategory(e.target.value)}
                                className="w-full bg-black/20 border border-white/10 rounded-xl px-4 py-3 text-white focus:outline-none focus:border-blue-500 transition-colors appearance-none"
                            >
                                {categories.map(cat => (
                                    <option key={cat} value={cat} className="bg-slate-900">{cat}</option>
                                ))}
                            </select>
                        </div>

                        <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                            {/* Price Input */}
                            <div className="space-y-2">
                                <label htmlFor="price" className="block text-xs font-bold text-slate-400 uppercase tracking-widest">
                                    Price
                                </label>
                                <div className="relative">
                                    <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none text-slate-500">
                                        <DollarSign size={16} />
                                    </div>
                                    <input
                                        id="price"
                                        type="number"
                                        value={price}
                                        onChange={(e) => setPrice(e.target.value)}
                                        placeholder="2.50"
                                        className="w-full pl-10 bg-black/20 border border-white/10 rounded-xl px-4 py-3 text-white placeholder:text-slate-600 focus:outline-none focus:border-blue-500 transition-colors"
                                        required
                                    />
                                </div>
                            </div>

                            {/* Service Run Time */}
                            <div className="space-y-2">
                                <label htmlFor="serviceRunTime" className="block text-xs font-bold text-slate-400 uppercase tracking-widest">
                                    Service Run Time (Hours)
                                </label>
                                <div className="relative">
                                    <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none text-slate-500">
                                        <Clock size={16} />
                                    </div>
                                    <input
                                        id="serviceRunTime"
                                        type="number"
                                        value={serviceRunTime}
                                        onChange={(e) => setServiceRunTime(e.target.value)}
                                        placeholder="24"
                                        className="w-full pl-10 bg-black/20 border border-white/10 rounded-xl px-4 py-3 text-white placeholder:text-slate-600 focus:outline-none focus:border-blue-500 transition-colors"
                                    />
                                </div>
                            </div>

                            {/* Duration Fields */}
                            <div className="md:col-span-2 grid grid-cols-3 gap-4">
                                <div className="space-y-2">
                                    <label htmlFor="days" className="block text-xs font-bold text-slate-400 uppercase tracking-widest">
                                        Days
                                    </label>
                                    <input
                                        id="days"
                                        type="number"
                                        value={days}
                                        onChange={(e) => setDays(e.target.value)}
                                        placeholder="0"
                                        className="w-full bg-black/20 border border-white/10 rounded-xl px-4 py-3 text-white placeholder:text-slate-600 focus:outline-none focus:border-blue-500 transition-colors"
                                    />
                                </div>
                                <div className="space-y-2">
                                    <label htmlFor="months" className="block text-xs font-bold text-slate-400 uppercase tracking-widest">
                                        Months
                                    </label>
                                    <input
                                        id="months"
                                        type="number"
                                        value={months}
                                        onChange={(e) => setMonths(e.target.value)}
                                        placeholder="0"
                                        className="w-full bg-black/20 border border-white/10 rounded-xl px-4 py-3 text-white placeholder:text-slate-600 focus:outline-none focus:border-blue-500 transition-colors"
                                    />
                                </div>
                                <div className="space-y-2">
                                    <label htmlFor="years" className="block text-xs font-bold text-slate-400 uppercase tracking-widest">
                                        Years
                                    </label>
                                    <input
                                        id="years"
                                        type="number"
                                        value={years}
                                        onChange={(e) => setYears(e.target.value)}
                                        placeholder="0"
                                        className="w-full bg-black/20 border border-white/10 rounded-xl px-4 py-3 text-white placeholder:text-slate-600 focus:outline-none focus:border-blue-500 transition-colors"
                                    />
                                </div>
                            </div>
                        </div>

                        {/* Submit Button */}
                        <div className="pt-4">
                            <button
                                type="submit"
                                disabled={isLoading}
                                className={`w-full bg-blue-600 hover:bg-blue-700 text-white font-bold py-3 px-6 rounded-xl flex items-center justify-center gap-2 transition-all ${isLoading ? 'opacity-70 cursor-wait' : 'active:scale-95'}`}
                            >
                                {isLoading ? <Loader2 className="animate-spin" size={20} /> : <Save size={20} />}
                                <span>{isLoading ? 'Saving...' : 'Save Service'}</span>
                            </button>
                        </div>
                    </form>
                </motion.div>
            </div>
        </DashboardLayout>
    );
};

export default AddServicePage;
