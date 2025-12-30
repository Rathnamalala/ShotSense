import clsx, { ClassValue } from 'clsx';
import { twMerge } from 'tailwind-merge';

// Utility function to merge Tailwind classes
export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs));
}

// Format date utilities
export function formatDate(date: string | Date, format: 'short' | 'long' | 'relative' = 'short'): string {
  const dateObj = typeof date === 'string' ? new Date(date) : date;
  
  switch (format) {
    case 'short':
      return dateObj.toLocaleDateString();
    case 'long':
      return dateObj.toLocaleDateString('en-US', {
        year: 'numeric',
        month: 'long',
        day: 'numeric',
        hour: '2-digit',
        minute: '2-digit',
      });
    case 'relative':
      return formatRelativeTime(dateObj);
    default:
      return dateObj.toLocaleDateString();
  }
}

export function formatRelativeTime(date: Date): string {
  const now = new Date();
  const diffInSeconds = Math.floor((now.getTime() - date.getTime()) / 1000);
  
  if (diffInSeconds < 60) {
    return 'Just now';
  }
  
  const diffInMinutes = Math.floor(diffInSeconds / 60);
  if (diffInMinutes < 60) {
    return `${diffInMinutes} minute${diffInMinutes > 1 ? 's' : ''} ago`;
  }
  
  const diffInHours = Math.floor(diffInMinutes / 60);
  if (diffInHours < 24) {
    return `${diffInHours} hour${diffInHours > 1 ? 's' : ''} ago`;
  }
  
  const diffInDays = Math.floor(diffInHours / 24);
  if (diffInDays < 7) {
    return `${diffInDays} day${diffInDays > 1 ? 's' : ''} ago`;
  }
  
  const diffInWeeks = Math.floor(diffInDays / 7);
  if (diffInWeeks < 4) {
    return `${diffInWeeks} week${diffInWeeks > 1 ? 's' : ''} ago`;
  }
  
  return date.toLocaleDateString();
}

// File size formatting
export function formatFileSize(bytes: number): string {
  if (bytes === 0) return '0 Bytes';
  
  const k = 1024;
  const sizes = ['Bytes', 'KB', 'MB', 'GB'];
  const i = Math.floor(Math.log(bytes) / Math.log(k));
  
  return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
}

// Score formatting and color utilities
export function getScoreColor(score: number): string {
  if (score >= 80) return 'text-excellent';
  if (score >= 60) return 'text-good';
  if (score >= 40) return 'text-needs-work';
  return 'text-poor';
}

export function getScoreBgColor(score: number): string {
  if (score >= 80) return 'bg-excellent';
  if (score >= 60) return 'bg-good';
  if (score >= 40) return 'bg-needs-work';
  return 'bg-poor';
}

export function getScoreLabel(score: number): string {
  if (score >= 80) return 'Excellent';
  if (score >= 60) return 'Good';
  if (score >= 40) return 'Needs Work';
  return 'Poor';
}

// Image validation utilities
export function validateImageFile(file: File): { isValid: boolean; error?: string } {
  const maxSize = parseInt(import.meta.env.VITE_MAX_IMAGE_SIZE) || 10 * 1024 * 1024; // 10MB
  const supportedFormats = (import.meta.env.VITE_SUPPORTED_FORMATS || 'image/jpeg,image/png,image/gif').split(',');
  
  if (file.size > maxSize) {
    return {
      isValid: false,
      error: `File size must be less than ${formatFileSize(maxSize)}`,
    };
  }
  
  if (!supportedFormats.includes(file.type)) {
    return {
      isValid: false,
      error: 'Please select a valid image file (JPEG, PNG, or GIF)',
    };
  }
  
  return { isValid: true };
}

export function createImagePreview(file: File): Promise<string> {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onload = (e) => {
      if (e.target?.result) {
        resolve(e.target.result as string);
      } else {
        reject(new Error('Failed to read file'));
      }
    };
    reader.onerror = () => reject(new Error('Failed to read file'));
    reader.readAsDataURL(file);
  });
}

// URL utilities
export function createShareUrl(analysisId: string, shareId?: string): string {
  const baseUrl = window.location.origin;
  if (shareId) {
    return `${baseUrl}/shared/${shareId}`;
  }
  return `${baseUrl}/analysis/${analysisId}`;
}

export function downloadBlob(blob: Blob, filename: string): void {
  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.download = filename;
  document.body.appendChild(link);
  link.click();
  document.body.removeChild(link);
  URL.revokeObjectURL(url);
}

// Local storage utilities
export function getFromStorage<T>(key: string, defaultValue: T): T {
  try {
    const item = localStorage.getItem(key);
    return item ? JSON.parse(item) : defaultValue;
  } catch (error) {
    console.error(`Error reading from localStorage key "${key}":`, error);
    return defaultValue;
  }
}

