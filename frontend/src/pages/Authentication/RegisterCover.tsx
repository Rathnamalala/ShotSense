import { Link, useNavigate } from 'react-router-dom';
import { useEffect, useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { useAuthStore } from '../../stores/auth';
import { RegisterData } from '../../types';
import IconMail from '../../components/Icon/IconMail';
import IconLockDots from '../../components/Icon/IconLockDots';
import IconUser from '../../components/Icon/IconUser';
import IconEye from '../../components/Icon/IconEye';

// Registration form validation schema
const registerSchema = z.object({
  firstName: z.string().min(2, 'First name must be at least 2 characters'),
  lastName: z.string().min(2, 'Last name must be at least 2 characters'),
  email: z.string().email('Please enter a valid email address'),
  password: z.string().min(8, 'Password must be at least 8 characters'),
  confirmPassword: z.string().min(1, 'Please confirm your password'),
  agreeToTerms: z.boolean().refine((val) => val === true, {
    message: 'You must agree to the terms and conditions',
  }),
}).refine((data) => data.password === data.confirmPassword, {
  message: "Passwords don't match",
  path: ["confirmPassword"],
});

type RegisterFormData = z.infer<typeof registerSchema>;

const RegisterCover = () => {
    const navigate = useNavigate();
    const { register: registerUser, isLoading, isAuthenticated } = useAuthStore();
    const [showPassword, setShowPassword] = useState(false);
    const [showConfirmPassword, setShowConfirmPassword] = useState(false);

    const {
        register,
        handleSubmit,
        formState: { errors },
    } = useForm<RegisterFormData>({
        resolver: zodResolver(registerSchema),
    });

    useEffect(() => {
        if (isAuthenticated) {
            navigate('/dashboard');
        }
    }, [isAuthenticated, navigate]);

    const onSubmit = async (data: RegisterFormData) => {
        const registerData: RegisterData = {
            firstName: data.firstName,
            lastName: data.lastName,
            email: data.email,
            password: data.password,
        };

        const success = await registerUser(registerData);
        if (success) {
            navigate('/auth/login');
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
                                    Join the Future of Cricket Training
                                </h3>
                                <p className="text-lg text-white/90 leading-relaxed">
                                    Create your account and start improving your batting technique with 
                                    cutting-edge AI analysis. Get personalized feedback and track your progress.
                                </p>
                                
                                <div className="space-y-4">
                                    <div className="flex items-center text-white/90">
                                        <div className="text-2xl mr-3">🎯</div>
                                        <span>Personalized technique analysis</span>
                                    </div>
                                    <div className="flex items-center text-white/90">
                                        <div className="text-2xl mr-3">📈</div>
                                        <span>Track your improvement over time</span>
                                    </div>
                                    <div className="flex items-center text-white/90">
                                        <div className="text-2xl mr-3">🤖</div>
                                        <span>AI-powered coaching insights</span>
                                    </div>
                                    <div className="flex items-center text-white/90">
                                        <div className="text-2xl mr-3">🏆</div>
                                        <span>Professional-grade analysis</span>
                                    </div>
                                </div>
                            </div>
                        </div>
                        
                        <div className="text-center">
                            <div className="text-6xl mb-4">🏏</div>
                            <p className="text-white/80 italic">
                                "Every champion was once a beginner"
                            </p>
                        </div>
                    </div>

                    {/* Right Side - Registration Form */}
                    <div className="flex w-full flex-col justify-center px-8 py-12 lg:w-1/2 lg:px-12">
                        <div className="mx-auto w-full max-w-md">
                            {/* Mobile logo */}
                            <div className="mb-8 text-center lg:hidden">
                                <h2 className="text-2xl font-bold text-cricket-primary">Cricket Analysis</h2>
                                <p className="text-gray-600">AI-Powered Batting Technique</p>
                            </div>

                            <div className="mb-8">
                                <h1 className="text-3xl font-bold text-gray-900 mb-2">Create Account</h1>
                                <p className="text-gray-600">Start your cricket analysis journey today</p>
                            </div>

                            <form className="space-y-6" onSubmit={handleSubmit(onSubmit)}>
                                <div className="grid grid-cols-2 gap-4">
                                    <div>
                                        <label htmlFor="firstName" className="block text-sm font-medium text-gray-700 mb-2">
                                            First Name
                                        </label>
                                        <div className="relative">
                                            <input
                                                {...register('firstName')}
                                                id="firstName"
                                                type="text"
                                                placeholder="John"
                                                className={`w-full pl-10 pr-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-cricket-primary focus:border-transparent transition-colors ${
                                                    errors.firstName ? 'border-red-500' : ''
                                                }`}
                                            />
                                            <span className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400">
                                                <IconUser />
                                            </span>
                                        </div>
                                        {errors.firstName && (
                                            <p className="text-red-500 text-sm mt-1">{errors.firstName.message}</p>
                                        )}
                                    </div>

                                    <div>
                                        <label htmlFor="lastName" className="block text-sm font-medium text-gray-700 mb-2">
                                            Last Name
                                        </label>
                                        <div className="relative">
                                            <input
                                                {...register('lastName')}
                                                id="lastName"
                                                type="text"
                                                placeholder="Doe"
                                                className={`w-full pl-10 pr-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-cricket-primary focus:border-transparent transition-colors ${
                                                    errors.lastName ? 'border-red-500' : ''
                                                }`}
                                            />
                                            <span className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400">
                                                <IconUser />
                                            </span>
                                        </div>
                                        {errors.lastName && (
                                            <p className="text-red-500 text-sm mt-1">{errors.lastName.message}</p>
                                        )}
                                    </div>
                                </div>

                                <div>
                                    <label htmlFor="email" className="block text-sm font-medium text-gray-700 mb-2">
                                        Email Address
                                    </label>
                                    <div className="relative">
                                        <input
                                            {...register('email')}
                                            id="email"
                                            type="email"
                                            placeholder="john.doe@example.com"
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
                                            placeholder="Create a strong password"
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

                                <div>
                                    <label htmlFor="confirmPassword" className="block text-sm font-medium text-gray-700 mb-2">
                                        Confirm Password
                                    </label>
                                    <div className="relative">
                                        <input
                                            {...register('confirmPassword')}
                                            id="confirmPassword"
                                            type={showConfirmPassword ? 'text' : 'password'}
                                            placeholder="Confirm your password"
                                            className={`w-full pl-10 pr-12 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-cricket-primary focus:border-transparent transition-colors ${
                                                errors.confirmPassword ? 'border-red-500' : ''
                                            }`}
                                        />
                                        <span className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400">
                                            <IconLockDots />
                                        </span>
                                        <button
                                            type="button"
                                            onClick={() => setShowConfirmPassword(!showConfirmPassword)}
                                            className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600"
                                        >
                                            <IconEye />
                                        </button>
                                    </div>
                                    {errors.confirmPassword && (
                                        <p className="text-red-500 text-sm mt-1">{errors.confirmPassword.message}</p>
                                    )}
                                </div>

                                <div className="flex items-start">
                                    <div className="flex items-center h-5">
                                        <input
                                            {...register('agreeToTerms')}
                                            id="agreeToTerms"
                                            type="checkbox"
                                            className="rounded border-gray-300 text-cricket-primary focus:ring-cricket-primary"
                                        />
                                    </div>
                                    <div className="ml-3 text-sm">
                                        <label htmlFor="agreeToTerms" className="text-gray-600">
                                            I agree to the{' '}
                                            <Link to="/terms" className="text-cricket-primary hover:text-cricket-primary-dark font-medium">
                                                Terms of Service
                                            </Link>{' '}
                                            and{' '}
                                            <Link to="/privacy" className="text-cricket-primary hover:text-cricket-primary-dark font-medium">
                                                Privacy Policy
                                            </Link>
                                        </label>
                                    </div>
                                </div>
                                {errors.agreeToTerms && (
                                    <p className="text-red-500 text-sm mt-1">{errors.agreeToTerms.message}</p>
                                )}

                                <button
                                    type="submit"
                                    disabled={isLoading}
                                    className="w-full bg-cricket-primary text-white py-3 px-4 rounded-lg font-medium hover:bg-cricket-primary-dark focus:ring-2 focus:ring-cricket-primary focus:ring-offset-2 disabled:opacity-50 disabled:cursor-not-allowed transition-colors"
                                >
                                    {isLoading ? 'Creating Account...' : 'Create Account'}
                                </button>
                            </form>

                            <div className="mt-8 text-center">
                                <p className="text-gray-600">
                                    Already have an account?{' '}
                                    <Link 
                                        to="/auth/login" 
                                        className="text-cricket-primary hover:text-cricket-primary-dark font-medium"
                                    >
                                        Sign in here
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

export default RegisterCover;
