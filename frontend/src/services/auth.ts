import { apiClient } from './api';
import { 
  LoginCredentials, 
  RegisterData, 
  AuthResponse, 
  User,
  ChangePasswordForm,
  ApiResponse
} from '../types';

export class AuthService {
  static async login(credentials: LoginCredentials): Promise<AuthResponse> {
    // Backend expects { email, password } and returns { success, message, user }
    const response = await apiClient.post('/api/auth/login', {
      email: credentials.email,
      password: credentials.password
    });
    
    if (!response.data.success) {
      throw new Error(response.data.message || 'Login failed');
    }
    
    // Transform backend response to frontend format
    const user = response.data.user;
    return {
      user: {
        id: user.id,
        email: user.email,
        username: user.username,
        firstName: user.first_name || '',
        lastName: user.last_name || '',
        role: user.role || 'user',
        createdAt: user.created_at,
        emailVerified: user.email_verified || false
      },
      tokens: {
        accessToken: user.access_token,
        refreshToken: user.refresh_token
      }
    };
  }

  static async register(userData: RegisterData): Promise<AuthResponse> {
    // Backend expects { email, password, username, first_name?, last_name? }
    const response = await apiClient.post('/api/auth/register', {
      email: userData.email,
      password: userData.password,
      username: userData.username,
      first_name: userData.firstName,
      last_name: userData.lastName
    });
    
    if (!response.data.success) {
      throw new Error(response.data.message || 'Registration failed');
    }
    
    // Transform backend response to frontend format
    const user = response.data.user;
    return {
      user: {
        id: user.id,
        email: user.email,
        username: user.username,
        firstName: user.first_name || '',
        lastName: user.last_name || '',
        role: user.role || 'user',
        createdAt: user.created_at,
        emailVerified: user.email_verified || false
      },
      tokens: {
        accessToken: user.access_token,
        refreshToken: user.refresh_token
      }
    };
  }

  static async logout(): Promise<void> {
    try {
      await apiClient.post('/api/auth/logout');
    } catch (error) {
      // Even if logout fails on server, we should clear local tokens
      console.error('Logout error:', error);
    }
  }

  static async refreshToken(): Promise<{ accessToken: string }> {
    const response = await apiClient.post('/api/auth/refresh');
    
    if (!response.data.success) {
      throw new Error(response.data.message || 'Token refresh failed');
    }
    
    return {
      accessToken: response.data.tokens.access_token
    };
  }

  static async getCurrentUser(): Promise<User> {
    const response = await apiClient.get('/api/auth/me');
    
    if (!response.data.success) {
      throw new Error(response.data.message || 'Failed to get user');
    }
    
    const user = response.data.user;
    return {
      id: user.id,
      email: user.email,
      username: user.username,
      firstName: user.first_name || '',
      lastName: user.last_name || '',
      role: user.role || 'user',
      createdAt: user.created_at,
      emailVerified: user.email_verified || false
    };
  }

  static async updateProfile(userData: Partial<User>): Promise<User> {
    const response = await apiClient.put<{ user: User }>('/api/auth/profile', userData);
    return response.data.user;
  }

  static async changePassword(data: ChangePasswordForm): Promise<ApiResponse> {
    const response = await apiClient.post<ApiResponse>('/api/auth/change-password', {
      currentPassword: data.currentPassword,
      newPassword: data.newPassword,
    });
    return response.data;
  }

  static async forgotPassword(email: string): Promise<ApiResponse> {
    const response = await apiClient.post<ApiResponse>('/api/auth/forgot-password', { email });
    return response.data;
  }

  static async resetPassword(token: string, newPassword: string): Promise<ApiResponse> {
    const response = await apiClient.post<ApiResponse>('/api/auth/reset-password', {
      token,
      newPassword,
    });
    return response.data;
  }

  static async verifyEmail(token: string): Promise<ApiResponse> {
    const response = await apiClient.post<ApiResponse>('/api/auth/verify-email', { token });
    return response.data;
  }

  static async resendVerificationEmail(): Promise<ApiResponse> {
    const response = await apiClient.post<ApiResponse>('/api/auth/resend-verification');
    return response.data;
  }

  // Token management helpers
  static setTokens(accessToken: string, refreshToken: string): void {
    localStorage.setItem(import.meta.env.VITE_JWT_STORAGE_KEY || 'cricket_access_token', accessToken);
    localStorage.setItem(import.meta.env.VITE_REFRESH_TOKEN_KEY || 'cricket_refresh_token', refreshToken);
  }

  static getAccessToken(): string | null {
    return localStorage.getItem(import.meta.env.VITE_JWT_STORAGE_KEY || 'cricket_access_token');
  }

  static getRefreshToken(): string | null {
    return localStorage.getItem(import.meta.env.VITE_REFRESH_TOKEN_KEY || 'cricket_refresh_token');
  }

  static clearTokens(): void {
    localStorage.removeItem(import.meta.env.VITE_JWT_STORAGE_KEY || 'cricket_access_token');
    localStorage.removeItem(import.meta.env.VITE_REFRESH_TOKEN_KEY || 'cricket_refresh_token');
  }

  static isTokenExpired(token: string): boolean {
    try {
      const payload = JSON.parse(atob(token.split('.')[1]));
      const currentTime = Date.now() / 1000;
      return payload.exp < currentTime;
    } catch (error) {
      return true;
    }
  }
}