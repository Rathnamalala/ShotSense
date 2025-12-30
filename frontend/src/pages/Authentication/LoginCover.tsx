import { Link, useNavigate } from 'react-router-dom';
import { useEffect, useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { useAuthStore } from '../../stores/auth';
import { LoginCredentials } from '../../types';
import IconMail from '../../components/Icon/IconMail';
import IconLockDots from '../../components/Icon/IconLockDots';
import IconEye from '../../components/Icon/IconEye';

// Login form validation schema
const loginSchema = z.object({
  email: z.string().email('Please enter a valid email address'),
  password: z.string().min(1, 'Password is required'),
});

const LoginCover = () => {
    const navigate = useNavigate();
    const { login, isLoading, isAuthenticated } = useAuthStore();
    const [showPassword, setShowPassword] = useState(false);

    const {
        register,
        handleSubmit,
        formState: { errors },
    } = useForm<LoginCredentials>({
        resolver: zodResolver(loginSchema),
    });

    useEffect(() => {
        if (isAuthenticated) {
            navigate('/app/dashboard');
        }
    }, [isAuthenticated, navigate]);

    const onSubmit = async (data: LoginCredentials) => {
        const success = await login(data);
        if (success) {
            navigate('/app/dashboard');
        }
    };

    return (
        <div className="min-h-screen">
            {/* Background */}
            <div className="absolute inset-0 bg-gradient-to-br from-cricket-primary via-cricket-pitch to-cricket-accent"></div>
            
            <div className="relative flex min-h-screen items-center justify-center px-6 py-10 sm:px-16">
                {/* Cricket background elements */}
                <div className="absolute inset-0 overflow-hidden">
                    <div className="absolute top-10 left-10 text-white/10 text-9xl">🏏</div>
                    <div className="absolute bottom-20 right-20 text-white/10 text-7xl">⚡</div>
                    <div className="absolute top-1/2 left-1/4 text-white/5 text-6xl">🎯</div>
                </div>

                <div className="relative flex w-full max-w-[1200px] overflow-hidden rounded-2xl bg-white/95 backdrop-blur-lg shadow-2xl">
                    {/* Left Side - Cricket themed */}
                    <div className="relative hidden w-1/2 bg-gradient-to-br from-cricket-primary to-cricket-pitch p-12 lg:flex lg:flex-col lg:justify-between">
                        <div>
                            <div className="mb-8">
                                <h2 className="text-3xl font-bold text-white">Cricket Analysis</h2>
                                <p className="text-cricket-primary-light">AI-Powered Batting Technique</p>
                            </div>
                            
                            <div className="space-y-6">
                                <h3 className="text-2xl font-bold text-white leading-tight">
                                    Master Your Cricket Technique with AI
                                </h3>
                                <p className="text-lg text-white/90 leading-relaxed">
                                    Upload your batting images and get instant, detailed analysis of your technique, 
                                    posture, and form from our advanced AI system.
                                </p>
                                
                                <div className="space-y-4">
                                    <div className="flex items-center text-white/90">
                                        <div className="text-2xl mr-3">📸</div>
                                        <span>Upload batting images instantly</span>
                                    </div>
                                    <div className="flex items-center text-white/90">
                                        <div className="text-2xl mr-3">🤖</div>
                                        <span>AI-powered pose analysis</span>
                                    </div>
                                    <div className="flex items-center text-white/90">
                                        <div className="text-2xl mr-3">📊</div>
                                        <span>Detailed technique scoring</span>
                                    </div>
                                    <div className="flex items-center text-white/90">
                                        <div className="text-2xl mr-3">🎯</div>
                                        <span>Personalized improvement tips</span>
                                    </div>
                                </div>
                            </div>
                        </div>
                        
                        <div className="text-center">
                            <div className="text-6xl mb-4">🏏</div>
                            <p className="text-white/80 italic">
                                "Perfect your technique, one frame at a time"
                            </p>
                        </div>
                    </div>

                    {/* Right Side - Login Form */}
                    <div className="flex w-full flex-col justify-center px-8 py-12 lg:w-1/2 lg:px-12">
                        <div className="mx-auto w-full max-w-md">
                            {/* Mobile logo */}
                            <div className="mb-8 text-center lg:hidden">
                                <h2 className="text-2xl font-bold text-cricket-primary">Cricket Analysis</h2>
                                <p className="text-gray-600">AI-Powered Batting Technique</p>
                            </div>

                            <div className="mb-8">
                                <h1 className="text-3xl font-bold text-gray-900 mb-2">Welcome Back</h1>
                                <p className="text-gray-600">Sign in to continue your cricket analysis journey</p>
                            </div>

                            <form className="space-y-6" onSubmit={handleSubmit(onSubmit)}>
                                <div>
                                    <label htmlFor="email" className="block text-sm font-medium text-gray-700 mb-2">
                                        Email Address
                                    </label>
                                    <div className="relative">
                                        <input
                                            {...register('email')}
                                            id="email"
                                            type="email"
                                            placeholder="Enter your email"
                                            className={`w-full pl-10 pr-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-cricket-primary focus:border-transparent transition-colors ${
                                                errors.email ? 'border-red-500' : ''
                                            }`}
                                        />
                                        <span className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400">
                                            <IconMail />
                                        </span>
                                    </div>
                                    {errors.email && (
                                        <p className="text-red-500 text-sm mt-1">{errors.email.message}</p>
                                    )}
                                </div>

                                <div>
                                    <label htmlFor="password" className="block text-sm font-medium text-gray-700 mb-2">
                                        Password
                                    </label>
                                    <div className="relative">
                                        <input
                                            {...register('password')}
                                            id="password"
                                            type={showPassword ? 'text' : 'password'}
                                            placeholder="Enter your password"
                                            className={`w-full pl-10 pr-12 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-cricket-primary focus:border-transparent transition-colors ${
                                                errors.password ? 'border-red-500' : ''
                                            }`}
                                        />
                                        <span className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400">
                                            <IconLockDots />
                                        </span>
                                        <button
                                            type="button"
                                            onClick={() => setShowPassword(!showPassword)}
                                            className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600"
                                        >
                                            <IconEye />
                                        </button>
                                    </div>
                                    {errors.password && (
                                        <p className="text-red-500 text-sm mt-1">{errors.password.message}</p>
                                    )}
                                </div>

                                <div className="flex items-center justify-between">
                                    <label className="flex items-center">
                                        <input type="checkbox" className="rounded border-gray-300 text-cricket-primary focus:ring-cricket-primary" />
                                        <span className="ml-2 text-sm text-gray-600">Remember me</span>
                                    </label>
                                    <Link 
                                        to="/auth/forgot-password" 
                                        className="text-sm text-cricket-primary hover:text-cricket-primary-dark font-medium"
                                    >
                                        Forgot password?
                                    </Link>
                                </div>

                                <button
                                    type="submit"
                                    disabled={isLoading}
                                    className="w-full bg-cricket-primary text-white py-3 px-4 rounded-lg font-medium hover:bg-cricket-primary-dark focus:ring-2 focus:ring-cricket-primary focus:ring-offset-2 disabled:opacity-50 disabled:cursor-not-allowed transition-colors"
                                >
                                    {isLoading ? 'Signing in...' : 'Sign In'}
                                </button>
                            </form>

                            <div className="mt-8 text-center">
                                <p className="text-gray-600">
                                    Don't have an account?{' '}
                                    <Link 
                                        to="/auth/register" 
                                        className="text-cricket-primary hover:text-cricket-primary-dark font-medium"
                                    >
                                        Create one now
                                    </Link>
                                </p>
                            </div>

                            <div className="mt-6 text-center">
                                <Link 
                                    to="/" 
                                    className="inline-flex items-center text-sm text-gray-500 hover:text-cricket-primary"
                                >
                                    ← Back to Home
                                </Link>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    );
};

export default LoginCover;