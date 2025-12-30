import { apiClient } from './api';
import { User } from '../types';

export interface UserProfile extends User {
  avatar?: string;
  bio?: string;
  location?: string;
  dateOfBirth?: string;
  phoneNumber?: string;
  cricketExperience?: 'beginner' | 'intermediate' | 'advanced' | 'professional';
  preferredHand?: 'left' | 'right';
  playingPosition?: 'batsman' | 'bowler' | 'all-rounder' | 'wicket-keeper';
  coachName?: string;
  teamName?: string;
  goals?: string[];
  preferences?: {
    emailNotifications: boolean;
    pushNotifications: boolean;
    weeklyReports: boolean;
    coachingTips: boolean;
    privacyLevel: 'public' | 'friends' | 'private';
  };
  stats?: {
    totalAnalyses: number;
    averageScore: number;
    joinedAt: string;
    lastActiveAt: string;
    streak: number;
  };
}

export interface UserSettings {
  notifications: {
    email: boolean;
    push: boolean;
    weeklyReports: boolean;
    analysisComplete: boolean;
    goalAchieved: boolean;
    coachingTips: boolean;
    newFeatures: boolean;
  };
  privacy: {
    profileVisibility: 'public' | 'friends' | 'private';
    analysisSharing: 'public' | 'friends' | 'private';
    allowDataCollection: boolean;
    showInLeaderboards: boolean;
  };
  preferences: {
    theme: 'light' | 'dark' | 'system';
    language: string;
    timezone: string;
    units: 'metric' | 'imperial';
    defaultAnalysisView: 'summary' | 'detailed';
    autoSaveAnalyses: boolean;
  };
}

export interface SecuritySettings {
  twoFactorEnabled: boolean;
  lastPasswordChange: string;
  activeSessions: Array<{
    id: string;
    device: string;
    location: string;
    lastActive: string;
    isCurrent: boolean;
  }>;
  loginHistory: Array<{
    timestamp: string;
    device: string;
    location: string;
    success: boolean;
    ipAddress: string;
  }>;
}

export class UserService {
  // Get current user profile
  static async getProfile(): Promise<UserProfile> {
    const response = await apiClient.get<{ user: UserProfile }>('/api/user/profile');
    return response.data.user;
  }

  // Update user profile
  static async updateProfile(updates: Partial<UserProfile>): Promise<UserProfile> {
    const response = await apiClient.put<{ user: UserProfile }>('/api/user/profile', updates);
    return response.data.user;
  }

  // Upload profile avatar
  static async uploadAvatar(file: File): Promise<{ avatarUrl: string }> {
    const response = await apiClient.uploadFile<{ avatarUrl: string }>(
      '/api/user/avatar',
      file
    );
    return response.data;
  }

  // Delete avatar
  static async deleteAvatar(): Promise<void> {
    await apiClient.delete('/api/user/avatar');
  }

  // Get user settings
  static async getSettings(): Promise<UserSettings> {
    const response = await apiClient.get<{ settings: UserSettings }>('/api/user/settings');
    return response.data.settings;
  }

  // Update user settings
  static async updateSettings(settings: Partial<UserSettings>): Promise<UserSettings> {
    const response = await apiClient.put<{ settings: UserSettings }>('/api/user/settings', settings);
    return response.data.settings;
  }

  // Change password
  static async changePassword(currentPassword: string, newPassword: string): Promise<void> {
    await apiClient.post('/api/user/change-password', {
      currentPassword,
      newPassword
    });
  }

  // Get security settings
  static async getSecuritySettings(): Promise<SecuritySettings> {
    const response = await apiClient.get<{ security: SecuritySettings }>('/api/user/security');
    return response.data.security;
  }

  // Enable/disable two-factor authentication
  static async updateTwoFactor(enabled: boolean, code?: string): Promise<{
    enabled: boolean;
    qrCode?: string;
    backupCodes?: string[];
  }> {
    const response = await apiClient.post('/api/user/two-factor', { enabled, code });
    return response.data;
  }

  // Revoke session
  static async revokeSession(sessionId: string): Promise<void> {
    await apiClient.delete(`/api/user/sessions/${sessionId}`);
  }

  // Revoke all other sessions
  static async revokeAllOtherSessions(): Promise<void> {
    await apiClient.post('/api/user/revoke-sessions');
  }

  // Delete account
  static async deleteAccount(password: string, reason?: string): Promise<void> {
    await apiClient.post('/api/user/delete-account', { password, reason });
  }

  // Export user data
  static async exportUserData(): Promise<Blob> {
    const response = await apiClient.get('/api/user/export-data', {
      responseType: 'blob'
    });
    return response.data;
  }

  // Get user achievements
  static async getAchievements(): Promise<{
    earned: Array<{
      id: string;
      title: string;
      description: string;
      icon: string;
      earnedAt: string;
      category: string;
    }>;
    progress: Array<{
      id: string;
      title: string;
      description: string;
      icon: string;
      progress: number;
      target: number;
      category: string;
    }>;
  }> {
    const response = await apiClient.get('/api/user/achievements');
    return response.data;
  }

  // Get user statistics
  static async getUserStats(): Promise<{
    totalAnalyses: number;
    averageScore: number;
    bestScore: number;
    improvement: number;
    streak: number;
    joinedDaysAgo: number;
    rank: number;
    percentile: number;
    favoriteShots: Array<{ shot: string; count: number; avgScore: number }>;
    monthlyProgress: Array<{ month: string; avgScore: number; count: number }>;
  }> {
    const response = await apiClient.get('/api/user/stats');
    return response.data;
  }

  // Send verification email
  static async sendVerificationEmail(): Promise<void> {
    await apiClient.post('/api/user/send-verification');
  }

  // Verify email
  static async verifyEmail(token: string): Promise<void> {
    await apiClient.post('/api/user/verify-email', { token });
  }

  // Update email
  static async updateEmail(newEmail: string, password: string): Promise<void> {
    await apiClient.post('/api/user/update-email', { newEmail, password });
  }

  // Get connected accounts (social logins)
  static async getConnectedAccounts(): Promise<Array<{
    provider: 'google' | 'facebook' | 'twitter' | 'apple';
    email: string;
    connectedAt: string;
    isVerified: boolean;
  }>> {
    const response = await apiClient.get('/api/user/connected-accounts');
    return response.data.accounts;
  }

  // Connect social account
  static async connectAccount(provider: string, code: string): Promise<void> {
    await apiClient.post('/api/user/connect-account', { provider, code });
  }

  // Disconnect social account
  static async disconnectAccount(provider: string): Promise<void> {
    await apiClient.delete(`/api/user/connected-accounts/${provider}`);
  }

  // Get user preferences for recommendations
  static async getRecommendationPreferences(): Promise<{
    focusAreas: string[];
    difficultyLevel: 'beginner' | 'intermediate' | 'advanced';
    practiceFrequency: 'daily' | 'weekly' | 'monthly';
    goalType: 'improvement' | 'maintenance' | 'mastery';
    preferredTips: string[];
  }> {
    const response = await apiClient.get('/api/user/recommendation-preferences');
    return response.data.preferences;
  }

  // Update recommendation preferences
  static async updateRecommendationPreferences(preferences: {
    focusAreas?: string[];
    difficultyLevel?: 'beginner' | 'intermediate' | 'advanced';
    practiceFrequency?: 'daily' | 'weekly' | 'monthly';
    goalType?: 'improvement' | 'maintenance' | 'mastery';
    preferredTips?: string[];
  }): Promise<void> {
    await apiClient.put('/api/user/recommendation-preferences', preferences);
  }
}