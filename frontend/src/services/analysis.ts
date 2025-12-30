import { apiClient } from './api';
import {
  CricketAnalysis,
  AnalysisHistory,
  ImageUploadData,
  UploadResponse,
  ApiResponse,
  ProgressMetrics,
  PaginationConfig,
  SortConfig,
  FilterConfig
} from '../types';

export class AnalysisService {
  // Image upload and analysis
  static async uploadImage(
    file: File,
    metadata?: ImageUploadData,
    onUploadProgress?: (progress: number) => void
  ): Promise<UploadResponse> {
    const additionalData: Record<string, any> = {};
    
    if (metadata) {
      if (metadata.title) additionalData.title = metadata.title;
      if (metadata.description) additionalData.description = metadata.description;
      if (metadata.tags && metadata.tags.length > 0) {
        additionalData.tags = metadata.tags;
      }
    }

    const response = await apiClient.uploadFile(
      '/api/analysis/upload',
      file,
      additionalData,
      onUploadProgress
    );

    if (!response.data.success) {
      throw new Error(response.data.message || 'Upload failed');
    }

    // Transform backend response to expected format
    return {
      success: true,
      analysisId: response.data.analysis_id,
      message: response.data.message,
      status: response.data.status || 'processing',
      analysis: response.data.analysis
    };
  }

  // Get specific analysis result
  static async getAnalysis(analysisId: string): Promise<CricketAnalysis> {
    const response = await apiClient.get(`/api/analysis/${analysisId}`);
    
    if (!response.data.success) {
      throw new Error(response.data.message || 'Analysis not found');
    }
    
    return response.data.analysis;
  }

  // Get analysis history with pagination and filtering
  static async getAnalysisHistory(
    pagination: PaginationConfig = { page: 1, limit: 50, total: 0 },
    sort?: SortConfig,
    filter?: FilterConfig
  ): Promise<AnalysisHistory> {
    try {
      // First get current user to get user ID
      const userResponse = await apiClient.get('/api/auth/me');
      if (!userResponse.data.success) {
        throw new Error('User not authenticated');
      }
      
      const userId = userResponse.data.user.id;
      
      // Convert page-based pagination to skip-based for backend
      const skip = (pagination.page - 1) * pagination.limit;
      
      const params: Record<string, any> = {
        skip,
        limit: pagination.limit,
      };

      if (sort) {
        params.sort_by = sort.field;
        params.order = sort.order;
      }

      if (filter) {
        if (filter.shotType && filter.shotType.length > 0) {
          params.shot_type = filter.shotType.join(',');
        }
        if (filter.scoreRange) {
          params.min_score = filter.scoreRange[0];
          params.max_score = filter.scoreRange[1];
        }
        if (filter.dateRange) {
          params.start_date = filter.dateRange[0];
          params.end_date = filter.dateRange[1];
        }
        if (filter.technique && filter.technique.length > 0) {
          params.technique = filter.technique.join(',');
        }
      }

      // Use the correct backend endpoint
      const response = await apiClient.get(`/api/analysis/user/${userId}`, { params });
      
      if (!response.data.success) {
        throw new Error(response.data.message || 'Failed to get analysis history');
      }
      
      // Transform backend response to expected frontend format
      const analyses = response.data.analyses || [];
      console.log('AnalysisService: Raw backend response:', response.data);
      console.log('AnalysisService: Extracted analyses:', analyses);
      
      return {
        analyses: analyses,
        total: response.data.total || analyses.length,
        page: pagination.page,
        limit: pagination.limit,
        hasMore: analyses.length === pagination.limit
      };
    } catch (error: any) {
      console.error('Failed to get analysis history:', error);
      throw error;
    }
  }

  // Delete analysis
  static async deleteAnalysis(analysisId: string): Promise<void> {
    await apiClient.delete(`/api/analysis/${analysisId}`);
  }

