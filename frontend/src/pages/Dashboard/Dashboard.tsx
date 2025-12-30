import { useState, useEffect } from 'react';
import { useAuthStore } from '../../stores/auth';
import { useImageAnalysisStore } from '../../stores/imageAnalysis';
import { ProgressChart, FilterableAnalysesList } from '../../components/Dashboard';
import { MobileHeader, ResponsiveContainer } from '../../components/Layout';
import { useResponsive } from '../../hooks/useResponsive';
import { CricketAnalysis } from '../../types';
import { AnalysisService } from '../../services/analysis';
import toast from 'react-hot-toast';

// REMOVED: All mock data - now using real backend data

// Helper functions for meaningful stats display
const getPerformanceLevel = (score: number): string => {
  if (score >= 90) return "Elite technique";
  if (score >= 80) return "Advanced";
  if (score >= 70) return "Good technique";
  if (score >= 60) return "Developing";
  return "Keep practicing";
};

const getImprovementMessage = (improvement: number, totalScores: number): string => {
  if (totalScores < 2) return "Need more data";
  if (improvement > 10) return "Excellent progress!";
  if (improvement > 5) return "Good improvement";
  if (improvement > 0) return "Slight progress";
  if (improvement === 0) return "Steady performance";
  if (improvement > -5) return "Minor decline";
  return "Focus on basics";
};

const getBestScoreMessage = (score: number): string => {
  if (score >= 95) return "Outstanding!";
  if (score >= 90) return "Excellent form";
  if (score >= 85) return "Very good";
  if (score >= 80) return "Good performance";
  if (score >= 70) return "Solid technique";
  return "Room for growth";
};

