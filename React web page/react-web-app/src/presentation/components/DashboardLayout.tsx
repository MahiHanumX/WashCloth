import React from 'react';
import Sidebar from './Sidebar';
import { motion } from 'framer-motion';
import { Plus, Search, Filter } from 'lucide-react';

interface LayoutProps {
    children: React.ReactNode;
    title: string;
    actionLabel?: string;
    onAction?: () => void;
    showSearch?: boolean;
}

const DashboardLayout: React.FC<LayoutProps> = ({ children, title, actionLabel, onAction, showSearch = true }) => {
    const [isSidebarOpen, setIsSidebarOpen] = React.useState(true);

    return (
        <div className="flex bg-[#0b1120] min-h-screen relative">
            <Sidebar isOpen={isSidebarOpen} />
            <main className={`flex-1 p-10 overflow-auto transition-all duration-300 ${isSidebarOpen ? '' : 'ml-0'}`}>
                <div className="max-w-7xl mx-auto">
                    {/* Toggle Button */}
                    <button
                        onClick={() => setIsSidebarOpen(!isSidebarOpen)}
                        className="fixed top-6 left-6 z-50 p-2 bg-slate-800 text-white rounded-full shadow-lg hover:bg-slate-700 transition-colors border border-slate-700"
                    >
                        <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                            <circle cx="12" cy="12" r="1" />
                            <circle cx="12" cy="5" r="1" />
                            <circle cx="12" cy="19" r="1" />
                        </svg>
                    </button>

                    <header className="flex justify-between items-end mb-12 pl-8">
                        <div>
                            <motion.h1
                                initial={{ opacity: 0, x: -20 }}
                                animate={{ opacity: 1, x: 0 }}
                                className="text-4xl font-black text-white"
                            >
                                {title}
                            </motion.h1>
                            <p className="text-slate-500 mt-2 font-medium">Manage your laundry enterprise operations</p>
                        </div>

                        {actionLabel && (
                            <motion.button
                                whileHover={{ scale: 1.02 }}
                                whileTap={{ scale: 0.98 }}
                                onClick={onAction}
                                className="bg-blue-600 hover:bg-blue-500 text-white px-6 py-3 rounded-xl font-bold flex items-center gap-2 shadow-lg shadow-blue-500/20"
                            >
                                <Plus size={20} />
                                <span>{actionLabel}</span>
                            </motion.button>
                        )}
                    </header>

                    {showSearch && (
                        <div className="flex gap-4 mb-8">
                            <div className="flex-1 relative group">
                                <Search className="absolute left-4 top-1/2 -translate-y-1/2 text-slate-500 group-focus-within:text-blue-400 transition-colors" size={20} />
                                <input
                                    placeholder="Search resources..."
                                    className="w-full bg-slate-900/50 border border-slate-800 rounded-2xl py-4 pl-12 pr-4 text-white focus:border-blue-500/50 focus:ring-4 focus:ring-blue-500/10 transition-all"
                                />
                            </div>
                            <button className="bg-slate-900/50 border border-slate-800 p-4 rounded-2xl text-slate-400 hover:text-white hover:border-slate-700 transition-all">
                                <Filter size={20} />
                            </button>
                        </div>
                    )}

                    <motion.div
                        initial={{ opacity: 0, y: 20 }}
                        animate={{ opacity: 1, y: 0 }}
                        transition={{ delay: 0.2 }}
                    >
                        {children}
                    </motion.div>
                </div>
            </main>
        </div>
    );
};

export default DashboardLayout;