export function setToStorage<T>(key: string, value: T): void {
  try {
    localStorage.setItem(key, JSON.stringify(value));
  } catch (error) {
    console.error(`Error writing to localStorage key "${key}":`, error);
  }
}

export function removeFromStorage(key: string): void {
  try {
    localStorage.removeItem(key);
  } catch (error) {
    console.error(`Error removing from localStorage key "${key}":`, error);
  }
}

// Debounce utility
export function debounce<T extends (...args: any[]) => any>(
  func: T,
  delay: number
): (...args: Parameters<T>) => void {
  let timeoutId: NodeJS.Timeout;
  
  return (...args: Parameters<T>) => {
    clearTimeout(timeoutId);
    timeoutId = setTimeout(() => func(...args), delay);
  };
}

// Throttle utility
export function throttle<T extends (...args: any[]) => any>(
  func: T,
  delay: number
): (...args: Parameters<T>) => void {
  let lastCall = 0;
  
  return (...args: Parameters<T>) => {
    const now = Date.now();
    if (now - lastCall >= delay) {
      lastCall = now;
      func(...args);
    }
  };
}

// Copy to clipboard utility
export async function copyToClipboard(text: string): Promise<boolean> {
  try {
    if (navigator.clipboard && navigator.clipboard.writeText) {
      await navigator.clipboard.writeText(text);
      return true;
    } else {
      // Fallback for older browsers
      const textArea = document.createElement('textarea');
      textArea.value = text;
      textArea.style.position = 'fixed';
      textArea.style.opacity = '0';
      document.body.appendChild(textArea);
      textArea.focus();
      textArea.select();
      const successful = document.execCommand('copy');
      document.body.removeChild(textArea);
      return successful;
    }
  } catch (error) {
    console.error('Failed to copy to clipboard:', error);
    return false;
  }
}

// Generate random ID
export function generateId(prefix = '', length = 8): string {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
  let result = prefix;
  for (let i = 0; i < length; i++) {
    result += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return result;
}

// Cricket-specific utilities
export function getShotTypeIcon(shotType: string): string {
  const icons: Record<string, string> = {
    // Backend model shots
    'Pull Shot': '💪',
    'Drive': '🏏',
    'Leg Glance': '🦵',
    'Sweep Shot': '🧹',
    // Legacy frontend shots (for backward compatibility)
    'Cover Drive': '🏏',
    'Cut Shot': '✂️',
    'Defensive': '🛡️',
    'Forward Defense': '🔒',
    'Unknown': '❓',
  };
  return icons[shotType] || '🏏';
}

export function getTechniqueAdvice(score: number, metric: string): string {
  const advice: Record<string, Record<string, string>> = {
    balance: {
      excellent: 'Your balance is exceptional! Maintain this stability.',
      good: 'Good balance. Focus on keeping your weight centered.',
      'needs-work': 'Work on your balance. Practice standing on one foot.',
      poor: 'Balance needs significant improvement. Consider basic stability exercises.',
    },
    timing: {
      excellent: 'Perfect timing! Your hand-eye coordination is excellent.',
      good: 'Good timing. Keep practicing to maintain consistency.',
      'needs-work': 'Work on timing. Practice with a tennis ball against a wall.',
      poor: 'Timing needs work. Focus on watching the ball closely.',
    },
    posture: {
      excellent: 'Excellent posture! Your body position is textbook.',
      good: 'Good posture. Keep your head steady and shoulders aligned.',
      'needs-work': 'Improve your posture. Keep your back straight and head up.',
      poor: 'Posture needs attention. Focus on basic stance fundamentals.',
    },
    footwork: {
      excellent: 'Outstanding footwork! You move to the ball perfectly.',
      good: 'Good footwork. Practice moving quickly to different positions.',
      'needs-work': 'Work on footwork. Practice ladder drills and quick steps.',
      poor: 'Footwork needs improvement. Start with basic movement exercises.',
    },
  };
  
  const level = getScoreLabel(score).toLowerCase().replace(' ', '-');
  return advice[metric]?.[level] || 'Keep practicing to improve this aspect of your technique.';
}

// Error handling utilities
export function getErrorMessage(error: unknown): string {
  if (error instanceof Error) {
    return error.message;
  }
  if (typeof error === 'string') {
    return error;
  }
  return 'An unexpected error occurred';
}

export function isNetworkError(error: unknown): boolean {
  return error instanceof Error && 
    (error.message.includes('Network Error') || 
     error.message.includes('fetch') ||
     error.message.includes('connection'));
}