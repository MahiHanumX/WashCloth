import React from 'react';
import { NavLink } from 'react-router-dom';
import {
    LayoutDashboard,
    Layers,
    Settings,
    LogOut,
    Shirt,
    User as UserIcon,
    ShoppingBag
} from 'lucide-react';
import { useAuth } from '../context/AuthContext';


const SidebarItem: React.FC<{ to: string, icon: any, label: string }> = ({ to, icon: Icon, label }) => (
    <NavLink
        to={to}
        className={({ isActive }) => `
      flex items-center gap-4 px-4 py-3.5 rounded-2xl transition-all duration-300 group
      ${isActive
                ? 'bg-blue-600/10 text-blue-400 border border-blue-500/20'
                : 'text-slate-400 hover:text-white hover:bg-slate-800/50'
            }
    `}
    >
        <Icon size={20} className="transition-transform group-hover:scale-110" />
        <span className="font-semibold">{label}</span>
    </NavLink>
);

const Sidebar: React.FC<{ isOpen?: boolean }> = ({ isOpen = true }) => {
    const { user, logout } = useAuth();

    return (
        <aside className={`${isOpen ? 'translate-x-0 w-72' : '-translate-x-full w-0 opacity-0 overflow-hidden'} transition-all duration-300 h-screen flex flex-col bg-[#0f172a] border-r border-slate-800/50 sticky top-0 overflow-y-auto`}>
            <div className="p-8 pb-12">
                <div className="flex items-center gap-3">
                    <div className="w-10 h-10 bg-gradient-to-tr from-blue-500 to-indigo-600 rounded-xl flex items-center justify-center shadow-lg">
                        <Shirt className="text-white w-6 h-6" />
                    </div>
                    <span className="text-2xl font-black text-white tracking-tight">LuxeWash</span>
                </div>
            </div>

            <nav className="flex-1 px-4 space-y-2">
                <p className="px-4 text-[10px] font-bold text-slate-500 uppercase tracking-widest mb-4">Core</p>
                <SidebarItem to="/dashboard" icon={LayoutDashboard} label="Overview" />

                <p className="px-4 text-[10px] font-bold text-slate-500 uppercase tracking-widest mt-8 mb-4">Management</p>
                <SidebarItem to="/categories" icon={Layers} label="Categories" />
                <SidebarItem to="/services" icon={ShoppingBag} label="Services" />

                <p className="px-4 text-[10px] font-bold text-slate-500 uppercase tracking-widest mt-8 mb-4">System</p>
                <SidebarItem to="/profile" icon={UserIcon} label="Profile" />
                <SidebarItem to="/settings" icon={Settings} label="Settings" />
            </nav>

            <div className="p-4 mt-auto">
                <div className="glass p-4 rounded-2xl border border-white/5 mb-4">
                    <div className="flex items-center gap-3">
                        <div className="w-10 h-10 rounded-full bg-slate-800 border-2 border-blue-500/30 overflow-hidden">
                            <img src={user?.avatar || `https://ui-avatars.com/api/?name=${user?.name || 'User'}&background=random`} alt="Avatar" />
                        </div>
                        <div className="flex-1 min-w-0">
                            <p className="text-sm font-bold text-white truncate">{user?.name || 'Guest User'}</p>
                            <p className="text-[10px] font-medium text-slate-500 truncate uppercase tracking-wider">{user?.role || 'Visitor'}</p>
                        </div>
                    </div>
                </div>

                <button
                    onClick={logout}
                    className="w-full flex items-center gap-4 px-4 py-3.5 rounded-2xl text-red-400 hover:bg-red-500/10 transition-all font-semibold group"
                >
                    <LogOut size={20} className="group-hover:-translate-x-1 transition-transform" />
                    <span>Sign Out</span>
                </button>
            </div>
        </aside>
    );
};

export default Sidebar;
