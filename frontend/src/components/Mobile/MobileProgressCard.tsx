import { ProgressMetrics } from '../../types';

interface MobileProgressCardProps {
  data: any[]; // Progress data points
  isLoading?: boolean;
}

const MobileProgressCard = ({ data, isLoading = false }: MobileProgressCardProps) => {
  if (isLoading) {
    return (
      <div className="bg-white rounded-lg p-4 shadow-sm border border-gray-200">
        <div className="animate-pulse">
          <div className="h-4 bg-gray-200 rounded mb-3"></div>
          <div className="space-y-2">
            <div className="h-20 bg-gray-200 rounded"></div>
            <div className="flex space-x-2">
              <div className="flex-1 h-8 bg-gray-200 rounded"></div>
              <div className="flex-1 h-8 bg-gray-200 rounded"></div>
            </div>
          </div>
        </div>
      </div>
    );
  }

  if (data.length === 0) {
    return (
      <div className="bg-white rounded-lg p-4 shadow-sm border border-gray-200">
        <h3 className="font-semibold text-gray-900 mb-3">Progress Tracking</h3>
        <div className="text-center py-6">
          <div className="text-3xl mb-2">📊</div>
          <p className="text-sm text-gray-600">No progress data yet</p>
        </div>
      </div>
    );
  }

  const latest = data[data.length - 1];
  const previous = data.length > 1 ? data[data.length - 2] : null;
  const improvement = previous 
    ? latest.overallScore - previous.overallScore 
    : 0;

  return (
    <div className="bg-white rounded-lg p-4 shadow-sm border border-gray-200">
      {/* Header */}
      <div className="flex items-center justify-between mb-3">
        <h3 className="font-semibold text-gray-900">Progress</h3>
        <span className="text-xs text-gray-500">
          {data.length} session{data.length !== 1 ? 's' : ''}
        </span>
      </div>

      {/* Current Score */}
      <div className="text-center mb-4">
        <div className="text-3xl font-bold text-cricket-primary mb-1">
          {latest.overallScore}
        </div>
        <p className="text-sm text-gray-600">Current Score</p>
        {improvement !== 0 && (
          <div className={`text-xs font-medium mt-1 ${
            improvement > 0 ? 'text-green-600' : 'text-red-600'
          }`}>
            {improvement > 0 ? '+' : ''}{improvement.toFixed(1)} from last session
          </div>
        )}
      </div>

      {/* Mini Chart Visualization */}
      <div className="mb-4">
        <div className="flex items-end space-x-1 h-16">
          {data.slice(-8).map((point, index) => {
            const height = (point.overallScore / 100) * 100;
            return (
              <div
                key={index}
                className="flex-1 bg-cricket-primary/20 rounded-t relative"
                style={{ height: `${Math.max(height, 10)}%` }}
              >
                <div 
                  className="absolute bottom-0 left-0 right-0 bg-cricket-primary rounded-t transition-all duration-500"
                  style={{ height: `${Math.max(height, 2)}%` }}
                ></div>
              </div>
            );
          })}
        </div>
        <div className="flex justify-between text-xs text-gray-500 mt-1">
          <span>{data.length > 8 ? '...' : ''}</span>
          <span>Latest</span>
        </div>
      </div>

      {/* Key Metrics */}
      <div className="grid grid-cols-2 gap-2">
        <div className="text-center p-2 bg-gray-50 rounded">
          <div className="text-sm font-semibold text-green-600">
            {Math.max(...data.map(d => d.overallScore))}
          </div>
          <div className="text-xs text-gray-600">Best</div>
        </div>
        <div className="text-center p-2 bg-gray-50 rounded">
          <div className="text-sm font-semibold text-blue-600">
            {(data.reduce((sum, d) => sum + d.overallScore, 0) / data.length).toFixed(1)}
          </div>
          <div className="text-xs text-gray-600">Average</div>
        </div>
      </div>

      {/* Individual Metrics */}
      <div className="mt-3 pt-3 border-t border-gray-100">
        <div className="grid grid-cols-4 gap-1 text-xs">
          {['balance', 'timing', 'posture', 'footwork'].map((metric) => (
            <div key={metric} className="text-center">
              <div className="font-medium text-gray-900">
                {latest[metric] || 0}
              </div>
              <div className="text-gray-500 capitalize">
                {metric.slice(0, 3)}
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
};

export default MobileProgressCard;