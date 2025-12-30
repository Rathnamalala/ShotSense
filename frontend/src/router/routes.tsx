import { lazy } from 'react';

// Cricket Application Pages
const Dashboard = lazy(() => import('../pages/Dashboard/Dashboard'));
const UnifiedAnalysis = lazy(() => import('../pages/Analysis/UnifiedAnalysis'));
const DetailedAnalysis = lazy(() => import('../pages/Analysis/DetailedAnalysis'));

// Authentication Pages
const LoginCover = lazy(() => import('../pages/Authentication/LoginCover'));
const RegisterCover = lazy(() => import('../pages/Authentication/RegisterCover'));

// Utility Components
const Error = lazy(() => import('../components/Error'));

const routes = [
    // Main Application Routes
    {
        path: '/',
        element: <Dashboard />,
    },
    {
        path: '/app/dashboard',
        element: <Dashboard />,
    },
    {
        path: '/app/analysis',
        element: <UnifiedAnalysis />,
    },
    {
        path: '/app/analysis/:analysisId',
        element: <DetailedAnalysis />,
    },
    {
        path: '/app/history',
        element: <Dashboard />, // For now, redirect to dashboard
    },
    {
        path: '/app/progress',
        element: <Dashboard />, // For now, redirect to dashboard
    },
    {
        path: '/app/tips',
        element: <Dashboard />, // For now, redirect to dashboard
    },
    {
        path: '/app/profile',
        element: <Dashboard />, // For now, redirect to dashboard
    },
    {
        path: '/app/settings',
        element: <Dashboard />, // For now, redirect to dashboard
    },
    // Authentication Routes
    {
        path: '/auth/login',
        element: <LoginCover />,
        layout: 'blank',
    },
    {
        path: '/auth/register',
        element: <RegisterCover />,
        layout: 'blank',
    },
    
    // Legacy auth route redirects
    {
        path: '/auth/cover-login',
        element: <LoginCover />,
        layout: 'blank',
    },
    {
        path: '/auth/cover-register',
        element: <RegisterCover />,
        layout: 'blank',
    },
    
    // Error Pages
    {
        path: '/404',
        element: <Error />,
        layout: 'blank',
    },
    {
        path: '/error',
        element: <Error />,
        layout: 'blank',
    },
    
    // Catch-all route for 404 errors
    {
        path: '*',
        element: <Error />,
        layout: 'blank',
    },
];

export { routes };