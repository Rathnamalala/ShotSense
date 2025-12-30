import { useState, useEffect } from 'react';
import { NavLink, useLocation } from 'react-router-dom';
import { useAuthStore } from '../../stores/auth';
import { useImageAnalysisStore } from '../../stores/imageAnalysis';
import AnimateHeight from 'react-animate-height';
import { cn } from '../../utils';

interface SidebarProps {
  isSidebarOpen: boolean;
  onCloseSidebar: () => void;
}

const CricketSidebar = ({ isSidebarOpen, onCloseSidebar }: SidebarProps) => {
  const [currentMenu, setCurrentMenu] = useState<string>('');
  const location = useLocation();
  const { user, logout } = useAuthStore();
  const { recentAnalyses, stats, loadRecentAnalyses, loadStats } = useImageAnalysisStore();

  const toggleMenu = (value: string) => {
    setCurrentMenu((oldValue) => {
      return oldValue === value ? '' : value;
    });
  };

  useEffect(() => {
    if (window.innerWidth < 1024 && isSidebarOpen) {
      onCloseSidebar();
    }
  }, [location, isSidebarOpen, onCloseSidebar]);

  // Load sidebar data on mount
  useEffect(() => {
    if (user) {
      loadRecentAnalyses();
      loadStats();
    }
  }, [user, loadRecentAnalyses, loadStats]);

  const handleLogout = () => {
    logout();
    onCloseSidebar();
  };

  return (
    <>
      {/* Overlay for mobile */}
      {isSidebarOpen && (
        <div 
          className="fixed inset-0 bg-black/50 z-40 lg:hidden"
          onClick={onCloseSidebar}
        />
      )}
      
      <nav
        className={cn(
          "fixed top-0 left-0 h-full w-[280px] bg-white border-r border-gray-200 z-50 transform transition-transform duration-300 ease-in-out",
          "lg:translate-x-0",
          isSidebarOpen ? "translate-x-0" : "-translate-x-full"
        )}
      >
        <div className="flex flex-col h-full">
          {/* Header */}
          <div className="flex items-center justify-between p-6 border-b border-gray-200">
            <div className="flex items-center space-x-3">
              <div className="w-10 h-10 rounded-lg flex items-center justify-center">
                <img src="/cricketlogo.png" alt="Cricket Logo" className="w-10 h-10 object-contain" />
              </div>
              <div>
                <h1 className="font-bold text-gray-900">Shot Sense</h1>
                <p className="text-sm text-gray-500">Analysis Platform</p>
              </div>
            </div>
            <button
              onClick={onCloseSidebar}
              className="lg:hidden p-2 rounded-lg hover:bg-gray-100 transition-colors"
            >
              <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
              </svg>
            </button>
          </div>

          {/* Navigation */}
          <div className="flex-1 overflow-y-auto py-4">
            <nav className="space-y-1 px-4">
              {/* Main Navigation */}
              <div className="space-y-1">
                <NavLink
                  to="/app/dashboard"
                  className={({ isActive }) =>
                    cn(
                      "flex items-center px-3 py-2 rounded-lg text-sm font-medium transition-colors",
                      isActive
                        ? "bg-cricket-primary text-white"
                        : "text-gray-700 hover:bg-gray-100"
                    )
                  }
                  onClick={onCloseSidebar}
                >
                  <svg className="mr-3 h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M3 7v10a2 2 0 002 2h14a2 2 0 002-2V9a2 2 0 00-2-2H5a2 2 0 00-2-2z" />
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M8 5a2 2 0 012-2h4a2 2 0 012 2v14l-5-3-5 3V5z" />
                  </svg>
                  Dashboard
                </NavLink>
                

                <NavLink
                  to="/app/analysis"
                  className={({ isActive }) =>
                    cn(
                      "flex items-center px-3 py-2 rounded-lg text-sm font-medium transition-colors",
                      isActive
                        ? "bg-cricket-primary text-white"
                        : "text-gray-700 hover:bg-gray-100"
                    )
                  }
                  onClick={onCloseSidebar}
                >
                  <svg className="mr-3 h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                  </svg>
                  New Analysis
                </NavLink>
                <NavLink
                  to="/app/history"
                  className={({ isActive }) =>
                    cn(
                      "flex items-center px-3 py-2 rounded-lg text-sm font-medium transition-colors",
                      isActive
                        ? "bg-cricket-primary text-white"
                        : "text-gray-700 hover:bg-gray-100"
                    )
                  }
                  onClick={onCloseSidebar}
                >
                  <svg className="mr-3 h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
                  </svg>
                  Recent Analysis
                </NavLink>
                <NavLink
                  to="/app/progress"
                  className={({ isActive }) =>
                    cn(
                      "flex items-center px-3 py-2 rounded-lg text-sm font-medium transition-colors",
                      isActive
                        ? "bg-cricket-primary text-white"
                        : "text-gray-700 hover:bg-gray-100"
                    )
                  }
                  onClick={onCloseSidebar}
                >
                  <svg className="mr-3 h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M3 17a4 4 0 004 4h10a4 4 0 004-4V7a4 4 0 00-4-4H7a4 4 0 00-4 4v10z" />
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M8 11h4m0 0h4m-4 0v4" />
                  </svg>
                  Progress
                </NavLink>
                <NavLink
                  to="/app/technique-guide"
                  className={({ isActive }) =>
                    cn(
                      "flex items-center px-3 py-2 rounded-lg text-sm font-medium transition-colors",
                      isActive
                        ? "bg-cricket-primary text-white"
                        : "text-gray-700 hover:bg-gray-100"
                    )
                  }
                  onClick={onCloseSidebar}
                >
                  <svg className="mr-3 h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                  </svg>
                  Technique Guide
                </NavLink>
              </div>


              

              

              
            </nav>
          </div>

         

          {/* Move Profile, Settings, Help & Tips to just before Sign Out */}
          <div className="pt-6 border-t border-gray-200">
            <NavLink
              to="/app/profile"
              className={({ isActive }) =>
                cn(
                  "flex items-center px-3 py-2 rounded-lg text-sm font-medium transition-colors",
                  isActive
                    ? "bg-cricket-primary text-white"
                    : "text-gray-700 hover:bg-gray-100"
                )
              }
              onClick={onCloseSidebar}
            >
              <svg className="mr-3 h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z" />
              </svg>
              Profile
            </NavLink>

            <NavLink
              to="/app/settings"
              className={({ isActive }) =>
                cn(
                  "flex items-center px-3 py-2 rounded-lg text-sm font-medium transition-colors",
                  isActive
                    ? "bg-cricket-primary text-white"
                    : "text-gray-700 hover:bg-gray-100"
                )
              }
              onClick={onCloseSidebar}
            >
              <svg className="mr-3 h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M10.325 4.317c.426-1.756 2.924-1.756 3.35 0a1.724 1.724 0 002.573 1.066c1.543-.94 3.31.826 2.37 2.37a1.724 1.724 0 001.065 2.572c1.756.426 1.756 2.924 0 3.35a1.724 1.724 0 00-1.066 2.573c.94 1.543-.826 3.31-2.37 2.37a1.724 1.724 0 00-2.572 1.065c-.426 1.756-2.924 1.756-3.35 0a1.724 1.724 0 00-2.573-1.066c-1.543.94-3.31-.826-2.37-2.37a1.724 1.724 0 00-1.065-2.572c-1.756-.426-1.756-2.924 0-3.35a1.724 1.724 0 001.066-2.573c-.94-1.543.826-3.31 2.37-2.37.996.608 2.296.07 2.572-1.065z" />
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />
              </svg>
              Settings
            </NavLink>

            <NavLink
              to="/app/help"
              className={({ isActive }) =>
                cn(
                  "flex items-center px-3 py-2 rounded-lg text-sm font-medium transition-colors",
                  isActive
                    ? "bg-cricket-primary text-white"
                    : "text-gray-700 hover:bg-gray-100"
                )
              }
              onClick={onCloseSidebar}
            >
              <svg className="mr-3 h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M8.228 9c.549-1.165 2.03-2 3.772-2 2.21 0 4 1.343 4 3 0 1.4-1.278 2.575-3.006 2.907-.542.104-.994.54-.994 1.093m0 3h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
              </svg>
              Help & Tips
            </NavLink>
          </div>
           {/* Footer */}
          <div className="border-t border-gray-200 p-4">
            <button
              onClick={handleLogout}
              className="flex items-center w-full px-3 py-2 text-sm font-medium text-red-600 hover:bg-red-50 rounded-lg transition-colors"
            >
              <svg className="mr-3 h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1" />
              </svg>
              Sign Out
            </button>
          </div>
        </div>
      </nav>
    </>
  );
};

export default CricketSidebar;