import React from 'react';
import DashboardLayout from '../components/DashboardLayout';
import { motion } from 'framer-motion';
import { DollarSign, ShoppingBag, Users, TrendingUp } from 'lucide-react';

const StatCard: React.FC<{ title: string; value: string; trend: string; icon: any; color: string }> = ({ title, value, trend, icon: Icon, color }) => (
    <motion.div
        whileHover={{ y: -5 }}
        className="glass p-6 rounded-[2rem] border border-white/5 relative overflow-hidden group"
    >
        <div className={`absolute top-0 right-0 p-4 opacity-10 group-hover:opacity-20 transition-opacity ${color}`}>
            <Icon size={100} />
        </div>
        <div className="relative z-10">
            <div className={`w-12 h-12 ${color} bg-opacity-20 rounded-2xl flex items-center justify-center mb-4 text-white`}>
                <Icon size={24} />
            </div>
            <h3 className="text-slate-400 text-sm font-bold uppercase tracking-wider mb-1">{title}</h3>
            <div className="text-3xl font-black text-white mb-2">{value}</div>
            <div className="flex items-center gap-2 text-emerald-400 text-xs font-bold bg-emerald-400/10 px-2 py-1 rounded-lg w-fit">
                <TrendingUp size={14} />
                <span>{trend}</span>
            </div>
        </div>
    </motion.div>
);

const DashboardPage: React.FC = () => {
    return (
        <DashboardLayout title="Dashboard">
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
                <StatCard
                    title="Total Revenue"
                    value="$12,450"
                    trend="+12.5% vs last month"
                    icon={DollarSign}
                    color="bg-blue-500"
                />
                <StatCard
                    title="Active Orders"
                    value="42"
                    trend="+5.2% vs last week"
                    icon={ShoppingBag}
                    color="bg-purple-500"
                />
                <StatCard
                    title="New Customers"
                    value="1,240"
                    trend="+8.1% vs last month"
                    icon={Users}
                    color="bg-pink-500"
                />
                <StatCard
                    title="Avg. Order Value"
                    value="$85.20"
                    trend="+2.4% vs last month"
                    icon={TrendingUp}
                    color="bg-orange-500"
                />
            </div>

            <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
                {/* Recent Activity / Chart Placeholder */}
                <div className="lg:col-span-2 glass rounded-[2rem] p-8 border border-white/5">
                    <h3 className="text-xl font-bold text-white mb-6">Revenue Analytics</h3>
                    <div className="h-64 flex items-end justify-between gap-2">
                        {[40, 70, 45, 90, 65, 85, 55, 75, 40, 60, 80, 50].map((h, i) => (
                            <motion.div
                                key={i}
                                initial={{ height: 0 }}
                                animate={{ height: `${h}%` }}
                                transition={{ delay: i * 0.05, duration: 0.5 }}
                                className="w-full bg-blue-500/20 hover:bg-blue-500 rounded-t-xl transition-colors relative group"
                            >
                                <div className="absolute -top-8 left-1/2 -translate-x-1/2 bg-slate-900 text-white text-xs px-2 py-1 rounded opacity-0 group-hover:opacity-100 transition-opacity">
                                    ${h * 100}
                                </div>
                            </motion.div>
                        ))}
                    </div>
                    <div className="flex justify-between text-xs text-slate-500 font-bold mt-4 uppercase tracking-widest">
                        <span>Jan</span>
                        <span>Feb</span>
                        <span>Mar</span>
                        <span>Apr</span>
                        <span>May</span>
                        <span>Jun</span>
                        <span>Jul</span>
                        <span>Aug</span>
                        <span>Sep</span>
                        <span>Oct</span>
                        <span>Nov</span>
                        <span>Dec</span>
                    </div>
                </div>

                {/* Recent Orders */}
                <div className="glass rounded-[2rem] p-8 border border-white/5">
                    <h3 className="text-xl font-bold text-white mb-6">Recent Orders</h3>
                    <div className="space-y-4">
                        {[1, 2, 3, 4, 5].map((_, i) => (
                            <div key={i} className="flex items-center gap-4 p-3 hover:bg-white/5 rounded-xl transition-colors cursor-pointer">
                                <div className="w-10 h-10 rounded-full bg-slate-800 flex items-center justify-center text-slate-400 font-bold text-xs">
                                    JD
                                </div>
                                <div className="flex-1 min-w-0">
                                    <p className="text-sm font-bold text-white truncate">John Doe</p>
                                    <p className="text-xs text-slate-500">2 items • $45.00</p>
                                </div>
                                <div className="text-xs font-bold text-emerald-400 bg-emerald-400/10 px-2 py-1 rounded-lg">
                                    Completed
                                </div>
                            </div>
                        ))}
                    </div>
                </div>
            </div>
        </DashboardLayout>
    );
};

export default DashboardPage;