  // Update analysis metadata
  static async updateAnalysis(
    analysisId: string,
    updates: Partial<Pick<CricketAnalysis, 'title' | 'description'>>
  ): Promise<CricketAnalysis> {
    const response = await apiClient.put<{ analysis: CricketAnalysis }>(
      `/api/analysis/${analysisId}`,
      updates
    );
    return response.data.analysis;
  }

  // Get user progress metrics
  static async getProgressMetrics(timeRange: '7d' | '30d' | '90d' | '1y' = '30d'): Promise<ProgressMetrics> {
    const response = await apiClient.get<{ metrics: ProgressMetrics }>('/api/analytics/progress', {
      params: { timeRange }
    });
    return response.data.metrics;
  }

  // Get analysis statistics
  static async getAnalysisStats(): Promise<{
    totalAnalyses: number;
    thisWeek: number;
    averageScore: number;
    improvementRate: number;
    favoriteShots: Array<{ shot: string; count: number; avgScore: number }>;
    recentActivity: Array<{ date: string; count: number; avgScore: number }>;
  }> {
    const response = await apiClient.get('/api/analytics/stats');
    return response.data;
  }

  // Compare analyses
  static async compareAnalyses(analysisIds: string[]): Promise<{
    analyses: CricketAnalysis[];
    comparison: {
      improvements: string[];
      regressions: string[];
      maintained: string[];
      overallTrend: 'improving' | 'declining' | 'stable';
      scoreComparison: Array<{
        metric: string;
        values: number[];
        trend: 'up' | 'down' | 'stable';
      }>;
    };
  }> {
    const response = await apiClient.post('/api/analytics/compare', { analysisIds });
    return response.data;
  }

  // Export analysis data
  static async exportAnalysis(
    analysisId: string,
    format: 'pdf' | 'json' | 'csv' = 'pdf'
  ): Promise<Blob> {
    const response = await apiClient.get(`/api/analysis/${analysisId}/export`, {
      params: { format },
      responseType: 'blob',
    });
    return response.data;
  }

  // Export multiple analyses
  static async exportMultipleAnalyses(
    analysisIds: string[],
    format: 'pdf' | 'json' | 'csv' = 'pdf'
  ): Promise<Blob> {
    const response = await apiClient.post('/api/analysis/export-multiple', 
      { analysisIds, format },
      { responseType: 'blob' }
    );
    return response.data;
  }

  // Share analysis
  static async shareAnalysis(analysisId: string, options: {
    shareWithCoach?: boolean;
    sharePublicly?: boolean;
    shareWithTeam?: boolean;
    expiresIn?: number; // hours
    allowComments?: boolean;
  }): Promise<{ shareUrl: string; shareId: string }> {
    const response = await apiClient.post(`/api/analysis/${analysisId}/share`, options);
    return response.data;
  }

  // Get shared analysis (public access)
  static async getSharedAnalysis(shareId: string): Promise<{
    analysis: Omit<CricketAnalysis, 'userId'>;
    sharedBy: string;
    sharedAt: string;
    allowComments: boolean;
  }> {
    const response = await apiClient.get(`/api/analysis/shared/${shareId}`);
    return response.data;
  }

  // Add feedback to analysis
  static async addFeedback(analysisId: string, feedback: {
    rating?: number; // 1-5
    comment?: string;
    helpful?: boolean;
    category?: 'accuracy' | 'usefulness' | 'suggestions';
  }): Promise<ApiResponse> {
    const response = await apiClient.post<ApiResponse>(`/api/analysis/${analysisId}/feedback`, feedback);
    return response.data;
  }

  // Get analysis insights
  static async getAnalysisInsights(analysisId: string): Promise<{
    recommendations: Array<{
      type: 'technique' | 'practice' | 'equipment';
      title: string;
      description: string;
      priority: 'high' | 'medium' | 'low';
      difficulty: 'easy' | 'medium' | 'hard';
      estimatedTime: string;
    }>;
    similarAnalyses: Array<{
      id: string;
      title: string;
      similarity: number;
      improvements: string[];
    }>;
    progressPrediction: {
      nextMilestone: string;
      estimatedTimeToImprove: string;
      focusAreas: string[];
    };
  }> {
    const response = await apiClient.get(`/api/analysis/${analysisId}/insights`);
    return response.data;
  }

