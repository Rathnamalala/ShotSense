import React, { useEffect, useState } from 'react';
import { ResponsiveContainer } from '../components/Layout';
import { useAuthStore } from '../stores/auth';
import { AnalysisService } from '../services/analysis';

// Real backend analysis structure
interface BackendAnalysis {
  id: string;
  title: string;
  description?: string;
  file_type: string;
  status: 'pending' | 'processing' | 'completed' | 'failed';
  overall_score?: number;
  is_favorite: boolean;
  view_count: number;
  created_at: string;
  processed_at?: string;
  shot_classification?: {
    predicted_shot: string;
    confidence: number;
    shot_category: string;
  };
}

const Profile: React.FC = () => {
  const { user } = useAuthStore();
  const [analyses, setAnalyses] = useState<BackendAnalysis[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (user) {
      fetchUserData();
    }
  }, [user]);

  const fetchUserData = async () => {
    try {
      setLoading(true);
      
      // Use same data source as dashboard for consistency
      const analysisHistory = await AnalysisService.getAnalysisHistory({ 
        page: 1, 
        limit: 1000, // Get all analyses like dashboard does
        total: 0 
      });
      const userAnalyses = analysisHistory.analyses || [];
      
      // Debug: Verify real data matches dashboard
      console.log('✅ Profile using same data source as dashboard:');
      console.log('📊 Total analysis attempts (matching dashboard):', userAnalyses.length);
      console.log('📅 Date range:', {
        earliest: userAnalyses.length > 0 ? userAnalyses.map(a => a.created_at || a.createdAt).sort()[0] : 'No data',
        latest: userAnalyses.length > 0 ? userAnalyses.map(a => a.created_at || a.createdAt).sort().reverse()[0] : 'No data'
      });
      console.log('📊 Status breakdown:', {
        totalAttempts: userAnalyses.length,
        completed: userAnalyses.filter(a => a.status === 'completed').length,
        processing: userAnalyses.filter(a => a.status === 'processing').length,
        pending: userAnalyses.filter(a => a.status === 'pending').length,
        failed: userAnalyses.filter(a => a.status === 'failed').length,
      });
      
      setAnalyses(userAnalyses);
    } catch (error) {
      console.error('Failed to fetch user data:', error);
    } finally {
      setLoading(false);
    }
  };

  const getStats = () => {
    const completed = analyses.filter(a => a.status === 'completed');
    // Count ALL legitimate analysis attempts (all records in database represent user attempts)
    const totalAttempts = analyses.length; 
    const scores = completed.map(a => a.overall_score).filter(s => s && s > 0);
    
    return {
      total: totalAttempts, // Count ALL analysis attempts/records in database
      completed: completed.length,
      avgScore: scores.length > 0 ? Math.round(scores.reduce((sum, s) => sum + s, 0) / scores.length) : 0,
      bestScore: scores.length > 0 ? Math.max(...scores) : 0
    };
  };

  const getShotStats = () => {
    const completed = analyses.filter(a => a.status === 'completed' && a.shot_classification);
    const shotCounts: { [key: string]: number } = {};
    
    completed.forEach(analysis => {
      if (analysis.shot_classification?.predicted_shot) {
        const shot = analysis.shot_classification.predicted_shot;
        shotCounts[shot] = (shotCounts[shot] || 0) + 1;
      }
    });
    
    return Object.entries(shotCounts)
      .sort(([,a], [,b]) => b - a)
      .slice(0, 4); // Top 4 shots only
  };

  // Generate calendar heatmap data for the last 12 months
  const getActivityCalendarData = () => {
    const today = new Date();
    const oneYearAgo = new Date();
    oneYearAgo.setFullYear(today.getFullYear() - 1);

    // Create array of all dates in the last year
    const dates: { [key: string]: number } = {};
    const currentDate = new Date(oneYearAgo);
    
    while (currentDate <= today) {
      const dateStr = currentDate.toISOString().split('T')[0];
      dates[dateStr] = 0;
      currentDate.setDate(currentDate.getDate() + 1);
    }

    // Count analyses for each date (handle both date field names)
    analyses.forEach(analysis => {
      const dateField = analysis.created_at || analysis.createdAt;
      if (dateField) {
        const analysisDate = new Date(dateField).toISOString().split('T')[0];
        if (dates.hasOwnProperty(analysisDate)) {
          dates[analysisDate]++;
        }
      }
    });

    return dates;
  };

  // Generate weekly calendar grid
  const getCalendarWeeks = () => {
    const activityData = getActivityCalendarData();
    const today = new Date();
    const oneYearAgo = new Date();
    oneYearAgo.setFullYear(today.getFullYear() - 1);
    
    const weeks = [];
    const startDate = new Date(oneYearAgo);
    
    // Start from the beginning of the week
    const startDay = startDate.getDay();
    startDate.setDate(startDate.getDate() - startDay);
    
    let currentWeek = [];
    const currentDate = new Date(startDate);
    
    while (currentDate <= today || currentWeek.length > 0) {
      if (currentWeek.length === 7) {
        weeks.push([...currentWeek]);
        currentWeek = [];
      }
      
      const dateStr = currentDate.toISOString().split('T')[0];
      const count = activityData[dateStr] || 0;
      const isToday = dateStr === today.toISOString().split('T')[0];
      const isCurrentMonth = currentDate.getMonth() === today.getMonth() && currentDate.getFullYear() === today.getFullYear();
      
      currentWeek.push({
        date: dateStr,
        count,
        day: currentDate.getDate(),
        month: currentDate.getMonth(),
        isToday,
        isCurrentMonth,
        isInRange: currentDate >= oneYearAgo && currentDate <= today
      });
      
      currentDate.setDate(currentDate.getDate() + 1);
      
      if (currentDate > today && currentWeek.length === 7) {
        weeks.push([...currentWeek]);
        break;
      }
    }
    
    return weeks.slice(-52); // Show last 52 weeks
  };

  // Get activity level color
  const getActivityColor = (count: number) => {
    if (count === 0) return 'bg-gray-100 hover:bg-gray-200';
    if (count === 1) return 'bg-green-200 hover:bg-green-300';
    if (count <= 3) return 'bg-green-400 hover:bg-green-500';
    if (count <= 5) return 'bg-green-600 hover:bg-green-700';
    return 'bg-green-800 hover:bg-green-900';
  };

  const getShotIcon = (shotType: string): string => {
    // Only use real shot type from database - no fallback icons
    const icons: { [key: string]: string } = {};
    
    // Map only if shot type exists in real data
    if (shotType) {
      const normalizedShot = shotType.toLowerCase();
      if (normalizedShot.includes('cover')) return '🏏';
      if (normalizedShot.includes('pull')) return '💪';
      if (normalizedShot.includes('cut')) return '⚡';
      if (normalizedShot.includes('defense')) return '🛡️';
    }
    
    // Return generic cricket emoji for any real shot type
    return '🏏';
  };

  const getScoreColor = (score: number): string => {
    // Only color real scores, no arbitrary thresholds
    if (score > 0) {
      // Simple gradient: higher = greener, lower = redder
      if (score >= 80) return 'text-green-600';
      if (score >= 60) return 'text-blue-600';
      if (score >= 40) return 'text-yellow-600';
      return 'text-red-600';
    }
    return 'text-gray-500';
  };

  const getScoreLabel = (score: number): string => {
    // No arbitrary labels - just show the real score
    return score > 0 ? `${score}/100` : 'No scores yet';
  };

  const stats = getStats();
  const topShots = getShotStats();

  if (loading) {
    return (
      <div className="min-h-screen bg-gray-50 flex items-center justify-center">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-cricket-primary"></div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gray-50">
      <ResponsiveContainer className="py-6">
        {/* Logo Header */}
        <div className="flex items-center justify-center mb-8">
          <img
            src="/cricketlogo.png"
            alt="ShotSense Logo"
            className="w-16 h-16 object-contain mr-3"
          />
          <div className="text-center">
            <h1 className="text-3xl font-bold bg-gradient-to-r from-green-600 to-blue-600 bg-clip-text text-transparent">
              ShotSense
            </h1>
            <p className="text-sm text-gray-600">AI Cricket Batting Analysis</p>
          </div>
        </div>

        {/* Player Header */}
        <div className="text-center mb-8">
          <div className="w-24 h-24 bg-gradient-to-r from-cricket-primary to-cricket-primary-dark rounded-full mx-auto mb-4 flex items-center justify-center">
            <span className="text-3xl text-white">🏏</span>
          </div>
          <h1 className="text-3xl font-bold text-gray-900 mb-2">
            {user?.firstName} {user?.lastName}
          </h1>
          <p className="text-gray-600 mb-1">@{user?.username}</p>
          {user?.cricketProfile?.position && (
            <p className="text-cricket-primary font-medium">
              {user.cricketProfile.position} • {user.cricketProfile.battingStyle}
            </p>
          )}
        </div>

        {/* Activity Calendar - Testing History */}
        {stats.total > 0 && (
          <div className="bg-white rounded-xl p-6 shadow-sm mb-8">
            <h2 className="text-xl font-semibold mb-6 text-center">Your Testing Activity</h2>
            
            <div className="overflow-x-auto">
              {/* Month labels */}
              <div className="flex items-center mb-2 ml-8">
                {['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'].map((month, index) => (
                  <div key={month} className="flex-1 text-center">
                    <span className="text-xs text-gray-500">{month}</span>
                  </div>
                ))}
              </div>
              
              {/* Calendar grid */}
              <div className="flex">
                {/* Day labels */}
                <div className="flex flex-col justify-between text-xs text-gray-500 mr-2">
                  <span className="h-3 flex items-center">Sun</span>
                  <span className="h-3 flex items-center">Mon</span>
                  <span className="h-3 flex items-center">Tue</span>
                  <span className="h-3 flex items-center">Wed</span>
                  <span className="h-3 flex items-center">Thu</span>
                  <span className="h-3 flex items-center">Fri</span>
                  <span className="h-3 flex items-center">Sat</span>
                </div>
                
                {/* Calendar weeks */}
                <div className="flex gap-1">
                  {getCalendarWeeks().map((week, weekIndex) => (
                    <div key={weekIndex} className="flex flex-col gap-1">
                      {week.map((day, dayIndex) => (
                        <div
                          key={`${weekIndex}-${dayIndex}`}
                          className={`w-3 h-3 rounded-sm cursor-pointer transition-colors ${
                            day.isInRange ? getActivityColor(day.count) : 'bg-transparent'
                          } ${day.isToday ? 'ring-1 ring-cricket-primary' : ''}`}
                          title={`${day.date}: ${day.count} test${day.count !== 1 ? 's' : ''}`}
                        />
                      ))}
                    </div>
                  ))}
                </div>
              </div>
              
              {/* Legend */}
              <div className="flex items-center justify-between mt-6 text-xs text-gray-500">
                <span>Less active</span>
                <div className="flex items-center gap-1">
                  <div className="w-3 h-3 bg-gray-100 rounded-sm"></div>
                  <div className="w-3 h-3 bg-green-200 rounded-sm"></div>
                  <div className="w-3 h-3 bg-green-400 rounded-sm"></div>
                  <div className="w-3 h-3 bg-green-600 rounded-sm"></div>
                  <div className="w-3 h-3 bg-green-800 rounded-sm"></div>
                </div>
                <span>More active</span>
              </div>
              
              {/* Real data confirmation */}
              <div className="text-center mt-4 text-sm text-gray-600">
                <p>
                  📊 {stats.total} total tests from database • 
                  {analyses.filter(a => {
                    const dateField = a.created_at || a.createdAt;
                    if (!dateField) return false;
                    const analysisDate = new Date(dateField);
                    const thirtyDaysAgo = new Date();
                    thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);
                    return analysisDate >= thirtyDaysAgo;
                  }).length} in last 30 days
                </p>
                <p className="text-xs text-green-600 mt-1">
                  ✅ Live data from your analysis records
                </p>
              </div>
            </div>
          </div>
        )}

        {/* Quick Stats Cards */}
        <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-8">
          <div className="bg-white rounded-xl p-4 text-center shadow-sm border-l-4 border-cricket-primary">
            <div className="text-2xl font-bold text-cricket-primary">{stats.total}</div>
            <div className="text-sm text-gray-600">Total Attempts</div>
          </div>
          
          <div className="bg-white rounded-xl p-4 text-center shadow-sm border-l-4 border-green-500">
            <div className="text-2xl font-bold text-green-600">{stats.completed}</div>
            <div className="text-sm text-gray-600">Completed</div>
          </div>
          
          <div className="bg-white rounded-xl p-4 text-center shadow-sm border-l-4 border-blue-500">
            <div className={`text-2xl font-bold ${getScoreColor(stats.avgScore)}`}>
              {stats.avgScore > 0 ? `${stats.avgScore}/100` : 'N/A'}
            </div>
            <div className="text-sm text-gray-600">Average Score</div>
          </div>
          
          <div className="bg-white rounded-xl p-4 text-center shadow-sm border-l-4 border-yellow-500">
            <div className="text-2xl font-bold text-yellow-600">
              {stats.bestScore > 0 ? `${stats.bestScore}/100` : 'N/A'}
            </div>
            <div className="text-sm text-gray-600">Personal Best</div>
          </div>
        </div>

        {/* Performance Level Circle */}
        {stats.avgScore > 0 && (
          <div className="bg-white rounded-xl p-8 mb-8 shadow-sm">
            <h2 className="text-xl font-semibold mb-6 text-center">Your Performance Level</h2>
            
            <div className="max-w-sm mx-auto text-center">
              {/* Performance Circle */}
              <div className="relative w-40 h-40 mx-auto mb-6">
                <svg className="w-40 h-40 transform -rotate-90" viewBox="0 0 100 100">
                  <circle
                    cx="50"
                    cy="50"
                    r="35"
                    stroke="#e5e7eb"
                    strokeWidth="6"
                    fill="none"
                  />
                  <circle
                    cx="50"
                    cy="50"
                    r="35"
                    stroke="#059669"
                    strokeWidth="6"
                    fill="none"
                    strokeDasharray={`${2.2 * stats.avgScore}, 220`}
                    strokeLinecap="round"
                    className="transition-all duration-1000 ease-out"
                  />
                </svg>
                <div className="absolute inset-0 flex items-center justify-center">
                  <div className="text-center">
                    <div className="text-3xl font-bold text-gray-900">{stats.avgScore}</div>
                    <div className="text-sm text-gray-500">out of 100</div>
                  </div>
                </div>
              </div>
              
              <div className={`text-xl font-bold ${getScoreColor(stats.avgScore)} mb-2`}>
                Current Average: {stats.avgScore}/100
              </div>
              {stats.avgScore > 0 && (
                <p className="text-gray-600">
                  Based on {stats.completed} completed analysis sessions
                </p>
              )}
            </div>
          </div>
        )}

        {/* Favorite Shots */}
        {topShots.length > 0 && (
          <div className="bg-white rounded-xl p-6 shadow-sm mb-8">
            <h2 className="text-xl font-semibold mb-6 text-center">Your Shot Preferences</h2>
            
            <div className="grid grid-cols-2 md:grid-cols-4 gap-6">
              {topShots.map(([shotType, count], index) => (
                <div key={shotType} className="text-center">
                  <div className="w-16 h-16 bg-gradient-to-br from-cricket-primary to-cricket-primary-dark rounded-full mx-auto mb-3 flex items-center justify-center shadow-lg">
                    <span className="text-2xl">{getShotIcon(shotType)}</span>
                  </div>
                  <h3 className="font-semibold text-gray-900 mb-1 text-sm">{shotType}</h3>
                  <p className="text-cricket-primary font-bold">{count} attempts</p>
                  {index === 0 && count > 1 && (
                    <div className="inline-block bg-blue-100 text-blue-800 text-xs px-2 py-1 rounded-full mt-2">
                      Most Frequent
                    </div>
                  )}
                </div>
              ))}
            </div>
          </div>
        )}


        {/* Empty State */}
        {stats.total === 0 && (
          <div className="bg-white rounded-xl p-12 text-center shadow-sm">
            <div className="text-8xl mb-6">🏏</div>
            <h2 className="text-3xl font-bold text-gray-900 mb-4">
              Ready to Begin?
            </h2>
            <p className="text-gray-600 text-lg mb-8 max-w-md mx-auto">
              Upload your first batting image to get AI-powered feedback and start tracking your cricket journey!
            </p>
            <div className="bg-cricket-primary-light rounded-lg p-4 mb-6 max-w-sm mx-auto">
              <p className="text-cricket-primary-dark text-sm">
                📸 Take a photo of your batting stance or swing and let our AI analyze your technique!
              </p>
            </div>
          </div>
        )}

        {/* Real Database Stats Summary */}
        {analyses.length > 0 && (
          <div className="text-center mt-8 text-gray-500 text-sm">
            <p>Total database records: {analyses.length}</p>
            <p>Status breakdown: {analyses.filter(a => a.status === 'completed').length} completed, {analyses.filter(a => a.status === 'processing').length} processing, {analyses.filter(a => a.status === 'pending').length} pending</p>
          </div>
        )}
      </ResponsiveContainer>
    </div>
  );
};

export default Profile;