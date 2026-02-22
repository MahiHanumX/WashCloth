import React from 'react';
import { useNavigate } from 'react-router-dom';
import DashboardLayout from '../components/DashboardLayout';
import { motion } from 'framer-motion';
import { Shirt, Trash2, Edit3, MoreVertical } from 'lucide-react';

const categories = [
    { id: 1, name: 'Everyday Wear', icon: Shirt, count: 42, color: 'bg-blue-500' },
    { id: 2, name: 'Delicates', icon: Shirt, count: 12, color: 'bg-pink-500' },
    { id: 3, name: 'Outerwear', icon: Shirt, count: 8, color: 'bg-amber-500' },
    { id: 4, name: 'Household', icon: Shirt, count: 25, color: 'bg-emerald-500' },
];

const CategoriesPage: React.FC = () => {
    const navigate = useNavigate();
    return (
        <DashboardLayout
            title="Categories"
            actionLabel="Add Category"
            onAction={() => navigate('/categories/add')}
        >
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
                {categories.map((cat, index) => (
                    <motion.div
                        key={cat.id}
                        initial={{ opacity: 0, scale: 0.9 }}
                        animate={{ opacity: 1, scale: 1 }}
                        transition={{ delay: index * 0.1 }}
                        whileHover={{ y: -5 }}
                        className="glass rounded-[2rem] p-6 border border-white/5 relative group cursor-pointer"
                    >
                        <div className={`w-14 h-14 ${cat.color} rounded-2xl flex items-center justify-center shadow-lg mb-6 group-hover:rotate-12 transition-transform`}>
                            <cat.icon className="text-white w-7 h-7" />
                        </div>

                        <div className="absolute top-6 right-6 opacity-0 group-hover:opacity-100 transition-opacity">
                            <button className="p-2 text-slate-400 hover:text-white">
                                <MoreVertical size={20} />
                            </button>
                        </div>

                        <h3 className="text-xl font-bold text-white mb-2">{cat.name}</h3>
                        <p className="text-slate-500 font-medium">{cat.count} Active Services</p>

                        <div className="mt-8 pt-6 border-t border-white/5 flex justify-between items-center text-xs font-bold uppercase tracking-widest">
                            <span className="text-blue-400 hover:text-blue-300">View Details</span>
                            <div className="flex gap-2">
                                <button className="text-slate-500 hover:text-white p-1"><Edit3 size={16} /></button>
                                <button className="text-slate-500 hover:text-red-400 p-1"><Trash2 size={16} /></button>
                            </div>
                        </div>
                    </motion.div>
                ))}
            </div>
        </DashboardLayout>
    );
};

export default CategoriesPage;
