import { useState, useEffect, useMemo } from 'react';
import { useAuthStore } from '../../stores/auth';
import { useImageAnalysisStore } from '../../stores/imageAnalysis';
import { MobileHeader, ResponsiveContainer } from '../../components/Layout';
import { CricketAnalysis } from '../../types';
import { AnalysisService } from '../../services/analysis';
import { getShotTypeIcon } from '../../utils';
import {
  LineChart,
  Line,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
  ResponsiveContainer as RechartsResponsiveContainer,
  BarChart,
  Bar,
  AreaChart,
  Area,
  PieChart,
  Pie,
  Cell
} from 'recharts';
import toast from 'react-hot-toast';
import DailyAttemptsProgressChart from '../../components/Progress/DailyAttemptsProgressChart';

type TimeRange = 'daily' | 'weekly' | 'monthly';
type ChartType = 'line' | 'bar' | 'area';

const ProgressAnalysis = () => {
  const { user } = useAuthStore();
  const { loadStats, lastDataUpdate } = useImageAnalysisStore();
  const [analyses, setAnalyses] = useState<CricketAnalysis[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [timeRange, setTimeRange] = useState<TimeRange>('weekly');
  const [chartType, setChartType] = useState<ChartType>('line');
  const [selectedShots, setSelectedShots] = useState<string[]>(['Pull Shot', 'Drive', 'Leg Glance', 'Sweep Shot']);
  const [selectedDate, setSelectedDate] = useState<string>(new Date().toISOString().slice(0, 10));

  useEffect(() => {
    const loadProgressData = async () => {
      if (!user) return;
      
      setIsLoading(true);
      
      try {
        await loadStats();
        
        // Get all user's analysis history
        const userAnalyses = await AnalysisService.getAnalysisHistory({
          page: 1,
          limit: 200, // Get more data for better charts
          total: 0 // Will be updated by the response
        });
        
        console.log('ProgressAnalysis: Loaded analyses from backend:', userAnalyses.analyses);
        console.log('ProgressAnalysis: Number of analyses:', userAnalyses.analyses.length);
        setAnalyses(userAnalyses.analyses);
        
      } catch (error: any) {
        console.error('Failed to load progress data:', error);
        toast.error('Failed to load progress data');
      } finally {
        setIsLoading(false);
      }
    };

    loadProgressData();
  }, [user, loadStats]);

  // Watch for data updates from completed analyses
  useEffect(() => {
    if (lastDataUpdate > 0 && !isLoading) {
      // Reload progress data when new analysis is completed
      const loadUpdatedProgressData = async () => {
        try {
          const userAnalyses = await AnalysisService.getAnalysisHistory({
            page: 1,
            limit: 200,
            total: 0
          });
          setAnalyses(userAnalyses.analyses);
        } catch (error) {
          console.error('Failed to load updated progress data:', error);
        }
      };
      
      loadUpdatedProgressData();
    }
  }, [lastDataUpdate, isLoading]);

  // Helper function to format dates for display
  const formatDateForDisplay = (dateStr: string, range: TimeRange): string => {
    const date = new Date(dateStr);
    
    switch (range) {
      case 'daily':
        return date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
      case 'weekly':
        const endOfWeek = new Date(date);
        endOfWeek.setDate(date.getDate() + 6);
        return `${date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' })} - ${endOfWeek.toLocaleDateString('en-US', { month: 'short', day: 'numeric' })}`;
      case 'monthly':
        return date.toLocaleDateString('en-US', { month: 'long', year: 'numeric' });
      default:
        return dateStr;
    }
  };

  // Process data for charts based on time range
  const chartData = useMemo(() => {
    if (!analyses.length) return [];

    const shotData: { [key: string]: { [date: string]: number[] } } = {};
    
    // Initialize shot types
    selectedShots.forEach(shot => {
      shotData[shot] = {};
    });

    // Group data by time period
    analyses.forEach(analysis => {
      const shotType = analysis.shot_classification?.predicted_shot || analysis.shotClassification?.shotType;
      const score = analysis.overall_score;
      const date = new Date(analysis.created_at || analysis.createdAt);

      if (!shotType || !score || !selectedShots.includes(shotType)) return;

      let dateKey: string;
      
      switch (timeRange) {
        case 'daily':
          dateKey = date.toISOString().split('T')[0]; // YYYY-MM-DD
          break;
        case 'weekly':
          const weekStart = new Date(date);
          weekStart.setDate(date.getDate() - date.getDay()); // Start of week
          dateKey = weekStart.toISOString().split('T')[0];
          break;
        case 'monthly':
          dateKey = `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}`;
          break;
        default:
          dateKey = date.toISOString().split('T')[0];
      }

      if (!shotData[shotType][dateKey]) {
        shotData[shotType][dateKey] = [];
      }
      shotData[shotType][dateKey].push(score);
    });

    // Convert to chart format
    const allDates = new Set<string>();
    Object.values(shotData).forEach(shotDates => {
      Object.keys(shotDates).forEach(date => allDates.add(date));
    });

    const sortedDates = Array.from(allDates).sort();
    
    return sortedDates.map(date => {
      const dataPoint: any = { 
        date,
        formattedDate: formatDateForDisplay(date, timeRange)
      };
      
      selectedShots.forEach(shot => {
        const scores = shotData[shot][date] || [];
        dataPoint[shot] = scores.length > 0 
          ? Math.round(scores.reduce((a, b) => a + b, 0) / scores.length)
          : null;
        dataPoint[`${shot}_count`] = scores.length;
      });
      
      return dataPoint;
    }).filter(item => selectedShots.some(shot => item[shot] !== null));
  }, [analyses, timeRange, selectedShots]);

  // Calculate summary stats
  const summaryStats = useMemo(() => {
    const stats: { [shot: string]: { avg: number, best: number, total: number, trend: number } } = {};
    
    selectedShots.forEach(shot => {
      const shotAnalyses = analyses.filter(a => 
        (a.shot_classification?.predicted_shot || a.shotClassification?.shotType) === shot && 
        (a.overall_score ?? 0) > 0
      );
      
      if (shotAnalyses.length === 0) {
        stats[shot] = { avg: 0, best: 0, total: 0, trend: 0 };
        return;
      }
      
      const scores = shotAnalyses.map(a => a.overall_score ?? 0).filter(s => s > 0);
      const avg = scores.length > 0 ? Math.round(scores.reduce((a, b) => a + b, 0) / scores.length) : 0;
      const best = scores.length > 0 ? Math.round(Math.max(...scores)) : 0;
      const total = shotAnalyses.length;
      
      // Calculate trend (improvement over time)
      const recent = shotAnalyses.slice(-5); // Last 5 analyses
      const older = shotAnalyses.slice(0, 5); // First 5 analyses
      const recentAvg = recent.length > 0 ? recent.reduce((a, b) => a + (b.overall_score ?? 0), 0) / recent.length : 0;
      const olderAvg = older.length > 0 ? older.reduce((a, b) => a + (b.overall_score ?? 0), 0) / older.length : 0;
      const trend = recentAvg - olderAvg;
      
      stats[shot] = { avg, best, total, trend };
    });
    
    return stats;
  }, [analyses, selectedShots]);

  // Colors for different shots
  const shotColors = {
    'Pull Shot': '#06B6D4',   // Cyan
    'Drive': '#8B5CF6',       // Purple  
    'Leg Glance': '#F59E0B',  // Amber
    'Sweep Shot': '#10B981'   // Emerald
  };

  const handleShotToggle = (shot: string) => {
    setSelectedShots(prev => 
      prev.includes(shot) 
        ? prev.filter(s => s !== shot)
        : [...prev, shot]
    );
  };

  if (isLoading) {
    return (
      <div className="min-h-screen bg-gray-50 flex items-center justify-center">
        <div className="text-center">
          <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-cricket-primary mx-auto mb-4"></div>
          <p className="text-gray-600">Loading progress data...</p>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gray-50">
      {/* Mobile Header */}
      <MobileHeader />
      {/* Desktop Header */}
      <div className="hidden lg:block bg-white border-b border-gray-200">
        <ResponsiveContainer>
          <div className="py-6">
            <div className="flex items-center justify-between">
              <div>
                <h1 className="text-2xl lg:text-3xl font-bold text-gray-900">
                  Progress Analysis 📈
                </h1>
                <p className="mt-1 text-sm lg:text-base text-gray-600">
                  Track your batting improvement across different cricket shots
                </p>
              </div>
            </div>
          </div>
        </ResponsiveContainer>
      </div>

      {/* Main Content */}
      <ResponsiveContainer className="py-4 lg:py-8">
        {/* Controls */}
        <div className="bg-white rounded-xl p-6 shadow-sm border border-gray-200 mb-6">
          <div className="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-4">
            {/* Time Range Filter */}
            <div className="flex items-center space-x-2">
              <label className="text-sm font-medium text-gray-700">Time Range:</label>
              <div className="flex rounded-lg border border-gray-300 overflow-hidden">
                {(['daily', 'weekly', 'monthly'] as TimeRange[]).map((range) => (
                  <button
                    key={range}
                    onClick={() => setTimeRange(range)}
                    className={`px-4 py-2 text-sm font-medium transition-colors ${
                      timeRange === range
                        ? 'bg-cricket-primary text-white'
                        : 'bg-white text-gray-700 hover:bg-gray-50'
                    }`}
                  >
                    {range.charAt(0).toUpperCase() + range.slice(1)}
                  </button>
                ))}
              </div>
            </div>

            {/* Chart Type */}
            <div className="flex items-center space-x-2">
              <label className="text-sm font-medium text-gray-700">Chart Type:</label>
              <div className="flex rounded-lg border border-gray-300 overflow-hidden">
                {(['line', 'bar', 'area'] as ChartType[]).map((type) => (
                  <button
                    key={type}
                    onClick={() => setChartType(type)}
                    className={`px-4 py-2 text-sm font-medium transition-colors ${
                      chartType === type
                        ? 'bg-cricket-primary text-white'
                        : 'bg-white text-gray-700 hover:bg-gray-50'
                    }`}
                  >
                    {type.charAt(0).toUpperCase() + type.slice(1)}
                  </button>
                ))}
              </div>
            </div>

            {/* Shot Selection */}
            <div className="flex items-center space-x-2">
              <label className="text-sm font-medium text-gray-700">Shots:</label>
              <div className="flex flex-wrap gap-2">
                {['Pull Shot', 'Drive', 'Leg Glance', 'Sweep Shot'].map((shot) => (
                  <button
                    key={shot}
                    onClick={() => handleShotToggle(shot)}
                    className={`inline-flex items-center px-3 py-1 rounded-full text-sm font-medium transition-colors ${
                      selectedShots.includes(shot)
                        ? 'text-white'
                        : 'bg-gray-100 text-gray-700 hover:bg-gray-200'
                    }`}
                    style={{ 
                      backgroundColor: selectedShots.includes(shot) ? shotColors[shot as keyof typeof shotColors] : undefined 
                    }}
                  >
                    <span className="mr-1">{getShotTypeIcon(shot)}</span>
                    {shot}
                  </button>
                ))}
              </div>
            </div>
          </div>
        </div>

        {/* Summary Stats */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-6">
          {selectedShots.map((shot) => {
            const stat = summaryStats[shot];
            return (
              <div key={shot} className="bg-white rounded-xl p-6 shadow-sm border border-gray-200">
                <div className="flex items-center justify-between mb-4">
                  <div className="flex items-center">
                    <span className="text-2xl mr-2">{getShotTypeIcon(shot)}</span>
                    <h3 className="font-semibold text-gray-900">{shot}</h3>
                  </div>
                  <div 
                    className="w-4 h-4 rounded-full"
                    style={{ backgroundColor: shotColors[shot as keyof typeof shotColors] }}
                  ></div>
                </div>
                
                <div className="space-y-3">
                  <div className="flex justify-between">
                    <span className="text-gray-600 text-sm">Average</span>
                    <span className="font-bold text-lg" style={{ color: shotColors[shot as keyof typeof shotColors] }}>
                      {stat.avg}/100
                    </span>
                  </div>
                  
                  <div className="flex justify-between">
                    <span className="text-gray-600 text-sm">Best</span>
                    <span className="font-medium text-green-600">{stat.best}/100</span>
                  </div>
                  
                  <div className="flex justify-between">
                    <span className="text-gray-600 text-sm">Total</span>
                    <span className="font-medium text-gray-700">{stat.total}</span>
                  </div>
                  
                  <div className="flex justify-between">
                    <span className="text-gray-600 text-sm">Trend</span>
                    <span className={`font-medium flex items-center ${
                      stat.trend > 0 ? 'text-green-600' : stat.trend < 0 ? 'text-red-600' : 'text-gray-600'
                    }`}>
                      {stat.trend > 0 ? '↗️' : stat.trend < 0 ? '↘️' : '➡️'}
                      {stat.trend > 0 ? '+' : ''}{stat.trend.toFixed(1)}
                    </span>
                  </div>
                </div>
              </div>
            );
          })}
        </div>

        {/* Main Chart */}
        <div className="bg-white rounded-xl p-6 shadow-sm border border-gray-200 mb-6">
          <div className="flex items-center justify-between mb-6">
            <h2 className="text-xl font-semibold text-gray-900">
              Shot Performance Over Time ({timeRange})
            </h2>
            <div className="text-sm text-gray-600">
              {chartData.length} data points
            </div>
          </div>

          {chartData.length === 0 ? (
            <div className="h-96 flex items-center justify-center text-gray-500">
              <div className="text-center">
                <div className="text-6xl mb-4">📊</div>
                <h3 className="text-lg font-medium mb-2">No data available</h3>
                <p className="text-sm">Upload more batting analyses to see progress charts</p>
              </div>
            </div>
          ) : (
            <div className="h-96">
              <RechartsResponsiveContainer width="100%" height="100%">
                {chartType === 'line' ? (
                  <LineChart data={chartData}>
                    <CartesianGrid strokeDasharray="3 3" />
                    <XAxis
                      dataKey="formattedDate"
                      tick={{ fontSize: 12 }}
                      angle={-45}
                      textAnchor="end"
                      height={60}
                    />
                    <YAxis domain={[0, 100]} />
                    <Tooltip />
                    <Legend />
                    {selectedShots.map((shot) => (
                      <Line
                        key={shot}
                        type="monotone"
                        dataKey={shot}
                        stroke={shotColors[shot as keyof typeof shotColors]}
                        strokeWidth={3}
                        dot={{ fill: shotColors[shot as keyof typeof shotColors], strokeWidth: 2, r: 4 }}
                        connectNulls={false}
                      />
                    ))}
                  </LineChart>
                ) : chartType === 'bar' ? (
                  <BarChart data={chartData}>
                    <CartesianGrid strokeDasharray="3 3" />
                    <XAxis
                      dataKey="formattedDate"
                      tick={{ fontSize: 12 }}
                      angle={-45}
                      textAnchor="end"
                      height={60}
                    />
                    <YAxis domain={[0, 100]} />
                    <Tooltip />
                    <Legend />
                    {selectedShots.map((shot) => (
                      <Bar
                        key={shot}
                        dataKey={shot}
                        fill={shotColors[shot as keyof typeof shotColors]}
                        opacity={0.8}
                      />
                    ))}
                  </BarChart>
                ) : (
                  <AreaChart data={chartData}>
                    <CartesianGrid strokeDasharray="3 3" />
                    <XAxis
                      dataKey="formattedDate"
                      tick={{ fontSize: 12 }}
                      angle={-45}
                      textAnchor="end"
                      height={60}
                    />
                    <YAxis domain={[0, 100]} />
                    <Tooltip />
                    <Legend />
                    {selectedShots.map((shot) => (
                      <Area
                        key={shot}
                        type="monotone"
                        dataKey={shot}
                        stroke={shotColors[shot as keyof typeof shotColors]}
                        fill={shotColors[shot as keyof typeof shotColors]}
                        fillOpacity={0.3}
                        strokeWidth={2}
                      />
                    ))}
                  </AreaChart>
                )}
              </RechartsResponsiveContainer>
            </div>
          )}
        </div>

        {/* Shot Distribution */}
        {analyses.length > 0 && (
          <div className="bg-white rounded-xl p-6 shadow-sm border border-gray-200">
            <h3 className="text-lg font-semibold text-gray-900 mb-4">Shot Distribution</h3>
            <div className="h-64">
              <RechartsResponsiveContainer width="100%" height="100%">
                <PieChart>
                  <Pie
                    data={selectedShots.map(shot => ({
                      name: shot,
                      value: summaryStats[shot].total,
                      color: shotColors[shot as keyof typeof shotColors]
                    }))}
                    cx="50%"
                    cy="50%"
                    labelLine={false}
                    label={({ name, percent }) => `${name}: ${(percent * 100).toFixed(0)}%`}
                    outerRadius={80}
                    fill="#8884d8"
                    dataKey="value"
                  >
                    {selectedShots.map((shot, index) => (
                      <Cell key={`cell-${index}`} fill={shotColors[shot as keyof typeof shotColors]} />
                    ))}
                  </Pie>
                  <Tooltip />
                </PieChart>
              </RechartsResponsiveContainer>
            </div>
          </div>
        )}
      </ResponsiveContainer>
    </div>
  );
};

export default ProgressAnalysis;