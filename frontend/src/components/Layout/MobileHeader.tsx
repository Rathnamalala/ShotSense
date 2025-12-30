import { Link, useNavigate } from 'react-router-dom';
import { useAuthStore } from '../../stores/auth';

interface MobileHeaderProps {
  onToggleSidebar?: () => void;
}

const MobileHeader = ({ onToggleSidebar }: MobileHeaderProps) => {
  const navigate = useNavigate();
  const { user } = useAuthStore();

  return (
    <div className="lg:hidden fixed top-0 left-0 right-0 z-30 bg-white border-b border-gray-200 px-4 py-3">
      <div className="flex items-center justify-between">
        {/* Logo */}
        <Link to="/dashboard" className="flex items-center">
          <span className="text-2xl mr-2">🏏</span>
          <span className="text-xl font-bold text-cricket-primary">Cricket AI</span>
        </Link>

        {/* Sidebar Toggle */}
        <div className="flex items-center space-x-2">
          {user && (
            <div className="flex items-center text-sm text-gray-600">
              <span className="hidden sm:block mr-2">Hi, {user.username}</span>
              <div className="w-8 h-8 bg-cricket-primary rounded-full flex items-center justify-center">
                <span className="text-white text-xs font-medium">
                  {user.username.charAt(0).toUpperCase()}
                </span>
              </div>
            </div>
          )}
          
          <button
            onClick={onToggleSidebar}
            className="p-2 rounded-lg text-gray-600 hover:text-cricket-primary hover:bg-gray-50 transition-colors"
          >
            <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M4 6h16M4 12h16M4 18h16" />
            </svg>
          </button>
        </div>
      </div>
    </div>
  );
};

export default MobileHeader;