import { create } from 'zustand';
import { ImageAnalysisState, ImageFile, CricketAnalysis } from '../types';
import { AnalysisService } from '../services/analysis';
import toast from 'react-hot-toast';

interface ImageAnalysisStore extends ImageAnalysisState {
  // Additional state for sidebar
  recentAnalyses: CricketAnalysis[];
  stats: {
    totalAnalyses: number;
    averageScore: number | null;
    bestScore: number | null;
    improvementRate: number | null;
  };
  lastDataUpdate: number;
  
  // Actions
  setCurrentImage: (image: ImageFile | null) => void;
  uploadAndAnalyze: (file: File, metadata?: { title?: string; description?: string }) => Promise<string | null>;
  clearAnalysis: () => void;
  retryAnalysis: () => Promise<void>;
  togglePoseOverlay: () => void;
  setSelectedPosePoint: (point: string | null) => void;
  setComparisonMode: (enabled: boolean) => void;
  setActiveTab: (tab: 'analysis' | 'history' | 'progress') => void;
  updateProgress: (progress: number) => void;
  setAnalysisResult: (result: CricketAnalysis) => void;
  setAnalysisStatus: (status: ImageAnalysisState['analysis']['status']) => void;
  setError: (error: string | null) => void;
  loadRecentAnalyses: () => Promise<void>;
  loadStats: () => Promise<void>;
}

