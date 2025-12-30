// Cricket Analysis Frontend Types

export interface User {
  id: string;
  email: string;
  username: string;
  firstName: string;
  lastName: string;
  isActive: boolean;
  isVerified: boolean;
  isPremium: boolean;
  role: 'player' | 'coach' | 'admin';
  profileImage?: string;
  cricketProfile?: CricketProfile;
  createdAt: string;
  lastLogin?: string;
}

export interface CricketProfile {
  position?: 'Batsman' | 'Bowler' | 'All-rounder' | 'Wicket-keeper';
  battingStyle?: 'Right-hand bat' | 'Left-hand bat';
  bowlingStyle?: string;
  yearsPlaying?: number;
  teamName?: string;
  coachName?: string;
  goals?: string[];
  strengths?: string[];
  weaknesses?: string[];
}

export interface LoginCredentials {
  email: string;
  password: string;
}

export interface RegisterData {
  email: string;
  username: string;
  password: string;
  firstName: string;
  lastName: string;
  cricketProfile?: Partial<CricketProfile>;
}

export interface AuthResponse {
  success: boolean;
  message: string;
  user?: User;
  accessToken?: string;
  refreshToken?: string;
}

export interface ApiResponse<T = any> {
  success: boolean;
  message: string;
  data?: T;
  error?: string;
}

// Image Analysis Types
export interface ImageUploadData {
  title?: string;
  description?: string;
  tags?: string[];
}

export interface ImageFile {
  file: File;
  preview: string;
  metadata: ImageMetadata;
}

export interface ImageMetadata {
  width: number;
  height: number;
  size: number;
  type: string;
  lastModified: number;
}

export interface UploadResponse {
  success: boolean;
  message: string;
  analysisId?: string;
  imageUrl?: string;
}

// Cricket Analysis Types
export interface PoseLandmark {
  x: number;
  y: number;
  z: number;
  confidence: number;
}

export interface PoseData {
  landmarks: PoseLandmark[];
  confidence: number;
  timestamp: string;
}

export interface ShotClassification {
  shotType: 'Cover Drive' | 'Pull Shot' | 'Cut Shot' | 'Defensive' | 'Forward Defense' | 'Unknown';
  predicted_shot?: string; // Backend version
  confidence: number;
  technique: 'Excellent' | 'Good' | 'Needs Improvement' | 'Poor';
  difficulty?: string;
}

export interface TechniqueScores {
  overall: number;
  balance: number;
  timing: number;
  posture: number;
  footwork: number;
  batSwing: number;
  // Backend versions
  balance_score?: number;
  technique_score?: number;
  technique?: number;
  timing_score?: number;
  posture_score?: number;
  footwork_score?: number;
}

export interface StanceAnalysis {
  footPosition: 'Optimal' | 'Too Wide' | 'Too Narrow';
  bodyBalance: number;
  weightDistribution: 'Even' | 'Forward' | 'Backward';
  stanceWidth: number;
  stanceQuality: 'Excellent' | 'Good' | 'Needs Work' | 'Poor';
}

export interface AngleAnalysis {
  batAngle: number;
  elbowAngle: { left: number; right: number };
  kneeAngle: { left: number; right: number };
  backAngle: number;
  shoulderAlignment: number;
}

export interface CricketAnalysis {
  id: string;
  userId: string;
  title: string;
  description?: string;
  imageUrl: string;
  thumbnailUrl?: string;
  status: 'pending' | 'processing' | 'completed' | 'failed';
  poseData?: PoseData;
  shotClassification?: ShotClassification;
  techniqueScores?: TechniqueScores;
  stanceAnalysis?: StanceAnalysis;
  angleAnalysis?: AngleAnalysis;
  improvements: string[];
  strengths: string[];
  feedback: string;
  createdAt: string;
  completedAt?: string;
  processingTime?: number;
  peerComparison?: string;
  milestoneAchievements?: string;
  practiceFrequency?: string;
  encouragementMessage?: string;
  focusAreas?: string[];
  positiveReinforcement?: string[];
  // Backend versions
  shot_classification?: ShotClassification;
  technique_scores?: TechniqueScores;
  stance_analysis?: StanceAnalysis;
  improvement_suggestions?: string[];
  overall_score?: number;
  created_at?: string;
}

