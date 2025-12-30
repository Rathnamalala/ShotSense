import { useState, useMemo, useEffect } from 'react';
import { LineChart, Line, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, Legend } from 'recharts';

interface ShotProgressData {
  date: string;
  'Pull Shot': number;
  'Drive': number;
  'Leg Glance': number;
  'Sweep Shot': number;
  [key: string]: any;
}

interface ProgressChartProps {
  analyses: any[];
  isLoading?: boolean;
}

type TimeRange = 'daily' | 'weekly' | 'monthly';

const ProgressChart = ({ analyses, isLoading = false }: ProgressChartProps) => {
  const [timeRange, setTimeRange] = useState<TimeRange>('daily');
  
  useEffect(() => {
    console.log('ProgressChart: analyses prop changed:', {
      length: analyses?.length || 0,
      isLoading,
      timestamp: new Date().toISOString(),
      analyses,
    });
    if (analyses && analyses.length > 0) {
      analyses.forEach((analysis, idx) => {
        console.log(`Analysis[${idx}]`, {
          shotType: analysis.shot_classification?.predicted_shot || analysis.shotClassification?.shotType || analysis.shotType || 'Drive',
          score: analysis.overall_score,
          created_at: analysis.created_at,
          createdAt: analysis.createdAt,
          full: analysis,
        });
      });
    }
  }, [analyses, isLoading]);
  
  // Transform analyses data by shot type and time range
  const chartData = useMemo(() => {
    console.log('ProgressChart: Processing analyses:', analyses);
    console.log('ProgressChart: Analyses count:', analyses?.length || 0);
    
    if (!analyses || analyses.length === 0) return [];
    
    // Group analyses by shot type and date
    const shotData: { [key: string]: { [date: string]: number[] } } = {
      'Pull Shot': {},
      'Drive': {},
      'Leg Glance': {},
      'Sweep Shot': {}
    };
    
    analyses.forEach((analysis, index) => {
      const shotType = analysis.shot_classification?.predicted_shot || 
                     analysis.shotClassification?.shotType ||
                     analysis.shotType || 'Drive';
      const score = analysis.overall_score || 0;
      const analysisDate = new Date(analysis.created_at || analysis.createdAt);
      
      if (index < 3) { // Log first 3 analyses for debugging
        console.log(`Analysis ${index}:`, {
          shotType,
          score,
          date: analysisDate,
          createdAt: analysis.created_at,
          createdAtFrontend: analysis.createdAt,
          analysis
        });
      }
      
      let dateKey: string;
      
      switch (timeRange) {
        case 'weekly':
          // Get week start date (Sunday)
          const weekStart = new Date(analysisDate);
          weekStart.setDate(analysisDate.getDate() - analysisDate.getDay());
          dateKey = weekStart.toISOString().split('T')[0];
          break;
        case 'monthly':
          dateKey = `${analysisDate.getFullYear()}-${(analysisDate.getMonth() + 1).toString().padStart(2, '0')}`;
          break;
        default: // daily
          dateKey = analysisDate.toISOString().split('T')[0];
          break;
      }
      
      // Initialize shot type if not exists
      if (!shotData[shotType]) {
        shotData[shotType] = {};
      }
      
      // Initialize date if not exists
      if (!shotData[shotType][dateKey]) {
        shotData[shotType][dateKey] = [];
      }
      
      shotData[shotType][dateKey].push(score);
    });
    
    // Get all unique dates and sort them
    const allDates = new Set<string>();
    Object.values(shotData).forEach(shots => {
      Object.keys(shots).forEach(date => allDates.add(date));
    });
    
    const sortedDates = Array.from(allDates).sort();
    
    // Create chart data with average scores for each shot type per date
    const chartData = sortedDates.map(date => {
      const dataPoint: ShotProgressData = { date } as any;
      
      Object.keys(shotData).forEach(shotType => {
        const scores = shotData[shotType][date] || [];
        dataPoint[shotType] = scores.length > 0 
          ? Math.round(scores.reduce((sum, score) => sum + score, 0) / scores.length)
          : 0;
      });
      
      return dataPoint;
    });
    
    console.log('ProgressChart: Final chart data:', chartData);
    console.log('ProgressChart: Sorted dates:', sortedDates);
    console.log('ProgressChart: Shot data:', shotData);
    
    return chartData;
  }, [analyses, timeRange]);
  if (isLoading) {
    return (
      <div className="bg-white rounded-xl p-6 shadow-sm border border-gray-200">
        <h2 className="text-lg font-semibold text-gray-900 mb-4">Progress Tracking</h2>
        <div className="animate-pulse">
          <div className="h-64 bg-gray-200 rounded"></div>
        </div>
      </div>
    );
  }

  const formatDateLabel = (dateStr: string) => {
    const date = new Date(dateStr);
    switch (timeRange) {
      case 'weekly':
        return `Week of ${date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' })}`;
      case 'monthly':
        return date.toLocaleDateString('en-US', { month: 'short', year: 'numeric' });
      default:
        return date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
    }
  };

  if (chartData.length === 0) {
    return (
      <div className="bg-white rounded-xl p-6 shadow-sm border border-gray-200">
        <h2 className="text-lg font-semibold text-gray-900 mb-4">Progress Tracking</h2>
        <div className="text-center py-12">
          <div className="text-4xl mb-4">📊</div>
          <h3 className="text-lg font-medium text-gray-900 mb-2">No progress data yet</h3>
          <p className="text-gray-600">
            Complete a few analyses to see your improvement over time
          </p>
        </div>
      </div>
    );
  }

  const CustomTooltip = ({ active, payload, label }: any) => {
    if (active && payload && payload.length) {
      return (
        <div className="bg-white p-3 border border-gray-200 rounded-lg shadow-lg">
          <p className="text-sm font-medium text-gray-900 mb-2">{label}</p>
          {payload.map((entry: any, index: number) => (
            <p key={index} className="text-xs" style={{ color: entry.color }}>
              {entry.name}: {entry.value}
            </p>
          ))}
        </div>
      );
    }
    return null;
  };

  return (
    <div className="bg-white rounded-xl p-6 shadow-sm border border-gray-200">
      <div className="flex items-center justify-between mb-4">
        <h2 className="text-lg font-semibold text-gray-900">Shot Progress Tracking</h2>
        
        {/* Time Range Selector */}
        <div className="flex items-center space-x-2">
          <span className="text-sm text-gray-600 mr-2">View:</span>
          {(['daily', 'weekly', 'monthly'] as TimeRange[]).map((range) => (
            <button
              key={range}
              onClick={() => setTimeRange(range)}
              className={`px-3 py-1 text-xs rounded-full transition-colors ${
                timeRange === range
                  ? 'bg-cricket-primary text-white'
                  : 'bg-gray-100 text-gray-600 hover:bg-gray-200'
              }`}
            >
              {range.charAt(0).toUpperCase() + range.slice(1)}
            </button>
          ))}
        </div>
      </div>
      
      {/* Shot Types Legend */}
      <div className="flex items-center justify-center space-x-6 mb-4 text-xs">
        <div className="flex items-center">
          <div className="w-3 h-3 bg-blue-500 rounded-full mr-2"></div>
          <span className="text-gray-600">Pull Shot</span>
        </div>
        <div className="flex items-center">
          <div className="w-3 h-3 bg-cricket-primary rounded-full mr-2"></div>
          <span className="text-gray-600">Drive</span>
        </div>
        <div className="flex items-center">
          <div className="w-3 h-3 bg-green-500 rounded-full mr-2"></div>
          <span className="text-gray-600">Leg Glance</span>
        </div>
        <div className="flex items-center">
          <div className="w-3 h-3 bg-red-500 rounded-full mr-2"></div>
          <span className="text-gray-600">Sweep Shot</span>
        </div>
      </div>

      <div className="h-64">
        <ResponsiveContainer width="100%" height="100%">
          <LineChart data={chartData}>
            <CartesianGrid strokeDasharray="3 3" stroke="#f0f0f0" />
            <XAxis 
              dataKey="date" 
              stroke="#6b7280"
              fontSize={12}
              tickFormatter={formatDateLabel}
            />
            <YAxis 
              stroke="#6b7280"
              fontSize={12}
              domain={[0, 100]}
              label={{ value: 'Overall Score', angle: -90, position: 'insideLeft' }}
            />
            <Tooltip content={<CustomTooltip />} />
            
            {/* Pull Shot */}
            <Line
              type="monotone"
              dataKey="Pull Shot"
              stroke="#3b82f6"
              strokeWidth={3}
              dot={{ fill: '#3b82f6', strokeWidth: 2, r: 4 }}
              activeDot={{ r: 6, stroke: '#3b82f6', strokeWidth: 2 }}
            />
            
            {/* Drive */}
            <Line
              type="monotone"
              dataKey="Drive"
              stroke="#2d5a2d"
              strokeWidth={2}
              dot={{ fill: '#2d5a2d', strokeWidth: 2, r: 3 }}
            />
            
            {/* Leg Glance */}
            <Line
              type="monotone"
              dataKey="Leg Glance"
              stroke="#10b981"
              strokeWidth={2}
              dot={{ fill: '#10b981', strokeWidth: 2, r: 3 }}
            />
            
            {/* Sweep Shot */}
            <Line
              type="monotone"
              dataKey="Sweep Shot"
              stroke="#ef4444"
              strokeWidth={2}
              dot={{ fill: '#ef4444', strokeWidth: 2, r: 3 }}
            />
          </LineChart>
        </ResponsiveContainer>
      </div>

      {/* Shot Performance Summary */}
      <div className="mt-4 grid grid-cols-4 gap-4">
        {['Pull Shot', 'Drive', 'Leg Glance', 'Sweep Shot'].map((shotType, index) => {
          const shotScores = chartData.map(d => d[shotType]).filter(score => score > 0);
          const avgScore = shotScores.length > 0 
            ? Math.round(shotScores.reduce((sum, score) => sum + score, 0) / shotScores.length)
            : 0;
          const bestScore = shotScores.length > 0 ? Math.max(...shotScores) : 0;
          const colors = ['#3b82f6', '#2d5a2d', '#10b981', '#ef4444'];
          
          return (
            <div key={shotType} className="text-center p-3 bg-gray-50 rounded-lg">
              <div 
                className="w-4 h-4 rounded-full mx-auto mb-2" 
                style={{ backgroundColor: colors[index] }}
              ></div>
              <p className="text-xs text-gray-600 mb-1">{shotType}</p>
              <p className="text-sm font-semibold text-gray-900">
                Avg: {avgScore} | Best: {bestScore}
              </p>
              <p className="text-xs text-gray-500">
                {shotScores.length} {timeRange === 'daily' ? 'sessions' : timeRange === 'weekly' ? 'weeks' : 'months'}
              </p>
            </div>
          );
        })}
      </div>
    </div>
  );
};

export default ProgressChart;