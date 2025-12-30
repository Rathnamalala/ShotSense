import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { AnalysisService } from '../services/analysis';
import { DashboardService, DashboardStats, RecentActivity, UserGoal } from '../services/dashboard';
import { UserService, UserProfile, UserSettings } from '../services/user';
import { AuthService } from '../services/auth';
import { CricketAnalysis, ProgressMetrics, LoginCredentials, RegisterData } from '../types';
import toast from 'react-hot-toast';

// Query Keys
export const queryKeys = {
  // Auth
  currentUser: ['auth', 'currentUser'],
  
  // Dashboard
  dashboardStats: ['dashboard', 'stats'],
  recentAnalyses: (limit?: number) => ['dashboard', 'recentAnalyses', limit],
  progressData: (timeRange?: string) => ['dashboard', 'progress', timeRange],
  userGoals: ['dashboard', 'goals'],
  dailyTip: ['dashboard', 'dailyTip'],
  
  // Analysis
  analysis: (id: string) => ['analysis', id],
  analysisHistory: (params?: any) => ['analysis', 'history', params],
  analysisStats: ['analysis', 'stats'],
  analysisInsights: (id: string) => ['analysis', id, 'insights'],
  
  // User
  userProfile: ['user', 'profile'],
  userSettings: ['user', 'settings'],
  userStats: ['user', 'stats'],
  userAchievements: ['user', 'achievements'],
};

// Dashboard Hooks
export const useDashboardStats = () => {
  return useQuery({
    queryKey: queryKeys.dashboardStats,
    queryFn: DashboardService.getDashboardStats,
    staleTime: 5 * 60 * 1000, // 5 minutes
  });
};

export const useRecentAnalyses = (limit = 5) => {
  return useQuery({
    queryKey: queryKeys.recentAnalyses(limit),
    queryFn: () => DashboardService.getRecentAnalyses(limit),
    staleTime: 2 * 60 * 1000, // 2 minutes
  });
};

export const useProgressData = (timeRange: '7d' | '30d' | '90d' | '1y' = '30d') => {
  return useQuery({
    queryKey: queryKeys.progressData(timeRange),
    queryFn: () => DashboardService.getProgressData(timeRange),
    staleTime: 10 * 60 * 1000, // 10 minutes
  });
};

export const useUserGoals = () => {
  return useQuery({
    queryKey: queryKeys.userGoals,
    queryFn: DashboardService.getUserGoals,
    staleTime: 5 * 60 * 1000,
  });
};

export const useDailyTip = () => {
  return useQuery({
    queryKey: queryKeys.dailyTip,
    queryFn: DashboardService.getDailyTip,
    staleTime: 24 * 60 * 60 * 1000, // 24 hours
  });
};

// Analysis Hooks
export const useAnalysis = (analysisId: string) => {
  return useQuery({
    queryKey: queryKeys.analysis(analysisId),
    queryFn: () => AnalysisService.getAnalysis(analysisId),
    enabled: !!analysisId,
  });
};

export const useAnalysisHistory = (params?: any) => {
  return useQuery({
    queryKey: queryKeys.analysisHistory(params),
    queryFn: () => AnalysisService.getAnalysisHistory(params?.pagination, params?.sort, params?.filter),
    staleTime: 5 * 60 * 1000,
  });
};

export const useAnalysisStats = () => {
  return useQuery({
    queryKey: queryKeys.analysisStats,
    queryFn: AnalysisService.getAnalysisStats,
    staleTime: 10 * 60 * 1000,
  });
};

export const useAnalysisInsights = (analysisId: string) => {
  return useQuery({
    queryKey: queryKeys.analysisInsights(analysisId),
    queryFn: () => AnalysisService.getAnalysisInsights(analysisId),
    enabled: !!analysisId,
    staleTime: 30 * 60 * 1000, // 30 minutes
  });
};

// User Hooks
export const useUserProfile = () => {
  return useQuery({
    queryKey: queryKeys.userProfile,
    queryFn: UserService.getProfile,
    staleTime: 10 * 60 * 1000,
  });
};

export const useUserSettings = () => {
  return useQuery({
    queryKey: queryKeys.userSettings,
    queryFn: UserService.getSettings,
    staleTime: 30 * 60 * 1000,
  });
};

export const useUserStats = () => {
  return useQuery({
    queryKey: queryKeys.userStats,
    queryFn: UserService.getUserStats,
    staleTime: 15 * 60 * 1000,
  });
};

// Mutation Hooks
export const useUploadAndAnalyze = () => {
  const queryClient = useQueryClient();
  
  return useMutation({
    mutationFn: ({ file, metadata }: { file: File; metadata?: any }) =>
      AnalysisService.uploadImage(file, metadata),
    onSuccess: () => {
      // Invalidate related queries
      queryClient.invalidateQueries({ queryKey: queryKeys.dashboardStats });
      queryClient.invalidateQueries({ queryKey: queryKeys.recentAnalyses() });
      queryClient.invalidateQueries({ queryKey: queryKeys.analysisHistory() });
      toast.success('Analysis completed successfully!');
    },
    onError: (error: any) => {
      toast.error(error.message || 'Analysis failed');
    },
  });
};

