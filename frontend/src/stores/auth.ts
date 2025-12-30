import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import { AuthService } from '../services/auth';
import { User, LoginCredentials, RegisterData, AuthState } from '../types';
import toast from 'react-hot-toast';

interface AuthStore extends AuthState {
  // Actions
  login: (credentials: LoginCredentials) => Promise<boolean>;
  register: (userData: RegisterData) => Promise<boolean>;
  logout: () => void;
  refreshToken: () => Promise<boolean>;
  updateUser: (user: Partial<User>) => void;
  setToken: (token: string) => void;
  setRefreshToken: (refreshToken: string) => void;
  clearError: () => void;
  checkAuth: () => Promise<void>;
}

export const useAuthStore = create<AuthStore>()(
  persist(
    (set, get) => ({
      // Initial state
      user: null,
      token: null,
      refreshToken: null,
      isAuthenticated: false,
      isLoading: false,

      // Actions
      login: async (credentials: LoginCredentials): Promise<boolean> => {
        set({ isLoading: true });
        
        try {
          const response = await AuthService.login(credentials);
          
          // AuthService.login now returns { user, tokens }
          if (response.user && response.tokens) {
            set({
              user: response.user,
              token: response.tokens.accessToken,
              refreshToken: response.tokens.refreshToken || null,
              isAuthenticated: true,
              isLoading: false,
            });

            // Store tokens in localStorage
            if (response.tokens.refreshToken) {
              AuthService.setTokens(response.tokens.accessToken, response.tokens.refreshToken);
            }

            toast.success('Login successful!');
            return true;
          } else {
            throw new Error('Invalid login response');
          }
        } catch (error: any) {
          set({ isLoading: false });
          toast.error(error.message || 'Login failed');
          return false;
        }
      },

      register: async (userData: RegisterData): Promise<boolean> => {
        set({ isLoading: true });
        
        try {
          const response = await AuthService.register(userData);
          
          // AuthService.register now returns { user, tokens }
          if (response.user) {
            set({ isLoading: false });
            toast.success('Registration successful! Please check your email to verify your account.');
            return true;
          } else {
            throw new Error('Registration failed');
          }
        } catch (error: any) {
          set({ isLoading: false });
          toast.error(error.message || 'Registration failed');
          return false;
        }
      },

      logout: () => {
        // Call logout API (fire and forget)
        AuthService.logout().catch(console.error);
        
        // Clear local state
        set({
          user: null,
          token: null,
          refreshToken: null,
          isAuthenticated: false,
          isLoading: false,
        });

        // Clear stored tokens
        AuthService.clearTokens();
        
        toast.success('Logged out successfully');
      },

      refreshToken: async (): Promise<boolean> => {
        try {
          const refreshToken = get().refreshToken;
          if (!refreshToken) {
            throw new Error('No refresh token available');
          }

          const response = await AuthService.refreshToken();
          
          set({
            token: response.accessToken,
          });

          // Update stored token
          const currentRefreshToken = AuthService.getRefreshToken();
          if (currentRefreshToken) {
            AuthService.setTokens(response.accessToken, currentRefreshToken);
          }

          return true;
        } catch (error) {
          // Refresh failed, logout user
          get().logout();
          return false;
        }
      },

      updateUser: (userUpdate: Partial<User>) => {
        set((state) => ({
          user: state.user ? { ...state.user, ...userUpdate } : null,
        }));
      },

      setToken: (token: string) => {
        set({ token });
      },

      setRefreshToken: (refreshToken: string) => {
        set({ refreshToken });
      },

      clearError: () => {
        // This store doesn't track errors explicitly,
        // but can be used for future error state management
      },

      checkAuth: async () => {
        set({ isLoading: true });
        
        const token = AuthService.getAccessToken();
        const refreshToken = AuthService.getRefreshToken();

        if (!token || !refreshToken) {
          set({
            user: null,
            token: null,
            refreshToken: null,
            isAuthenticated: false,
            isLoading: false,
          });
          return;
        }

        // Check if token is expired
        if (AuthService.isTokenExpired(token)) {
          // Try to refresh
          const refreshSuccess = await get().refreshToken();
          if (!refreshSuccess) {
            set({ isLoading: false });
            return;
          }
        }

        // Token is valid, fetch current user
        try {
          const user = await AuthService.getCurrentUser();
          set({
            user,
            token,
            refreshToken,
            isAuthenticated: true,
            isLoading: false,
          });
        } catch (error) {
          // Failed to get user, logout
          console.error('Failed to get current user:', error);
          set({
            user: null,
            token: null,
            refreshToken: null,
            isAuthenticated: false,
            isLoading: false,
          });
          AuthService.clearTokens();
        }
      },
    }),
    {
      name: 'cricket-auth-storage',
      partialize: (state) => ({
        // Only persist user data, not sensitive tokens
        user: state.user,
        isAuthenticated: state.isAuthenticated,
      }),
    }
  )
);