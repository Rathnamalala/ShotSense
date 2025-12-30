import { ReactNode, useState } from 'react';
import { Toaster } from 'react-hot-toast';
import { useAuthStore } from '../../stores/auth';
import { useResponsive } from '../../hooks/useResponsive';
import CricketSidebar from '../Layouts/CricketSidebar';
import MobileHeader from './MobileHeader';

interface MainLayoutProps {
  children: ReactNode;
  className?: string;
}

const MainLayout = ({ children, className = '' }: MainLayoutProps) => {
  const [isSidebarOpen, setIsSidebarOpen] = useState(false);
  const { isAuthenticated } = useAuthStore();
  const { isMobile } = useResponsive();

  const toggleSidebar = () => setIsSidebarOpen(!isSidebarOpen);
  const closeSidebar = () => setIsSidebarOpen(false);

  // For non-authenticated pages, render without sidebar
  if (!isAuthenticated) {
    return (
      <div className={`min-h-screen bg-gray-50 ${className}`}>
        {children}
        <Toaster
          position={isMobile ? 'top-center' : 'top-right'}
          toastOptions={{
            duration: 4000,
            className: isMobile ? 'text-sm' : '',
            style: {
              background: '#363636',
              color: '#fff',
              maxWidth: isMobile ? '300px' : '500px',
            },
            success: {
              iconTheme: {
                primary: '#2d5a2d',
                secondary: '#fff',
              },
            },
            error: {
              iconTheme: {
                primary: '#dc2626',
                secondary: '#fff',
              },
            },
          }}
        />
      </div>
    );
  }

  return (
    <div className={`min-h-screen bg-gray-50 ${className}`}>
      {/* Sidebar */}
      <CricketSidebar 
        isSidebarOpen={isSidebarOpen} 
        onCloseSidebar={closeSidebar} 
      />

      {/* Mobile Header */}
      {isMobile && (
        <MobileHeader onToggleSidebar={toggleSidebar} />
      )}

      {/* Main Content */}
      <main className={`lg:ml-[280px] ${isMobile ? 'pt-16' : ''}`}>
        <div className="min-h-screen">
          {children}
        </div>
      </main>

      {/* Toast Notifications */}
      <Toaster
        position={isMobile ? 'top-center' : 'top-right'}
        toastOptions={{
          duration: 4000,
          className: isMobile ? 'text-sm' : '',
          style: {
            background: '#363636',
            color: '#fff',
            maxWidth: isMobile ? '300px' : '500px',
          },
          success: {
            iconTheme: {
              primary: '#2d5a2d',
              secondary: '#fff',
            },
          },
          error: {
            iconTheme: {
              primary: '#dc2626',
              secondary: '#fff',
            },
          },
        }}
      />

      {/* Mobile-specific styles - Applied via CSS classes instead */}
      {isMobile && (
        <style dangerouslySetInnerHTML={{
          __html: `
            /* Prevent zoom on input focus (iOS) */
            input, select, textarea {
              font-size: 16px !important;
            }
            
            /* Improve touch targets */
            button, a, [role="button"] {
              min-height: 44px;
            }
            
            /* Safe area support */
            body {
              padding-top: env(safe-area-inset-top);
              padding-bottom: env(safe-area-inset-bottom);
              padding-left: env(safe-area-inset-left);
              padding-right: env(safe-area-inset-right);
            }
          `
        }} />
      )}
    </div>
  );
};

export default MainLayout;