export const useDeleteAnalysis = () => {
  const queryClient = useQueryClient();
  
  return useMutation({
    mutationFn: (analysisId: string) => AnalysisService.deleteAnalysis(analysisId),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: queryKeys.dashboardStats });
      queryClient.invalidateQueries({ queryKey: queryKeys.recentAnalyses() });
      queryClient.invalidateQueries({ queryKey: queryKeys.analysisHistory() });
      toast.success('Analysis deleted successfully');
    },
    onError: (error: any) => {
      toast.error(error.message || 'Failed to delete analysis');
    },
  });
};

export const useUpdateProfile = () => {
  const queryClient = useQueryClient();
  
  return useMutation({
    mutationFn: (updates: Partial<UserProfile>) => UserService.updateProfile(updates),
    onSuccess: (data) => {
      queryClient.setQueryData(queryKeys.userProfile, data);
      toast.success('Profile updated successfully');
    },
    onError: (error: any) => {
      toast.error(error.message || 'Failed to update profile');
    },
  });
};

export const useUpdateSettings = () => {
  const queryClient = useQueryClient();
  
  return useMutation({
    mutationFn: (settings: Partial<UserSettings>) => UserService.updateSettings(settings),
    onSuccess: (data) => {
      queryClient.setQueryData(queryKeys.userSettings, data);
      toast.success('Settings updated successfully');
    },
    onError: (error: any) => {
      toast.error(error.message || 'Failed to update settings');
    },
  });
};

export const useCreateGoal = () => {
  const queryClient = useQueryClient();
  
  return useMutation({
    mutationFn: (goal: Omit<UserGoal, 'id' | 'progress' | 'currentValue' | 'isCompleted' | 'createdAt'>) =>
      DashboardService.createGoal(goal),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: queryKeys.userGoals });
      toast.success('Goal created successfully');
    },
    onError: (error: any) => {
      toast.error(error.message || 'Failed to create goal');
    },
  });
};

export const useUpdateGoal = () => {
  const queryClient = useQueryClient();
  
  return useMutation({
    mutationFn: ({ goalId, updates }: { goalId: string; updates: Partial<UserGoal> }) =>
      DashboardService.updateGoal(goalId, updates),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: queryKeys.userGoals });
      toast.success('Goal updated successfully');
    },
    onError: (error: any) => {
      toast.error(error.message || 'Failed to update goal');
    },
  });
};

export const useDeleteGoal = () => {
  const queryClient = useQueryClient();
  
  return useMutation({
    mutationFn: (goalId: string) => DashboardService.deleteGoal(goalId),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: queryKeys.userGoals });
      toast.success('Goal deleted successfully');
    },
    onError: (error: any) => {
      toast.error(error.message || 'Failed to delete goal');
    },
  });
};

export const useLogin = () => {
  const queryClient = useQueryClient();
  
  return useMutation({
    mutationFn: (credentials: LoginCredentials) => AuthService.login(credentials),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: queryKeys.currentUser });
      toast.success('Login successful!');
    },
    onError: (error: any) => {
      toast.error(error.message || 'Login failed');
    },
  });
};

export const useRegister = () => {
  return useMutation({
    mutationFn: (userData: RegisterData) => AuthService.register(userData),
    onSuccess: () => {
      toast.success('Registration successful! Please check your email to verify your account.');
    },
    onError: (error: any) => {
      toast.error(error.message || 'Registration failed');
    },
  });
};

export const useLogout = () => {
  const queryClient = useQueryClient();
  
  return useMutation({
    mutationFn: () => AuthService.logout(),
    onSuccess: () => {
      queryClient.clear();
      toast.success('Logged out successfully');
    },
  });
};

// Custom hook for optimistic updates
export const useOptimisticUpdate = () => {
  const queryClient = useQueryClient();
  
  const updateOptimistically = <T>(
    queryKey: any[],
    updater: (oldData: T) => T,
    onError?: () => void
  ) => {
    const previousData = queryClient.getQueryData<T>(queryKey);
    
    if (previousData) {
      queryClient.setQueryData(queryKey, updater(previousData));
    }
    
    return () => {
      if (previousData) {
        queryClient.setQueryData(queryKey, previousData);
        onError?.();
      }
    };
  };
  
  return { updateOptimistically };
};

// Hook for prefetching related data
export const usePrefetchRelated = () => {
  const queryClient = useQueryClient();
  
  const prefetchAnalysisDetails = (analysisId: string) => {
    queryClient.prefetchQuery({
      queryKey: queryKeys.analysis(analysisId),
      queryFn: () => AnalysisService.getAnalysis(analysisId),
      staleTime: 10 * 60 * 1000,
    });
    
    queryClient.prefetchQuery({
      queryKey: queryKeys.analysisInsights(analysisId),
      queryFn: () => AnalysisService.getAnalysisInsights(analysisId),
      staleTime: 30 * 60 * 1000,
    });
  };
  
  return { prefetchAnalysisDetails };
};