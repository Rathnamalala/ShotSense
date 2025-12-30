import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom';
import { Suspense, useEffect } from 'react';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { useAuthStore } from './stores/auth';
import MainLayout from './components/Layout/MainLayout';

// Lazy load pages
import Home from './pages/Home/Home';
import Dashboard from './pages/Dashboard/Dashboard';
import UnifiedAnalysis from './pages/Analysis/UnifiedAnalysis';
import DetailedAnalysis from './pages/Analysis/DetailedAnalysis';
import AnalysisHistory from './pages/History/AnalysisHistory';
import ProgressAnalysis from './pages/Progress/ProgressAnalysis';
import TechniqueGuide from './pages/TechniqueGuide/TechniqueGuide';
import LoginCover from './pages/Authentication/LoginCover';
import RegisterCover from './pages/Authentication/RegisterCover';
import Error from './components/Error';
import Profile from './pages/Profile';
import Settings from './pages/Settings';
import HelpAndTips from './pages/HelpAndTips';

// Create a client
const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      retry: 1,
      refetchOnWindowFocus: false,
    },
  },
});

// Loading component
const LoadingSpinner = () => (
  <div className="min-h-screen flex items-center justify-center bg-gray-50">
    <div className="flex flex-col items-center">
      <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-cricket-primary"></div>
      <p className="mt-4 text-gray-600">Loading...</p>
    </div>
  </div>
);

// Protected Route component
const ProtectedRoute = ({ children }: { children: React.ReactNode }) => {
  const { isAuthenticated } = useAuthStore();
  
  if (!isAuthenticated) {
    return <Navigate to="/login" replace />;
  }
  
  return <>{children}</>;
};

// Public Route component for home page (no redirect)
const PublicHomeRoute = ({ children }: { children: React.ReactNode }) => {
  return <>{children}</>;
};

// Public Route component (redirect if authenticated)
const PublicRoute = ({ children }: { children: React.ReactNode }) => {
  const { isAuthenticated } = useAuthStore();
  
  if (isAuthenticated) {
    return <Navigate to="/app/dashboard" replace />;
  }
  
  return <>{children}</>;
};

// Auth initialization component
const AuthInitializer = ({ children }: { children: React.ReactNode }) => {
  const { checkAuth, isLoading } = useAuthStore();
  
  useEffect(() => {
    // Check authentication status on app startup
    checkAuth();
  }, [checkAuth]);
  
  if (isLoading) {
    return <LoadingSpinner />;
  }
  
  return <>{children}</>;
};

function App() {
    return (
        <QueryClientProvider client={queryClient}>
          <Router>
            <div className="min-h-screen bg-gray-50">
              <AuthInitializer>
                <Suspense fallback={<LoadingSpinner />}>
                <Routes>
                  {/* Home Page - Public */}
                  <Route 
                    path="/" 
                    element={
                      <PublicHomeRoute>
                        <Home />
                      </PublicHomeRoute>
                    } 
                  />
                  
                  {/* Authentication Routes - Redirect if authenticated */}
                  <Route 
                    path="/login" 
                    element={
                      <PublicRoute>
                        <LoginCover />
                      </PublicRoute>
                    } 
                  />
                  <Route 
                    path="/auth/login" 
                    element={
                      <PublicRoute>
                        <LoginCover />
                      </PublicRoute>
                    } 
                  />
                  <Route 
                    path="/auth/register" 
                    element={
                      <PublicRoute>
                        <RegisterCover />
                      </PublicRoute>
                    } 
                  />
                  
                  {/* Protected Routes with Layout */}
                  <Route 
                    path="/app/*" 
                    element={
                      <ProtectedRoute>
                        <MainLayout>
                          <Routes>
                            <Route path="/" element={<Navigate to="/app/dashboard" replace />} />
                            <Route path="/dashboard" element={<Dashboard />} />
                            <Route path="/analysis" element={<UnifiedAnalysis />} />
                            <Route path="/analysis/:analysisId" element={<DetailedAnalysis />} />
                            
                            {/* History Route */}
                            <Route path="/history" element={<AnalysisHistory />} />
                            <Route path="/progress" element={<ProgressAnalysis />} />
                            <Route path="/technique-guide" element={<TechniqueGuide />} />
                            <Route path="/profile" element={<Profile />} />
                            <Route path="/settings" element={<Settings />} />
                            <Route path="/help" element={<HelpAndTips />} />
                            
                            {/* 404 Error Page */}
                            <Route path="*" element={<Error />} />
                          </Routes>
                        </MainLayout>
                      </ProtectedRoute>
                    } 
                  />
                </Routes>
                </Suspense>
              </AuthInitializer>
            </div>
          </Router>
        </QueryClientProvider>
    );
}

export default App;
