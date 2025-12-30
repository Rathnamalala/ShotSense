import React, { useEffect, useState } from 'react';
import { ResponsiveContainer } from '../../components/Layout';
import { useAuthStore } from '../../stores/auth';
import { apiClient } from '../../services/api';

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

const UserFriendlyProfile: React.FC = () => {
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
      const response = await apiClient.get(`/api/analysis/user/${user?.id}`);
      const userAnalyses = response.data.analyses || [];
      setAnalyses(userAnalyses);
    } catch (error) {
      console.error('Failed to fetch user data:', error);
    } finally {
      setLoading(false);
    }
  };

  const getStats = () => {
    const completed = analyses.filter(a => a.status === 'completed');
    const scores = completed.map(a => a.overall_score).filter(s => s && s > 0);
    
    return {
      total: analyses.length,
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
      .slice(0, 4); // Top 4 shots
  };

  const getShotIcon = (shotType: string): string => {
    const icons: { [key: string]: string } = {
      'Cover Drive': '🏏',
      'Pull Shot': '💪',
      'Cut Shot': '⚡',
      'Forward Defense': '🛡️',
      'Defensive': '🛡️',
    };
    return icons[shotType] || '🏏';
  };

  const getScoreColor = (score: number): string => {
    if (score >= 85) return 'text-green-600';
    if (score >= 70) return 'text-blue-600';
    if (score >= 50) return 'text-yellow-600';
    return 'text-red-600';
  };

  const getScoreLabel = (score: number): string => {
    if (score >= 85) return 'Excellent';
    if (score >= 70) return 'Good';
    if (score >= 50) return 'Fair';
    return 'Needs Work';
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
        {/* Header */}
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

        {/* Quick Stats Cards */}
        <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-8">
          <div className="bg-white rounded-xl p-4 text-center shadow-sm">
            <div className="text-2xl font-bold text-cricket-primary">{stats.total}</div>
            <div className="text-sm text-gray-600">Total Sessions</div>
          </div>
          
          <div className="bg-white rounded-xl p-4 text-center shadow-sm">
            <div className="text-2xl font-bold text-green-600">{stats.completed}</div>
            <div className="text-sm text-gray-600">Analyzed</div>
          </div>
          
          <div className="bg-white rounded-xl p-4 text-center shadow-sm">
            <div className={`text-2xl font-bold ${getScoreColor(stats.avgScore)}`}>
              {stats.avgScore}/100
            </div>
            <div className="text-sm text-gray-600">Average Score</div>
          </div>
          
          <div className="bg-white rounded-xl p-4 text-center shadow-sm">
            <div className="text-2xl font-bold text-green-600">{stats.bestScore}/100</div>
            <div className="text-sm text-gray-600">Personal Best</div>
          </div>
        </div>

        {/* Performance Overview */}
        {stats.avgScore > 0 && (
          <div className="bg-white rounded-xl p-6 mb-8 shadow-sm">
            <h2 className="text-xl font-semibold mb-4 text-center">Your Performance Level</h2>
            
            <div className="max-w-md mx-auto">
              {/* Score Circle */}
              <div className="relative w-32 h-32 mx-auto mb-4">
                <svg className="w-32 h-32 transform -rotate-90" viewBox="0 0 100 100">
                  <circle
                    cx="50"
                    cy="50"
                    r="40"
                    stroke="#e5e7eb"
                    strokeWidth="8"
                    fill="none"
                  />
                  <circle
                    cx="50"
                    cy="50"
                    r="40"
                    stroke="#059669"
                    strokeWidth="8"
                    fill="none"
                    strokeDasharray={`${2.51 * stats.avgScore}, 251`}
                    strokeLinecap="round"
                  />
                </svg>
                <div className="absolute inset-0 flex items-center justify-center">
                  <div className="text-center">
                    <div className="text-2xl font-bold text-gray-900">{stats.avgScore}</div>
                    <div className="text-xs text-gray-500">out of 100</div>
                  </div>
                </div>
              </div>
              
              <div className="text-center">
                <div className={`text-lg font-semibold ${getScoreColor(stats.avgScore)} mb-2`}>
                  {getScoreLabel(stats.avgScore)} Player
                </div>
                <p className="text-gray-600 text-sm">
                  {stats.avgScore >= 85 && "Outstanding technique! Keep it up!"}
                  {stats.avgScore >= 70 && stats.avgScore < 85 && "Good progress! You're improving well."}
                  {stats.avgScore >= 50 && stats.avgScore < 70 && "Nice work! Focus on consistency."}
                  {stats.avgScore < 50 && "Keep practicing! Every session helps you improve."}
                </p>
              </div>
            </div>
          </div>
        )}

        {/* Favorite Shots */}
        {topShots.length > 0 && (
          <div className="bg-white rounded-xl p-6 shadow-sm">
            <h2 className="text-xl font-semibold mb-6 text-center">Your Favorite Shots</h2>
            
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
              {topShots.map(([shotType, count], index) => (
                <div key={shotType} className="text-center">
                  <div className="w-16 h-16 bg-cricket-primary-light rounded-full mx-auto mb-3 flex items-center justify-center">
                    <span className="text-2xl">{getShotIcon(shotType)}</span>
                  </div>
                  <h3 className="font-medium text-gray-900 mb-1">{shotType}</h3>
                  <p className="text-cricket-primary font-semibold">{count} times</p>
                  {index === 0 && (
                    <div className="inline-block bg-yellow-100 text-yellow-800 text-xs px-2 py-1 rounded-full mt-2">
                      Most Practiced 🏆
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
            <div className="text-6xl mb-4">🏏</div>
            <h2 className="text-2xl font-semibold text-gray-900 mb-4">
              Ready to Start Your Cricket Journey?
            </h2>
            <p className="text-gray-600 mb-6 max-w-md mx-auto">
              Upload your first batting image to get personalized feedback and track your progress!
            </p>
            <button className="bg-cricket-primary text-white px-6 py-3 rounded-lg font-medium hover:bg-cricket-primary-dark transition-colors">
              Upload Your First Shot 📸
            </button>
          </div>
        )}
      </ResponsiveContainer>
    </div>
  );
};

export default UserFriendlyProfile;