import React, { useState } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { Eye, EyeOff, Loader2, Sparkles, Mail, Lock } from 'lucide-react';
import { useAuth } from '../context/AuthContext';
import { useNavigate } from 'react-router-dom';
import heroImage from '../../assets/laundry-hero.png';

const LoginPage: React.FC = () => {
    const [email, setEmail] = useState('');
    const [password, setPassword] = useState('');
    const [showPassword, setShowPassword] = useState(false);
    const [error, setError] = useState('');
    const [isSubmitting, setIsSubmitting] = useState(false);
    const [rememberMe, setRememberMe] = useState(false);

    const { login, isAuthenticated, isLoading } = useAuth();
    const navigate = useNavigate();

    React.useEffect(() => {
        if (!isLoading && isAuthenticated) {
            console.log("User is authenticated, redirecting to dashboard...");
            navigate('/dashboard', { replace: true });
        }
    }, [isAuthenticated, isLoading, navigate]);

    if (isLoading) {
        return (
            <div className="min-h-screen bg-slate-50 flex items-center justify-center">
                <Loader2 className="w-8 h-8 text-blue-500 animate-spin" />
            </div>
        );
    }

    const handleSubmit = async (e: React.FormEvent) => {
        e.preventDefault();
        setError('');

        // Basic validation
        if (!email.match(/^[^\s@]+@[^\s@]+\.[^\s@]+$/)) {
            setError('Please enter a valid email address');
            return;
        }

        setIsSubmitting(true);

        try {
            await login(email, password);
            navigate('/dashboard');
        } catch (err: any) {
            setError(err.message || 'Invalid credentials');
        } finally {
            setIsSubmitting(false);
        }
    };

    return (
        <div className="h-screen w-full flex overflow-hidden bg-gradient-to-br from-slate-50 via-blue-50/30 to-purple-50/20">
            {/* Left Side: Hero Image & Text */}
            <div className="hidden lg:flex lg:w-1/2 relative overflow-hidden">
                {/* Hero Image */}
                <div className="absolute inset-0">
                    <img
                        src={heroImage}
                        alt="Clean folded laundry"
                        className="w-full h-full object-cover"
                    />
                    <div className="absolute inset-0 bg-gradient-to-br from-blue-900/40 via-purple-900/30 to-black/50" />
                </div>

                {/* Animated floating elements */}
                <div className="absolute inset-0 overflow-hidden">
                    <motion.div
                        animate={{
                            y: [0, -20, 0],
                            opacity: [0.3, 0.6, 0.3]
                        }}
                        transition={{
                            duration: 4,
                            repeat: Infinity,
                            ease: "easeInOut"
                        }}
                        className="absolute top-20 right-20 w-32 h-32 bg-blue-400/20 rounded-full blur-3xl"
                    />
                    <motion.div
                        animate={{
                            y: [0, 30, 0],
                            opacity: [0.2, 0.5, 0.2]
                        }}
                        transition={{
                            duration: 5,
                            repeat: Infinity,
                            ease: "easeInOut",
                            delay: 1
                        }}
                        className="absolute bottom-40 left-20 w-40 h-40 bg-purple-400/20 rounded-full blur-3xl"
                    />
                </div>

                {/* Content */}
                <div className="absolute bottom-12 left-12 right-12 z-10">
                    <motion.div
                        initial={{ opacity: 0, y: 30 }}
                        animate={{ opacity: 1, y: 0 }}
                        transition={{ duration: 0.8 }}
                        className="space-y-4"
                    >
                        <div className="inline-flex items-center gap-2 px-3 py-1.5 bg-white/10 backdrop-blur-md rounded-full border border-white/20">
                            <Sparkles className="w-3.5 h-3.5 text-yellow-300" />
                            <span className="text-xs font-medium text-white">Premium Laundry Service</span>
                        </div>

                        <h2 className="text-4xl lg:text-5xl font-bold text-white leading-tight">
                            Clean Clothes,<br />
                            <span className="bg-gradient-to-r from-blue-300 via-purple-300 to-pink-300 bg-clip-text text-transparent">
                                Clear Mind.
                            </span>
                        </h2>

                        <p className="text-lg text-white/90 font-normal max-w-md leading-relaxed">
                            Experience the premium laundry service that treats your garments with the care they deserve.
                        </p>

                        {/* Stats */}
                        <div className="flex gap-6 mt-6">
                            <div className="space-y-0.5">
                                <div className="text-2xl font-bold text-white">10K+</div>
                                <div className="text-xs text-white/70">Happy Customers</div>
                            </div>
                            <div className="space-y-0.5">
                                <div className="text-2xl font-bold text-white">4.9★</div>
                                <div className="text-xs text-white/70">Average Rating</div>
                            </div>
                            <div className="space-y-0.5">
                                <div className="text-2xl font-bold text-white">24/7</div>
                                <div className="text-xs text-white/70">Support Available</div>
                            </div>
                        </div>
                    </motion.div>
                </div>
            </div>

            {/* Right Side: Login Form */}
            <div className="flex-1 flex items-center justify-center px-6 md:px-12 lg:px-16 relative">
                <motion.div
                    initial={{ opacity: 0, y: 20 }}
                    animate={{ opacity: 1, y: 0 }}
                    transition={{ duration: 0.6 }}
                    className="w-full max-w-sm"
                >
                    {/* Header */}
                    <div className="text-center mb-6">
                        <motion.div
                            initial={{ scale: 0.9, opacity: 0 }}
                            animate={{ scale: 1, opacity: 1 }}
                            transition={{ duration: 0.5 }}
                            className="inline-flex items-center justify-center w-12 h-12 mb-4 bg-gradient-to-br from-blue-500 to-purple-600 rounded-xl shadow-lg shadow-blue-500/30"
                        >
                            <Sparkles className="text-white w-6 h-6" />
                        </motion.div>

                        <h1 className="text-3xl font-bold text-slate-900 mb-1">Welcome Back!</h1>
                        <p className="text-slate-500 text-xs">
                            Sign in to access your account
                        </p>
                    </div>

                    {/* Login Form */}
                    <form onSubmit={handleSubmit} className="space-y-4">
                        {/* Email Field */}
                        <div className="space-y-1.5">
                            <label htmlFor="email" className="block text-xs font-semibold text-slate-700">
                                Email Address
                            </label>
                            <div className="relative group">
                                <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                                    <Mail className="h-4 w-4 text-slate-400 group-focus-within:text-blue-500 transition-colors" />
                                </div>
                                <input
                                    id="email"
                                    type="email"
                                    value={email}
                                    onChange={(e) => setEmail(e.target.value)}
                                    className="w-full pl-10 pr-4 py-2.5 bg-white border-2 border-slate-200 rounded-lg text-sm text-slate-900 placeholder:text-slate-400 focus:border-blue-500 focus:ring-4 focus:ring-blue-500/10 transition-all outline-none"
                                    placeholder="name@company.com"
                                    required
                                />
                            </div>
                        </div>

                        {/* Password Field */}
                        <div className="space-y-1.5">
                            <label htmlFor="password" className="block text-xs font-semibold text-slate-700">
                                Password
                            </label>
                            <div className="relative group">
                                <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                                    <Lock className="h-4 w-4 text-slate-400 group-focus-within:text-blue-500 transition-colors" />
                                </div>
                                <input
                                    id="password"
                                    type={showPassword ? 'text' : 'password'}
                                    value={password}
                                    onChange={(e) => setPassword(e.target.value)}
                                    className="w-full pl-10 pr-10 py-2.5 bg-white border-2 border-slate-200 rounded-lg text-sm text-slate-900 placeholder:text-slate-400 focus:border-blue-500 focus:ring-4 focus:ring-blue-500/10 transition-all outline-none"
                                    placeholder="••••••••"
                                    required
                                />
                                <button
                                    type="button"
                                    onClick={() => setShowPassword(!showPassword)}
                                    className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600 transition-colors"
                                    aria-label={showPassword ? 'Hide password' : 'Show password'}
                                >
                                    {showPassword ? <EyeOff size={16} /> : <Eye size={16} />}
                                </button>
                            </div>
                        </div>

                        {/* Remember me & Forgot Password */}
                        <div className="flex items-center justify-between pt-1">
                            <label className="flex items-center gap-2 cursor-pointer group">
                                <input
                                    type="checkbox"
                                    checked={rememberMe}
                                    onChange={(e) => setRememberMe(e.target.checked)}
                                    className="w-3.5 h-3.5 rounded border-slate-300 text-blue-600 focus:ring-2 focus:ring-blue-500/20 cursor-pointer"
                                />
                                <span className="text-xs text-slate-600 group-hover:text-slate-900 transition-colors">
                                    Remember me
                                </span>
                            </label>
                            <button
                                type="button"
                                className="text-xs font-semibold text-blue-600 hover:text-blue-700 hover:underline transition-all"
                            >
                                Forgot Password?
                            </button>
                        </div>

                        {/* Error Message */}
                        <AnimatePresence mode="wait">
                            {error && (
                                <motion.div
                                    initial={{ opacity: 0, height: 0, marginTop: 0 }}
                                    animate={{ opacity: 1, height: 'auto', marginTop: 8 }}
                                    exit={{ opacity: 0, height: 0, marginTop: 0 }}
                                    className="bg-red-50 text-red-600 text-xs py-2 px-3 rounded-lg border border-red-100 flex items-center gap-2"
                                >
                                    <span className="text-red-500">⚠</span>
                                    <span>{error}</span>
                                </motion.div>
                            )}
                        </AnimatePresence>

                        {/* Sign In Button */}
                        <motion.button
                            type="submit"
                            disabled={isSubmitting}
                            whileHover={{ scale: isSubmitting ? 1 : 1.01 }}
                            whileTap={{ scale: isSubmitting ? 1 : 0.99 }}
                            className="w-full bg-gradient-to-r from-blue-600 to-purple-600 hover:from-blue-700 hover:to-purple-700 text-white text-sm font-semibold py-3 rounded-lg transition-all disabled:opacity-50 disabled:cursor-not-allowed flex items-center justify-center gap-2 shadow-lg shadow-blue-500/30 mt-4"
                        >
                            {isSubmitting ? (
                                <>
                                    <Loader2 className="animate-spin w-4 h-4" />
                                    <span>Signing in...</span>
                                </>
                            ) : (
                                <span>Sign In</span>
                            )}
                        </motion.button>
                    </form>

                    {/* Divider */}
                    <div className="relative my-6">
                        <div className="absolute inset-0 flex items-center">
                            <div className="w-full border-t border-slate-200"></div>
                        </div>
                        <div className="relative flex justify-center">
                            <span className="bg-gradient-to-br from-slate-50 via-blue-50/30 to-purple-50/20 px-3 text-xs text-slate-500">
                                Or continue with
                            </span>
                        </div>
                    </div>

                    {/* Social Login Buttons */}
                    <div className="grid grid-cols-2 gap-3">
                        <motion.button
                            whileHover={{ scale: 1.02 }}
                            whileTap={{ scale: 0.98 }}
                            className="flex items-center justify-center gap-2 px-3 py-2.5 border-2 border-slate-200 rounded-lg hover:bg-slate-50 hover:border-slate-300 transition-all group"
                        >
                            <img src="https://www.google.com/favicon.ico" className="w-4 h-4" alt="Google" />
                            <span className="text-xs font-medium text-slate-700 group-hover:text-slate-900">Google</span>
                        </motion.button>
                        <motion.button
                            whileHover={{ scale: 1.02 }}
                            whileTap={{ scale: 0.98 }}
                            className="flex items-center justify-center gap-2 px-3 py-2.5 border-2 border-slate-200 rounded-lg hover:bg-slate-50 hover:border-slate-300 transition-all group"
                        >
                            <span className="text-lg">🍎</span>
                            <span className="text-xs font-medium text-slate-700 group-hover:text-slate-900">Apple</span>
                        </motion.button>
                    </div>

                    {/* Sign Up Link */}
                    <div className="mt-6 text-center">
                        <p className="text-xs text-slate-600">
                            Don't have an account?{' '}
                            <button className="font-semibold text-blue-600 hover:text-blue-700 hover:underline transition-all">
                                Create an account
                            </button>
                        </p>
                    </div>

                    {/* Footer Links */}
                    <div className="mt-8 pt-4 border-t border-slate-200">
                        <div className="flex items-center justify-center gap-4 text-[10px] text-slate-400">
                            <button className="hover:text-slate-600 transition-colors">Help Center</button>
                            <span>•</span>
                            <button className="hover:text-slate-600 transition-colors">Privacy</button>
                            <span>•</span>
                            <button className="hover:text-slate-600 transition-colors">Terms</button>
                        </div>
                    </div>
                </motion.div>
            </div>
        </div>
    );
};

export default LoginPage;