  // Batch operations
  static async bulkDeleteAnalyses(analysisIds: string[]): Promise<ApiResponse> {
    const response = await apiClient.post<ApiResponse>('/api/analysis/bulk-delete', { analysisIds });
    return response.data;
  }

  static async bulkUpdateAnalyses(
    analysisIds: string[],
    updates: Partial<Pick<CricketAnalysis, 'title' | 'description'>>
  ): Promise<ApiResponse> {
    const response = await apiClient.post<ApiResponse>('/api/analysis/bulk-update', {
      analysisIds,
      updates
    });
    return response.data;
  }

  // Reprocess analysis (in case of improvements to AI model)
  static async reprocessAnalysis(analysisId: string): Promise<CricketAnalysis> {
    const response = await apiClient.post<{ analysis: CricketAnalysis }>(`/api/analysis/${analysisId}/reprocess`);
    return response.data.analysis;
  }

  // Get recent analyses for sidebar - using the correct backend endpoint
  static async getRecentAnalyses(limit: number = 5): Promise<CricketAnalysis[]> {
    try {
      // First get the current user to get user ID
      const userResponse = await apiClient.get('/api/auth/me');
      if (!userResponse.data.success) {
        throw new Error('User not authenticated');
      }
      
      const userId = userResponse.data.user.id;
      
      // Then get user analyses with the correct endpoint
      const analysesResponse = await apiClient.get(`/api/analysis/user/${userId}`, {
        params: { 
          limit, 
          status: 'completed',
          skip: 0 
        }
      });
      
      if (analysesResponse.data.success) {
        return analysesResponse.data.analyses || [];
      } else {
        throw new Error(analysesResponse.data.message || 'Failed to get analyses');
      }
    } catch (error: any) {
      console.error('Failed to load recent analyses:', error);
      // Return empty array instead of throwing to prevent sidebar from crashing
      return [];
    }
  }

  // Get user statistics for sidebar - using analytics dashboard
  static async getUserStats(): Promise<{
    totalAnalyses: number;
    averageScore: number | null;
    bestScore: number | null;
    improvementRate: number | null;
  }> {
    try {
      const userResponse = await apiClient.get('/api/auth/me');
      if (!userResponse.data.success) {
        throw new Error('User not authenticated');
      }
      
      const userId = userResponse.data.user.id;
      
      // Try to get user analytics summary
      const response = await apiClient.get(`/api/analytics/user/${userId}/summary`);
      
      if (response.data.success) {
        const stats = response.data.summary.quick_stats || {};
        return {
          totalAnalyses: stats.total_analyses || 0,
          averageScore: stats.avg_overall_score || null,
          bestScore: stats.best_overall_score || null,
          improvementRate: stats.improvement_rate || null
        };
      } else {
        // Fallback: get basic stats from user analyses
        const analysesResponse = await apiClient.get(`/api/analysis/user/${userId}`, {
          params: { limit: 100, skip: 0 }
        });
        
        if (analysesResponse.data.success) {
          const analyses = analysesResponse.data.analyses || [];
          return {
            totalAnalyses: analyses.length,
            averageScore: null,
            bestScore: null,
            improvementRate: null
          };
        }
      }
      
      // Return default stats if all fails
      return {
        totalAnalyses: 0,
        averageScore: null,
        bestScore: null,
        improvementRate: null
      };
    } catch (error: any) {
      console.error('Failed to load user stats:', error);
      // Return default stats instead of throwing
      return {
        totalAnalyses: 0,
        averageScore: null,
        bestScore: null,
        improvementRate: null
      };
    }
  }
}