import { apiClient } from './api';
import { CricketAnalysis, ProgressMetrics } from '../types';

export interface DashboardStats {
  totalAnalyses: number;
  averageScore: number;
  improvement: number;
  bestScore: number;
  analysesThisWeek: number;
  streakDays: number;
  completedGoals: number;
  activeGoals: number;
}

export interface RecentActivity {
  analyses: CricketAnalysis[];
  totalCount: number;
}

export interface UserGoal {
  id: string;
  title: string;
  description: string;
  targetMetric: 'balance' | 'timing' | 'posture' | 'footwork' | 'overall';
  targetValue: number;
  currentValue: number;
  progress: number;
  deadline?: string;
  isCompleted: boolean;
  createdAt: string;
}

export interface CoachingTip {
  id: string;
  title: string;
  content: string;
  category: 'technique' | 'mental' | 'physical' | 'equipment';
  difficulty: 'beginner' | 'intermediate' | 'advanced';
  isPersonalized: boolean;
  basedOnAnalysis?: string;
  createdAt: string;
}

export class DashboardService {
  // Get dashboard overview stats
  static async getDashboardStats(): Promise<DashboardStats> {
    const response = await apiClient.get<{ stats: DashboardStats }>('/api/dashboard/stats');
    return response.data.stats;
  }

  // Get recent analyses for dashboard
  static async getRecentAnalyses(limit: number = 5): Promise<RecentActivity> {
    const response = await apiClient.get<RecentActivity>('/api/dashboard/recent-analyses', {
      params: { limit }
    });
    return response.data;
  }

  // Get progress data for charts
  static async getProgressData(
    timeRange: '7d' | '30d' | '90d' | '1y' = '30d',
    metrics: string[] = ['overall', 'balance', 'timing', 'posture', 'footwork']
  ): Promise<ProgressMetrics> {
    const response = await apiClient.get<{ metrics: ProgressMetrics }>('/api/dashboard/progress', {
      params: { 
        timeRange,
        metrics: metrics.join(',')
      }
    });
    return response.data.metrics;
  }

  // Get user goals
  static async getUserGoals(): Promise<UserGoal[]> {
    const response = await apiClient.get<{ goals: UserGoal[] }>('/api/dashboard/goals');
    return response.data.goals;
  }

  // Create new goal
  static async createGoal(goal: Omit<UserGoal, 'id' | 'progress' | 'currentValue' | 'isCompleted' | 'createdAt'>): Promise<UserGoal> {
    const response = await apiClient.post<{ goal: UserGoal }>('/api/dashboard/goals', goal);
    return response.data.goal;
  }

  // Update goal
  static async updateGoal(goalId: string, updates: Partial<UserGoal>): Promise<UserGoal> {
    const response = await apiClient.put<{ goal: UserGoal }>(`/api/dashboard/goals/${goalId}`, updates);
    return response.data.goal;
  }

  // Delete goal
  static async deleteGoal(goalId: string): Promise<void> {
    await apiClient.delete(`/api/dashboard/goals/${goalId}`);
  }

  // Mark goal as completed
  static async completeGoal(goalId: string): Promise<UserGoal> {
    const response = await apiClient.post<{ goal: UserGoal }>(`/api/dashboard/goals/${goalId}/complete`);
    return response.data.goal;
  }

  // Get coaching tips
  static async getCoachingTips(
    limit: number = 3,
    category?: string,
    difficulty?: string
  ): Promise<CoachingTip[]> {
    const params: Record<string, any> = { limit };
    if (category) params.category = category;
    if (difficulty) params.difficulty = difficulty;

    const response = await apiClient.get<{ tips: CoachingTip[] }>('/api/dashboard/coaching-tips', {
      params
    });
    return response.data.tips;
  }

  // Get daily tip
  static async getDailyTip(): Promise<CoachingTip> {
    const response = await apiClient.get<{ tip: CoachingTip }>('/api/dashboard/daily-tip');
    return response.data.tip;
  }

  // Mark tip as helpful
  static async markTipHelpful(tipId: string, helpful: boolean): Promise<void> {
    await apiClient.post(`/api/dashboard/coaching-tips/${tipId}/feedback`, { helpful });
  }

  // Get achievement data
  static async getAchievements(): Promise<{
    earned: Array<{
      id: string;
      title: string;
      description: string;
      icon: string;
      earnedAt: string;
      category: 'analysis' | 'improvement' | 'consistency' | 'milestone';
    }>;
    available: Array<{
      id: string;
      title: string;
      description: string;
      icon: string;
      progress: number;
      target: number;
      category: 'analysis' | 'improvement' | 'consistency' | 'milestone';
    }>;
  }> {
    const response = await apiClient.get('/api/dashboard/achievements');
    return response.data;
  }

  // Get user activity summary
  static async getActivitySummary(days: number = 30): Promise<{
    dailyActivity: Array<{
      date: string;
      analysisCount: number;
      avgScore: number;
      timeSpent: number; // minutes
    }>;
    weeklyTrends: {
      avgAnalysesPerWeek: number;
      avgScoreImprovement: number;
      mostActiveDay: string;
      consistencyScore: number;
    };
  }> {
    const response = await apiClient.get('/api/dashboard/activity-summary', {
      params: { days }
    });
    return response.data;
  }

  // Get technique focus recommendations
  static async getTechniqueFocus(): Promise<{
    primary: {
      technique: string;
      reason: string;
      currentScore: number;
      targetScore: number;
      exercises: string[];
    };
    secondary: Array<{
      technique: string;
      priority: number;
      currentScore: number;
      improvement: number;
    }>;
  }> {
    const response = await apiClient.get('/api/dashboard/technique-focus');
    return response.data;
  }

  // Export dashboard data
  static async exportDashboardData(format: 'pdf' | 'csv' | 'json' = 'pdf'): Promise<Blob> {
    const response = await apiClient.get('/api/dashboard/export', {
      params: { format },
      responseType: 'blob'
    });
    return response.data;
  }

  // Get performance comparison with peers (anonymized)
  static async getPeerComparison(): Promise<{
    userPercentile: number;
    averageScores: {
      balance: number;
      timing: number;
      posture: number;
      footwork: number;
      overall: number;
    };
    userScores: {
      balance: number;
      timing: number;
      posture: number;
      footwork: number;
      overall: number;
    };
    skillLevel: 'beginner' | 'intermediate' | 'advanced' | 'expert';
    improvementRate: number;
  }> {
    const response = await apiClient.get('/api/dashboard/peer-comparison');
    return response.data;
  }
}