export interface AnalysisHistory {
  analyses: CricketAnalysis[];
  total: number;
  page: number;
  limit: number;
  hasMore: boolean;
}

// Progress and Statistics Types
export interface ProgressMetrics {
  totalAnalyses: number;
  averageScore: number;
  improvementTrend: number;
  favoriteShots: string[];
  weakAreas: string[];
  strengths: string[];
  weeklyProgress: ProgressPoint[];
  monthlyProgress: ProgressPoint[];
}

export interface ProgressPoint {
  date: string;
  score: number;
  analysisCount: number;
}

export interface Achievement {
  id: string;
  title: string;
  description: string;
  icon: string;
  unlockedAt: string;
  category: 'technique' | 'consistency' | 'improvement' | 'milestone';
}

export interface UserGoal {
  id: string;
  title: string;
  description: string;
  targetValue: number;
  currentValue: number;
  unit: string;
  deadline: string;
  completed: boolean;
  category: 'technique' | 'practice' | 'score';
}

// UI State Types
export interface ImageAnalysisState {
  currentImage: ImageFile | null;
  analysis: {
    status: 'idle' | 'uploading' | 'analyzing' | 'completed' | 'error';
    progress: number;
    result: CricketAnalysis | null;
    error: string | null;
  };
  ui: {
    showPoseOverlay: boolean;
    selectedPosePoint: string | null;
    comparisonMode: boolean;
    activeTab: 'analysis' | 'history' | 'progress';
  };
}

export interface AuthState {
  user: User | null;
  token: string | null;
  refreshToken: string | null;
  isAuthenticated: boolean;
  isLoading: boolean;
}

export interface AppState {
  theme: 'light' | 'dark';
  sidebarOpen: boolean;
  mobileMenuOpen: boolean;
  notifications: Notification[];
}

export interface Notification {
  id: string;
  type: 'success' | 'error' | 'warning' | 'info';
  title: string;
  message: string;
  timestamp: string;
  read: boolean;
  actionUrl?: string;
}

// Form Types
export interface ImageUploadForm {
  title: string;
  description: string;
  tags: string[];
}

export interface ProfileUpdateForm {
  firstName: string;
  lastName: string;
  email: string;
  cricketProfile: Partial<CricketProfile>;
}

export interface ChangePasswordForm {
  currentPassword: string;
  newPassword: string;
  confirmPassword: string;
}

// API Error Types
export interface ApiError {
  message: string;
  code: string;
  details?: any;
}

export interface ValidationError {
  field: string;
  message: string;
}

export interface FormErrors {
  [key: string]: string | undefined;
}

// Utility Types
export type LoadingState = 'idle' | 'loading' | 'success' | 'error';

export type SortOrder = 'asc' | 'desc';

export interface SortConfig {
  field: string;
  order: SortOrder;
}

export interface FilterConfig {
  shotType?: string[];
  scoreRange?: [number, number];
  dateRange?: [string, string];
  technique?: string[];
}

export interface PaginationConfig {
  page: number;
  limit: number;
  total: number;
}

// Component Props Types
export interface BaseComponentProps {
  className?: string;
  children?: React.ReactNode;
}

export interface ButtonProps extends BaseComponentProps {
  variant?: 'primary' | 'secondary' | 'danger' | 'ghost' | 'outline';
  size?: 'sm' | 'md' | 'lg';
  loading?: boolean;
  disabled?: boolean;
  onClick?: () => void;
  type?: 'button' | 'submit' | 'reset';
}

export interface InputProps extends BaseComponentProps {
  type?: 'text' | 'email' | 'password' | 'number';
  placeholder?: string;
  value?: string;
  onChange?: (value: string) => void;
  error?: string;
  required?: boolean;
  disabled?: boolean;
}

export interface CardProps extends BaseComponentProps {
  title?: string;
  subtitle?: string;
  actions?: React.ReactNode;
  loading?: boolean;
}