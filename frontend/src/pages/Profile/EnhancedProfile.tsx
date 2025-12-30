import React, { useEffect, useState } from 'react';
import { ResponsiveContainer } from '../../components/Layout';
import { useAuthStore } from '../../stores/auth';
import { api } from '../../services/api';
import { CricketAnalysis } from '../../types';

interface ProfileStats {
  totalAnalyses: number;
  averageScore: number;
  bestScore: number;
  shotStatistics: {
    [shotType: string]: {
      count: number;
      averageScore: number;
      bestScore: number;
      lastPlayed: string;
    };
  };
  recentFeedback: {
    totalFeedbacks: number;
    averageRating: number;
    mostCommonImprovement: string;
    strongestAspect: string;
  };
  monthlyProgress: {
    thisMonth: number;
    lastMonth: number;
    improvement: number;
  };
}

const EnhancedProfile: React.FC = () => {
  const { user } = useAuthStore();
  const [stats, setStats] = useState<ProfileStats | null>(null);
  const [analyses, setAnalyses] = useState<CricketAnalysis[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (user) {
      fetchUserStats();
    }
  }, [user]);

  const fetchUserStats = async () => {
    try {
      setLoading(true);
      
      // Fetch user analyses
      const analysesResponse = await api.get(`/analysis/user/${user?.id}`);
      const userAnalyses = analysesResponse.data.analyses || [];
      setAnalyses(userAnalyses);
      
      // Calculate statistics
      const calculatedStats = calculateUserStats(userAnalyses);
      setStats(calculatedStats);
      
    } catch (error) {
      console.error('Failed to fetch user stats:', error);
    } finally {
      setLoading(false);
    }
  };

  const calculateUserStats = (analyses: CricketAnalysis[]): ProfileStats => {
    if (analyses.length === 0) {
      return {
        totalAnalyses: 0,
        averageScore: 0,
        bestScore: 0,
        shotStatistics: {},
        recentFeedback: {
          totalFeedbacks: 0,
          averageRating: 0,
          mostCommonImprovement: 'N/A',
          strongestAspect: 'N/A'
        },
        monthlyProgress: {
          thisMonth: 0,
          lastMonth: 0,
          improvement: 0
        }
      };
    }

    // Basic stats
    const scores = analyses
      .map(a => a.overall_score || 0)
      .filter(score => score > 0);
    
    const averageScore = scores.length > 0 
      ? scores.reduce((sum, score) => sum + score, 0) / scores.length 
      : 0;
    
    const bestScore = Math.max(...scores, 0);

    // Shot statistics
    const shotStats: { [key: string]: any } = {};
    analyses.forEach(analysis => {
      const shotType = analysis.shot_classification?.predicted_shot || 
                     analysis.shotClassification?.shotType || 
                     'Unknown';
      
      if (!shotStats[shotType]) {
        shotStats[shotType] = {
          count: 0,
          scores: [],
          lastPlayed: analysis.created_at || analysis.createdAt
        };
      }
      
      shotStats[shotType].count += 1;
      if (analysis.overall_score) {
        shotStats[shotType].scores.push(analysis.overall_score);
      }
    });

    // Process shot statistics
    const shotStatistics: any = {};
    Object.keys(shotStats).forEach(shotType => {
      const data = shotStats[shotType];
      shotStatistics[shotType] = {
        count: data.count,
        averageScore: data.scores.length > 0 
          ? Math.round(data.scores.reduce((sum: number, score: number) => sum + score, 0) / data.scores.length)
          : 0,
        bestScore: Math.max(...data.scores, 0),
        lastPlayed: data.lastPlayed
      };
    });

    // Monthly progress
    const now = new Date();
    const thisMonthStart = new Date(now.getFullYear(), now.getMonth(), 1);
    const lastMonthStart = new Date(now.getFullYear(), now.getMonth() - 1, 1);
    
    const thisMonthAnalyses = analyses.filter(a => {
      const createdAt = new Date(a.created_at || a.createdAt);
      return createdAt >= thisMonthStart;
    });
    
    const lastMonthAnalyses = analyses.filter(a => {
      const createdAt = new Date(a.created_at || a.createdAt);
      return createdAt >= lastMonthStart && createdAt < thisMonthStart;
    });
    
    const thisMonthAvg = thisMonthAnalyses.length > 0 
      ? thisMonthAnalyses.reduce((sum, a) => sum + (a.overall_score || 0), 0) / thisMonthAnalyses.length
      : 0;
    
    const lastMonthAvg = lastMonthAnalyses.length > 0
      ? lastMonthAnalyses.reduce((sum, a) => sum + (a.overall_score || 0), 0) / lastMonthAnalyses.length
      : 0;

    // Feedback analysis
    const feedbackAnalyses = analyses.filter(a => 
      a.improvements?.length || 
      a.strengths?.length ||
      a.improvement_suggestions?.length
    );
    
    const allImprovements = analyses.flatMap(a => 
      a.improvements || a.improvement_suggestions || []
    );
    
    const allStrengths = analyses.flatMap(a => a.strengths || []);
    
    const mostCommonImprovement = getMostFrequent(allImprovements) || 'Balance and timing';
    const strongestAspect = getMostFrequent(allStrengths) || 'Overall technique';

    return {
      totalAnalyses: analyses.length,
      averageScore: Math.round(averageScore),
      bestScore: Math.round(bestScore),
      shotStatistics,
      recentFeedback: {
        totalFeedbacks: feedbackAnalyses.length,
        averageRating: Math.round(averageScore), // Using average score as rating
        mostCommonImprovement,
        strongestAspect
      },
      monthlyProgress: {
        thisMonth: Math.round(thisMonthAvg),
        lastMonth: Math.round(lastMonthAvg),
        improvement: Math.round(thisMonthAvg - lastMonthAvg)
      }
    };
  };

  const getMostFrequent = (items: string[]): string | null => {
    if (items.length === 0) return null;
    
    const frequency: { [key: string]: number } = {};
    items.forEach(item => {
      if (typeof item === 'string') {
        frequency[item] = (frequency[item] || 0) + 1;
      }
    });
    
    return Object.keys(frequency).reduce((a, b) => 
      frequency[a] > frequency[b] ? a : b
    );
  };

  const getShotIcon = (shotType: string): string => {
    const icons: { [key: string]: string } = {
      'Cover Drive': '🏏',
      'Pull Shot': '💪',
      'Cut Shot': '⚡',
      'Forward Defense': '🛡️',
      'Defensive': '🛡️',
      'Unknown': '❓'
    };
    return icons[shotType] || '🏏';
  };

  if (loading) {
    return (
      <div className="min-h-screen bg-gray-50">
        <ResponsiveContainer className="py-8">
          <div className="animate-pulse">
            <div className="h-8 bg-gray-200 rounded w-48 mb-4"></div>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              {[1, 2, 3, 4].map(i => (
                <div key={i} className="bg-gray-200 h-48 rounded-xl"></div>
              ))}
            </div>
          </div>
        </ResponsiveContainer>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gray-50">
      <ResponsiveContainer className="py-8">
        {/* Header */}
        <div className="mb-8">
          <h1 className="text-2xl lg:text-3xl font-bold text-gray-900 mb-2">
            Player Profile
          </h1>
          <p className="text-gray-600 text-sm lg:text-base">
            Your cricket analysis summary and performance insights
          </p>
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
          {/* Player Details */}
          <div className="bg-white rounded-xl shadow-sm p-6">
            <h2 className="text-lg font-semibold mb-4 flex items-center">
              <span className="mr-2">👤</span>
              Player Details
            </h2>
            {user ? (
              <div className="space-y-3">
                <div className="flex justify-between">
                  <span className="text-gray-600">Name:</span>
                  <span className="font-medium">
                    {user.firstName} {user.lastName}
                  </span>
                </div>
                <div className="flex justify-between">
                  <span className="text-gray-600">Username:</span>
                  <span className="font-medium">{user.username}</span>
                </div>
                <div className="flex justify-between">
                  <span className="text-gray-600">Email:</span>
                  <span className="font-medium text-sm">{user.email}</span>
                </div>
                <div className="flex justify-between">
                  <span className="text-gray-600">Role:</span>
                  <span className="font-medium capitalize">{user.role}</span>
                </div>
                {user.cricketProfile && (
                  <>
                    <div className="flex justify-between">
                      <span className="text-gray-600">Position:</span>
                      <span className="font-medium">
                        {user.cricketProfile.position || 'Not specified'}
                      </span>
                    </div>
                    <div className="flex justify-between">
                      <span className="text-gray-600">Batting Style:</span>
                      <span className="font-medium">
                        {user.cricketProfile.battingStyle || 'Not specified'}
                      </span>
                    </div>
                  </>
                )}
              </div>
            ) : (
              <p className="text-gray-500">No user details available</p>
            )}
          </div>

          {/* Performance Summary */}
          <div className="bg-white rounded-xl shadow-sm p-6">
            <h2 className="text-lg font-semibold mb-4 flex items-center">
              <span className="mr-2">📊</span>
              Performance Summary
            </h2>
            {stats ? (
              <div className="space-y-3">
                <div className="flex justify-between">
                  <span className="text-gray-600">Total Analyses:</span>
                  <span className="font-bold text-cricket-primary">
                    {stats.totalAnalyses}
                  </span>
                </div>
                <div className="flex justify-between">
                  <span className="text-gray-600">Average Score:</span>
                  <span className="font-bold text-blue-600">
                    {stats.averageScore}/100
                  </span>
                </div>
                <div className="flex justify-between">
                  <span className="text-gray-600">Best Score:</span>
                  <span className="font-bold text-green-600">
                    {stats.bestScore}/100
                  </span>
                </div>
                <div className="flex justify-between">
                  <span className="text-gray-600">This Month:</span>
                  <span className="font-bold">
                    {stats.monthlyProgress.thisMonth}/100
                  </span>
                </div>
                <div className="flex justify-between">
                  <span className="text-gray-600">Improvement:</span>
                  <span className={`font-bold ${
                    stats.monthlyProgress.improvement >= 0 
                      ? 'text-green-600' 
                      : 'text-red-600'
                  }`}>
                    {stats.monthlyProgress.improvement > 0 ? '+' : ''}
                    {stats.monthlyProgress.improvement} points
                  </span>
                </div>
              </div>
            ) : (
              <p className="text-gray-500">No performance data available</p>
            )}
          </div>

          {/* Feedback Summary */}
          <div className="bg-white rounded-xl shadow-sm p-6">
            <h2 className="text-lg font-semibold mb-4 flex items-center">
              <span className="mr-2">💬</span>
              Feedback Summary
            </h2>
            {stats ? (
              <div className="space-y-3">
                <div className="flex justify-between">
                  <span className="text-gray-600">Total Feedbacks:</span>
                  <span className="font-bold">
                    {stats.recentFeedback.totalFeedbacks}
                  </span>
                </div>
                <div>
                  <span className="text-gray-600 block mb-1">Most Common Issue:</span>
                  <span className="text-sm bg-red-100 text-red-800 px-2 py-1 rounded">
                    {stats.recentFeedback.mostCommonImprovement}
                  </span>
                </div>
                <div>
                  <span className="text-gray-600 block mb-1">Strongest Aspect:</span>
                  <span className="text-sm bg-green-100 text-green-800 px-2 py-1 rounded">
                    {stats.recentFeedback.strongestAspect}
                  </span>
                </div>
              </div>
            ) : (
              <p className="text-gray-500">No feedback data available</p>
            )}
          </div>
        </div>

        {/* Shot Statistics */}
        <div className="mt-8">
          <h2 className="text-xl font-semibold mb-6 flex items-center">
            <span className="mr-2">🏏</span>
            Shot Class Statistics
          </h2>
          
          {stats && Object.keys(stats.shotStatistics).length > 0 ? (
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
              {Object.entries(stats.shotStatistics).map(([shotType, data]) => (
                <div key={shotType} className="bg-white rounded-xl shadow-sm p-6">
                  <div className="flex items-center mb-4">
                    <span className="text-2xl mr-3">{getShotIcon(shotType)}</span>
                    <div>
                      <h3 className="font-semibold">{shotType}</h3>
                      <p className="text-sm text-gray-600">{data.count} attempts</p>
                    </div>
                  </div>
                  
                  <div className="space-y-2">
                    <div className="flex justify-between">
                      <span className="text-sm text-gray-600">Average Score:</span>
                      <span className="font-medium">{data.averageScore}/100</span>
                    </div>
                    <div className="flex justify-between">
                      <span className="text-sm text-gray-600">Best Score:</span>
                      <span className="font-medium text-green-600">{data.bestScore}/100</span>
                    </div>
                    <div className="flex justify-between">
                      <span className="text-sm text-gray-600">Last Played:</span>
                      <span className="text-sm">
                        {new Date(data.lastPlayed).toLocaleDateString()}
                      </span>
                    </div>
                  </div>

                  {/* Progress Bar */}
                  <div className="mt-4">
                    <div className="w-full bg-gray-200 rounded-full h-2">
                      <div 
                        className="bg-cricket-primary h-2 rounded-full" 
                        style={{ width: `${Math.min(data.averageScore, 100)}%` }}
                      />
                    </div>
                  </div>
                </div>
              ))}
            </div>
          ) : (
            <div className="bg-white rounded-xl shadow-sm p-8 text-center">
              <span className="text-4xl mb-4 block">🏏</span>
              <p className="text-gray-500 mb-2">No shot statistics available</p>
              <p className="text-sm text-gray-400">
                Upload some batting images to see your shot analysis!
              </p>
            </div>
          )}
        </div>
      </ResponsiveContainer>
    </div>
  );
};

export default EnhancedProfile;