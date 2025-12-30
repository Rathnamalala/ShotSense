import { ReactNode } from 'react';
import { Toaster } from 'react-hot-toast';
import { useAppStore } from '../../stores/app';
import { useResponsive } from '../../hooks/useResponsive';
import MobileHeader from './MobileHeader';

interface AppLayoutProps {
  children: ReactNode;
  showMobileHeader?: boolean;
  className?: string;
}

const AppLayout = ({ children, showMobileHeader = true, className = '' }: AppLayoutProps) => {
  const { theme } = useAppStore();
  const { isMobile } = useResponsive();

  return (
    <div className={`min-h-screen bg-gray-50 ${className}`} data-theme={theme}>
      {/* Mobile Header */}
      {showMobileHeader && isMobile && <MobileHeader />}
      
      {/* Main Content */}
      <main className={`${showMobileHeader && isMobile ? 'pt-0' : ''}`}>
        {children}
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
              primary: '#16a34a',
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

      {/* Mobile-specific styles */}
      {isMobile && (
        <style jsx global>{`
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
        `}</style>
      )}
    </div>
  );
};

export default AppLayout;