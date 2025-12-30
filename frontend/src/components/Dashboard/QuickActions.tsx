import { Link } from 'react-router-dom';

interface QuickAction {
  title: string;
  description: string;
  icon: string;
  href: string;
  color: string;
  badge?: string;
}

const QuickActions = () => {
  const actions: QuickAction[] = [
    {
      title: 'New Analysis',
      description: 'Upload image for AI analysis',
      icon: '📸',
      href: '/app/analysis',
      color: 'bg-cricket-primary hover:bg-cricket-primary-dark',
    },
    {
      title: 'View History',
      description: 'Browse past analyses',
      icon: '📊',
      href: '/app/history',
      color: 'bg-blue-600 hover:bg-blue-700',
    },
    {
      title: 'Progress Report',
      description: 'Track your improvement',
      icon: '📈',
      href: '/app/progress',
      color: 'bg-green-600 hover:bg-green-700',
    },
    {
      title: 'Coaching Tips',
      description: 'Personalized recommendations',
      icon: '🎯',
      href: '/app/tips',
      color: 'bg-amber-600 hover:bg-amber-700',
      badge: 'New',
    },
  ];

  return (
    <div className="bg-white rounded-xl p-6 shadow-sm border border-gray-200">
      <h2 className="text-lg font-semibold text-gray-900 mb-4">Quick Actions</h2>
      
      <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
        {actions.map((action, index) => (
          <Link
            key={index}
            to={action.href}
            className="group relative block"
          >
            <div className="p-4 rounded-lg border border-gray-200 hover:border-gray-300 transition-all hover:shadow-md">
              <div className="flex items-start space-x-3">
                <div className="flex-shrink-0">
                  <span className="text-2xl">{action.icon}</span>
                </div>
                
                <div className="flex-1 min-w-0">
                  <div className="flex items-center justify-between">
                    <h3 className="text-sm font-medium text-gray-900 group-hover:text-cricket-primary transition-colors">
                      {action.title}
                    </h3>
                    {action.badge && (
                      <span className="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-cricket-primary/10 text-cricket-primary">
                        {action.badge}
                      </span>
                    )}
                  </div>
                  
                  <p className="text-xs text-gray-600 mt-1">
                    {action.description}
                  </p>
                </div>

                <div className="flex-shrink-0">
                  <svg 
                    className="w-4 h-4 text-gray-400 group-hover:text-cricket-primary transition-colors" 
                    fill="none" 
                    stroke="currentColor" 
                    viewBox="0 0 24 24"
                  >
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 5l7 7-7 7" />
                  </svg>
                </div>
              </div>
            </div>
          </Link>
        ))}
      </div>

      {/* Additional Features */}
      <div className="mt-6 p-4 bg-cricket-primary/5 rounded-lg border border-cricket-primary/20">
        <div className="flex items-center justify-between">
          <div>
            <h3 className="text-sm font-semibold text-cricket-primary">
              🚀 Pro Features Coming Soon
            </h3>
            <p className="text-xs text-gray-600 mt-1">
              Video analysis, comparison tools, and detailed pose visualization
            </p>
          </div>
          <button className="text-xs text-cricket-primary font-medium hover:text-cricket-primary-dark">
            Learn More
          </button>
        </div>
      </div>
    </div>
  );
};

export default QuickActions;