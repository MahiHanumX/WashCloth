import React from 'react';
import { useNavigate } from 'react-router-dom';
import DashboardLayout from '../components/DashboardLayout';
import { motion } from 'framer-motion';
import { DollarSign, Clock, CheckCircle2 } from 'lucide-react';

const services = [
    { id: 1, name: 'Wash & Fold', category: 'Everyday Wear', price: '$2.50/lb', duration: '24h', status: 'Active' },
    { id: 2, name: 'Dry Cleaning', category: 'Outerwear', price: '$15.00/item', duration: '48h', status: 'Active' },
    { id: 3, name: 'Silk Treatment', category: 'Delicates', price: '$25.00/item', duration: '72h', status: 'Active' },
    { id: 4, name: 'Wedding Gown', category: 'Delicates', price: '$150.00', duration: '1 week', status: 'Disabled' },
];

const ServicesPage: React.FC = () => {
    const navigate = useNavigate();
    return (
        <DashboardLayout
            title="Laundry Services"
            actionLabel="Create Service"
            onAction={() => navigate('/services/add')}
        >
            <div className="glass rounded-[2rem] border border-white/5 overflow-hidden">
                <table className="w-full text-left border-collapse">
                    <thead>
                        <tr className="bg-white/5">
                            <th className="p-6 text-xs font-bold text-slate-400 uppercase tracking-widest">Service Name</th>
                            <th className="p-6 text-xs font-bold text-slate-400 uppercase tracking-widest">Category</th>
                            <th className="p-6 text-xs font-bold text-slate-400 uppercase tracking-widest">Pricing</th>
                            <th className="p-6 text-xs font-bold text-slate-400 uppercase tracking-widest">TAT</th>
                            <th className="p-6 text-xs font-bold text-slate-400 uppercase tracking-widest">Status</th>
                            <th className="p-6"></th>
                        </tr>
                    </thead>
                    <tbody className="divide-y divide-white/5">
                        {services.map((service, index) => (
                            <motion.tr
                                key={service.id}
                                initial={{ opacity: 0, x: -10 }}
                                animate={{ opacity: 1, x: 0 }}
                                transition={{ delay: index * 0.05 }}
                                className="hover:bg-white/5 transition-colors group"
                            >
                                <td className="p-6">
                                    <div className="flex items-center gap-3">
                                        <div className="w-10 h-10 bg-blue-500/10 rounded-lg flex items-center justify-center text-blue-400">
                                            <CheckCircle2 size={18} />
                                        </div>
                                        <span className="font-bold text-white">{service.name}</span>
                                    </div>
                                </td>
                                <td className="p-6 text-slate-400 font-medium">{service.category}</td>
                                <td className="p-6">
                                    <div className="flex items-center gap-1 text-emerald-400 font-bold">
                                        <DollarSign size={14} />
                                        <span>{service.price}</span>
                                    </div>
                                </td>
                                <td className="p-6">
                                    <div className="flex items-center gap-2 text-slate-400">
                                        <Clock size={14} />
                                        <span>{service.duration}</span>
                                    </div>
                                </td>
                                <td className="p-6">
                                    <span className={`px-3 py-1 rounded-full text-[10px] font-black uppercase tracking-tighter ${service.status === 'Active' ? 'bg-emerald-500/10 text-emerald-500' : 'bg-red-500/10 text-red-500'
                                        }`}>
                                        {service.status}
                                    </span>
                                </td>
                                <td className="p-6 text-right">
                                    <button className="text-slate-500 hover:text-white font-bold text-sm">Edit</button>
                                </td>
                            </motion.tr>
                        ))}
                    </tbody>
                </table>
            </div>
        </DashboardLayout>
    );
};

export default ServicesPage;