export const useImageAnalysisStore = create<ImageAnalysisStore>((set, get) => ({
  // Initial state
  currentImage: null,
  analysis: {
    status: 'idle',
    progress: 0,
    result: null,
    error: null,
  },
  ui: {
    showPoseOverlay: true,
    selectedPosePoint: null,
    comparisonMode: false,
    activeTab: 'analysis',
  },
  recentAnalyses: [],
  stats: {
    totalAnalyses: 0,
    averageScore: null,
    bestScore: null,
    improvementRate: null,
  },
  lastDataUpdate: 0,

  // Actions
  setCurrentImage: (image: ImageFile | null) => {
    set({ currentImage: image });
    
    // Clear previous analysis when new image is set
    if (image) {
      set({
        analysis: {
          status: 'idle',
          progress: 0,
          result: null,
          error: null,
        },
      });
    }
  },

  uploadAndAnalyze: async (file: File, metadata = {}): Promise<string | null> => {
    set({
      analysis: {
        status: 'uploading',
        progress: 0,
        result: null,
        error: null,
      },
    });

    try {
      // Upload the image
      const uploadResponse = await AnalysisService.uploadImage(
        file,
        metadata,
        (progress) => {
          set((state) => ({
            analysis: {
              ...state.analysis,
              progress: Math.min(progress * 0.3, 30), // Upload is 30% of total progress
            },
          }));
        }
      );

      if (!uploadResponse.success || !uploadResponse.analysisId) {
        throw new Error(uploadResponse.message || 'Upload failed');
      }

      // Start analyzing
      set((state) => ({
        analysis: {
          ...state.analysis,
          status: 'analyzing',
          progress: 30,
        },
      }));

      const analysisId = uploadResponse.analysisId;

      // Poll for analysis completion
      const pollInterval = setInterval(async () => {
        try {
          const analysis = await AnalysisService.getAnalysis(analysisId);
          
          const currentState = get();
          
          switch (analysis.status) {
            case 'processing':
              set({
                analysis: {
                  ...currentState.analysis,
                  progress: Math.min(currentState.analysis.progress + 10, 90),
                },
              });
              break;
              
            case 'completed':
              clearInterval(pollInterval);
              set({
                analysis: {
                  status: 'completed',
                  progress: 100,
                  result: analysis,
                  error: null,
                },
              });
              
              // Automatically refresh data when analysis is completed
              await get().loadRecentAnalyses();
              await get().loadStats();
              
              toast.success('Analysis completed successfully!');
              break;
              
            case 'failed':
              clearInterval(pollInterval);
              set({
                analysis: {
                  status: 'error',
                  progress: 0,
                  result: null,
                  error: 'Analysis failed. Please try again.',
                },
              });
              toast.error('Analysis failed. Please try again.');
              break;
          }
        } catch (error) {
          clearInterval(pollInterval);
          set({
            analysis: {
              status: 'error',
              progress: 0,
              result: null,
              error: 'Failed to get analysis status. Please try again.',
            },
          });
        }
      }, 2000); // Poll every 2 seconds

      // Timeout after 2 minutes
      setTimeout(() => {
        clearInterval(pollInterval);
        const currentStatus = get().analysis.status;
        if (currentStatus === 'analyzing') {
          set({
            analysis: {
              status: 'error',
              progress: 0,
              result: null,
              error: 'Analysis timed out. Please try again.',
            },
          });
          toast.error('Analysis timed out. Please try again.');
        }
      }, 120000);

      return analysisId;
    } catch (error: any) {
      set({
        analysis: {
          status: 'error',
          progress: 0,
          result: null,
          error: error.message || 'Upload failed',
        },
      });
      toast.error(error.message || 'Upload failed');
      return null;
    }
  },

  clearAnalysis: () => {
    set({
      currentImage: null,
      analysis: {
        status: 'idle',
        progress: 0,
        result: null,
        error: null,
      },
    });
  },

  retryAnalysis: async () => {
    const { currentImage } = get();
    if (!currentImage) return;

    await get().uploadAndAnalyze(currentImage.file, {
      title: `Retry Analysis ${new Date().toLocaleDateString()}`,
    });
  },

  togglePoseOverlay: () => {
    set((state) => ({
      ui: {
        ...state.ui,
        showPoseOverlay: !state.ui.showPoseOverlay,
      },
    }));
  },

  setSelectedPosePoint: (point: string | null) => {
    set((state) => ({
      ui: {
        ...state.ui,
        selectedPosePoint: point,
      },
    }));
  },

  setComparisonMode: (enabled: boolean) => {
    set((state) => ({
      ui: {
        ...state.ui,
        comparisonMode: enabled,
      },
    }));
  },

  setActiveTab: (tab: 'analysis' | 'history' | 'progress') => {
    set((state) => ({
      ui: {
        ...state.ui,
        activeTab: tab,
      },
    }));
  },

  updateProgress: (progress: number) => {
    set((state) => ({
      analysis: {
        ...state.analysis,
        progress: Math.min(Math.max(progress, 0), 100),
      },
    }));
  },

  setAnalysisResult: (result: CricketAnalysis) => {
    set((state) => ({
      analysis: {
        ...state.analysis,
        result,
        status: 'completed',
        progress: 100,
        error: null,
      },
      lastDataUpdate: Date.now(), // Trigger dashboard/chart refresh
    }));
  },

  setAnalysisStatus: (status: ImageAnalysisState['analysis']['status']) => {
    set((state) => ({
      analysis: {
        ...state.analysis,
        status,
      },
    }));
  },

  setError: (error: string | null) => {
    set((state) => ({
      analysis: {
        ...state.analysis,
        error,
        status: error ? 'error' : state.analysis.status,
      },
    }));
  },

  loadRecentAnalyses: async () => {
    try {
      const analyses = await AnalysisService.getRecentAnalyses(5);
      set({ 
        recentAnalyses: analyses,
        lastDataUpdate: Date.now()
      });
    } catch (error: any) {
      console.error('Failed to load recent analyses:', error);
      // Don't show error toast for this as it's background data
    }
  },

  loadStats: async () => {
    try {
      const stats = await AnalysisService.getUserStats();
      set({ 
        stats,
        lastDataUpdate: Date.now()
      });
    } catch (error: any) {
      console.error('Failed to load stats:', error);
      // Don't show error toast for this as it's background data
    }
  },
}));