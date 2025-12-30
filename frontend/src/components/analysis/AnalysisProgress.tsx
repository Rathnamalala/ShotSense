interface AnalysisProgressProps {
  progress: number;
  status: 'uploading' | 'analyzing' | 'completed' | 'error' | 'idle';
  message?: string;
}

const AnalysisProgress = ({ progress, status, message }: AnalysisProgressProps) => {
  const getStatusConfig = () => {
    switch (status) {
      case 'uploading':
        return {
          color: 'bg-blue-500',
          icon: '📤',
          title: 'Uploading Image',
          description: 'Securely uploading your batting image...',
        };
      case 'analyzing':
        return {
          color: 'bg-cricket-primary',
          icon: '🤖',
          title: 'Analyzing Technique',
          description: 'AI is analyzing your batting pose and technique...',
        };
      case 'completed':
        return {
          color: 'bg-green-500',
          icon: '✅',
          title: 'Analysis Complete',
          description: 'Your technique analysis is ready!',
        };
      case 'error':
        return {
          color: 'bg-red-500',
          icon: '❌',
          title: 'Analysis Failed',
          description: message || 'Something went wrong. Please try again.',
        };
      default:
        return {
          color: 'bg-gray-400',
          icon: '⏳',
          title: 'Ready',
          description: 'Upload an image to start analysis',
        };
    }
  };

  const config = getStatusConfig();

  return (
    <div className="bg-white rounded-xl p-8 border border-gray-200 shadow-sm">
      <div className="text-center space-y-6">
        {/* Status Icon */}
        <div className="mx-auto w-16 h-16 bg-gray-100 rounded-full flex items-center justify-center">
          <span className="text-2xl">{config.icon}</span>
        </div>

        {/* Status Text */}
        <div>
          <h3 className="text-xl font-semibold text-gray-900 mb-2">
            {config.title}
          </h3>
          <p className="text-gray-600">
            {config.description}
          </p>
        </div>

        {/* Progress Bar */}
        {(status === 'uploading' || status === 'analyzing') && (
          <div className="space-y-3">
            <div className="w-full bg-gray-200 rounded-full h-3">
              <div
                className={`h-3 rounded-full transition-all duration-300 ${config.color}`}
                style={{ width: `${Math.min(progress, 100)}%` }}
              />
            </div>
            <p className="text-sm text-gray-500">
              {Math.round(progress)}% complete
            </p>
          </div>
        )}

        {/* Analysis Steps (for analyzing status) */}
        {status === 'analyzing' && (
          <div className="mt-8 space-y-4">
            <h4 className="font-semibold text-gray-900 mb-4">Analysis Steps</h4>
            <div className="space-y-3">
              <div className={`flex items-center p-3 rounded-lg ${
                progress >= 30 ? 'bg-green-50 border border-green-200' : 'bg-gray-50 border border-gray-200'
              }`}>
                <span className={`mr-3 ${progress >= 30 ? 'text-green-500' : 'text-gray-400'}`}>
                  {progress >= 30 ? '✓' : '○'}
                </span>
                <span className={`text-sm ${progress >= 30 ? 'text-green-800' : 'text-gray-600'}`}>
                  Image preprocessing and pose detection
                </span>
              </div>
              
              <div className={`flex items-center p-3 rounded-lg ${
                progress >= 60 ? 'bg-green-50 border border-green-200' : 'bg-gray-50 border border-gray-200'
              }`}>
                <span className={`mr-3 ${progress >= 60 ? 'text-green-500' : 'text-gray-400'}`}>
                  {progress >= 60 ? '✓' : '○'}
                </span>
                <span className={`text-sm ${progress >= 60 ? 'text-green-800' : 'text-gray-600'}`}>
                  Technique scoring and shot classification
                </span>
              </div>
              
              <div className={`flex items-center p-3 rounded-lg ${
                progress >= 90 ? 'bg-green-50 border border-green-200' : 'bg-gray-50 border border-gray-200'
              }`}>
                <span className={`mr-3 ${progress >= 90 ? 'text-green-500' : 'text-gray-400'}`}>
                  {progress >= 90 ? '✓' : '○'}
                </span>
                <span className={`text-sm ${progress >= 90 ? 'text-green-800' : 'text-gray-600'}`}>
                  Generating personalized recommendations
                </span>
              </div>
            </div>
          </div>
        )}

        {/* Loading Animation */}
        {(status === 'uploading' || status === 'analyzing') && (
          <div className="flex justify-center">
            <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-cricket-primary"></div>
          </div>
        )}

        {/* Error Message */}
        {status === 'error' && message && (
          <div className="p-4 bg-red-50 border border-red-200 rounded-lg">
            <p className="text-sm text-red-800">{message}</p>
          </div>
        )}

        {/* Cricket Facts (for entertainment during analysis) */}
        {status === 'analyzing' && (
          <div className="mt-8 p-4 bg-cricket-primary/5 rounded-lg border border-cricket-primary/20">
            <h4 className="text-sm font-semibold text-cricket-primary mb-2">
              💡 Did you know?
            </h4>
            <p className="text-xs text-gray-600">
              The modern cricket bat evolved from early designs that were shaped like hockey sticks. 
              Today's blade design allows for the powerful shots we see in modern cricket!
            </p>
          </div>
        )}
      </div>
    </div>
  );
};

export default AnalysisProgress;