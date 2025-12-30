import { Link } from 'react-router-dom';

const Error = () => {
    return (
        <div className="min-h-screen bg-gray-50 flex items-center justify-center px-4">
            <div className="text-center">
                <div className="mb-8">
                    <div className="text-8xl mb-4">🏏</div>
                    <h1 className="text-6xl font-bold text-cricket-primary mb-4">404</h1>
                    <h2 className="text-2xl font-semibold text-gray-900 mb-4">Page Not Found</h2>
                    <p className="text-gray-600 mb-8 max-w-md mx-auto">
                        Oops! The page you're looking for seems to have been bowled out. 
                        Let's get you back to the cricket action.
                    </p>
                </div>
                
                <div className="space-y-4">
                    <Link 
                        to="/dashboard"
                        className="inline-flex items-center px-6 py-3 bg-cricket-primary text-white rounded-lg hover:bg-cricket-primary-dark transition-colors font-medium"
                    >
                        <span className="mr-2">🏏</span>
                        Back to Dashboard
                    </Link>
                    
                    <div>
                        <Link 
                            to="/analysis"
                            className="inline-flex items-center px-4 py-2 text-cricket-primary hover:text-cricket-primary-dark transition-colors font-medium"
                        >
                            <span className="mr-2">📸</span>
                            Start New Analysis
                        </Link>
                    </div>
                </div>
                
                <div className="mt-12 text-sm text-gray-500">
                    <p>Need help? Contact our support team</p>
                </div>
            </div>
        </div>
    );
};

export default Error;