const Dashboard = () => {
  const { user } = useAuthStore();
  const { stats, loadRecentAnalyses, loadStats, lastDataUpdate } = useImageAnalysisStore();
  const [analyses, setAnalyses] = useState<CricketAnalysis[]>([]);
  const [progressData, setProgressData] = useState<any[]>([]);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    // Load real data from backend
    const loadDashboardData = async () => {
      if (!user) return;
      
      setIsLoading(true);
      
      try {
        // Load recent analyses
        await loadRecentAnalyses();
        
        // Load user statistics
        await loadStats();
        
        // Get user's analysis history for progress data
        const userAnalyses = await AnalysisService.getAnalysisHistory({ page: 1, limit: 1000, total: 0 }); // Remove limit to fetch all
        console.log('Dashboard: Loaded analyses from backend:', userAnalyses.analyses);
        console.log('Dashboard: Number of analyses:', userAnalyses.analyses.length);
        setAnalyses(userAnalyses.analyses);
        
        // Transform analyses to progress data
        const progressData = userAnalyses.analyses
          .filter(analysis => analysis.technique_scores || analysis.techniqueScores)
          .map(analysis => {
            // Handle both backend and frontend data structures
            const scores = analysis.technique_scores || analysis.techniqueScores;
            const overallScore = analysis.overall_score || 
              (scores ? Math.round(Object.values(scores).filter(v => typeof v === 'number').reduce((a: number, b: any) => a + b, 0) / 
              Object.values(scores).filter(v => typeof v === 'number').length) : 0);
              
            return {
              date: new Date(analysis.created_at || analysis.createdAt).toISOString().split('T')[0],
              overallScore,
              balance: scores?.balance_score || scores?.balance || 0,
              timing: scores?.timing_score || scores?.timing || 0,
              posture: scores?.posture_score || scores?.posture || 0,
              footwork: scores?.footwork_score || scores?.footwork || 0
            };
          })
          .sort((a, b) => a.date.localeCompare(b.date))
          .slice(-7); // Last 7 data points
        
        setProgressData(progressData);
        
      } catch (error: any) {
        console.error('Failed to load dashboard data:', error);
        toast.error('Failed to load dashboard data');
      } finally {
        setIsLoading(false);
      }
    };

    loadDashboardData();
  }, [user, loadRecentAnalyses, loadStats]);

  // Watch for data updates from completed analyses
  useEffect(() => {
    if (lastDataUpdate > 0 && !isLoading) {
      // Reload dashboard data when new analysis is completed
      const loadUpdatedData = async () => {
        try {
          const userAnalyses = await AnalysisService.getAnalysisHistory();
          setAnalyses(userAnalyses.analyses);
          
          // Update progress data
          const progressData = userAnalyses.analyses
            .filter(analysis => analysis.technique_scores || analysis.techniqueScores)
            .map(analysis => {
              const scores = analysis.technique_scores || analysis.techniqueScores;
              const overallScore = analysis.overall_score || 
                (scores ? Math.round(Object.values(scores).filter(v => typeof v === 'number').reduce((a: number, b: any) => a + b, 0) / 
                Object.values(scores).filter(v => typeof v === 'number').length) : 0);
                
              return {
                date: new Date(analysis.created_at || analysis.createdAt).toISOString().split('T')[0],
                overallScore,
                balance: scores?.balance_score || scores?.balance || 0,
                timing: scores?.timing_score || scores?.timing || 0,
                posture: scores?.posture_score || scores?.posture || 0,
                footwork: scores?.footwork_score || scores?.footwork || 0
              };
            })
            .sort((a, b) => a.date.localeCompare(b.date))
            .slice(-7);
          
          setProgressData(progressData);
        } catch (error) {
          console.error('Failed to load updated dashboard data:', error);
        }
      };
      
      loadUpdatedData();
    }
  }, [lastDataUpdate, isLoading]);

  // Calculate meaningful stats from real analyses data
  const totalAnalyses = isLoading ? null : analyses.length;
  
  // Calculate average score from analyses
  const analysesWithScores = analyses.filter(a => a.overall_score && a.overall_score > 0);
  const avgScore = analysesWithScores.length > 0 
    ? Math.round(analysesWithScores.reduce((sum, a) => sum + (a.overall_score || 0), 0) / analysesWithScores.length)
    : stats.averageScore || 0;
  
  // Calculate best score from analyses
  const bestScore = analysesWithScores.length > 0 
    ? Math.round(Math.max(...analysesWithScores.map(a => a.overall_score || 0)))
    : stats.bestScore || 0;
  
  // Calculate improvement from first vs recent analyses
  const improvement = analysesWithScores.length >= 2 
    ? (analysesWithScores[analysesWithScores.length - 1]?.overall_score || 0) - (analysesWithScores[0]?.overall_score || 0)
    : stats.improvementRate || 0;
  
  // Calculate this week's analyses count
  const oneWeekAgo = new Date();
  oneWeekAgo.setDate(oneWeekAgo.getDate() - 7);
  const thisWeekAnalyses = analyses.filter(a => 
    new Date(a.created_at || a.createdAt) > oneWeekAgo
  ).length;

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
                  Welcome back, {user?.firstName || 'Cricketer'}! 🏏
                </h1>
                <p className="mt-1 text-sm lg:text-base text-gray-600">
                  Track your batting technique progress and get personalized insights
                </p>
              </div>
              <div className="text-right">
                <span className="block font-semibold text-blue-700">{user?.firstName} {user?.lastName}</span>
                <span className="block text-xs text-gray-500">{user?.email}</span>
              </div>
            </div>
          </div>
        </ResponsiveContainer>
      </div>

      {/* Main Content */}
      <ResponsiveContainer className="py-4 lg:py-8">
        {/* Welcome Hero Section */}
        <div className="mb-8">
          <div className="relative rounded-2xl overflow-hidden shadow-2xl">
            <img src="/hero.jpg" alt="Cricket Hero" className="w-full h-72 lg:h-80 object-cover" />
            <div className="absolute inset-0 bg-gradient-to-br from-cricket-primary/60 via-green-700/50 to-blue-900/60">
              <div className="flex flex-col justify-center items-center h-full px-6 text-center">
                {/* Logo */}
                <div className="mb-4 lg:mb-6">
                  <img
                    src="/name.png"
                    alt="ShotSense Logo"
                    className="h-10 lg:h-100 object-contain mx-auto drop-shadow-2xl"
                  />
                </div>

                {/* Main Heading */}
                <h2 className="text-4xl lg:text-5xl font-extrabold text-white mb-3 lg:mb-4 drop-shadow-lg">
                  Welcome to{' '}
                  <span className="bg-gradient-to-r from-yellow-300 via-yellow-200 to-yellow-100 bg-clip-text text-transparent">
                    ShotSense
                  </span>
                  !
                </h2>

                {/* Subtitle */}
                <p className="text-lg lg:text-xl text-white/95 font-medium max-w-2xl leading-relaxed drop-shadow-md">
                  Track your cricket progress and master your technique with AI-powered analysis
                </p>
              </div>
            </div>
          </div>
        </div>

        {/* Main Grid */}
        <div className="grid grid-cols-1 lg:grid-cols-3 gap-6 lg:gap-8">
          {/* Left Column - Progress Chart */}
          <div className="lg:col-span-2 space-y-6 lg:space-y-8">
            {/* Progress Chart */}
            <ProgressChart 
              analyses={analyses} 
              isLoading={isLoading}
              key={`progress-${analyses.length}-${lastDataUpdate}`}
            />
          </div>

          {/* Right Column - Recent Analyses List */}
          <div className="space-y-6 lg:space-y-8">
            {/* Filterable Analyses List - prominently displayed in big window */}
            <div className="min-h-[600px]">
              <FilterableAnalysesList 
                analyses={analyses} 
                isLoading={isLoading}
                compact={false}
              />
            </div>

          </div>
        </div>
      </ResponsiveContainer>
    </div>
  );
};

export default Dashboard;