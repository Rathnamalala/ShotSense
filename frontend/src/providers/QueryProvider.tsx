import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { ReactQueryDevtools } from '@tanstack/react-query-devtools';
import { ReactNode } from 'react';

// Create a client
const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      // Global defaults for all queries
      staleTime: 5 * 60 * 1000, // 5 minutes
      gcTime: 10 * 60 * 1000, // 10 minutes (formerly cacheTime)
      retry: (failureCount, error: any) => {
        // Don't retry on 4xx errors (except 408, 429)
        if (error?.response?.status >= 400 && error?.response?.status < 500) {
          if (error?.response?.status === 408 || error?.response?.status === 429) {
            return failureCount < 3;
          }
          return false;
        }
        // Retry up to 3 times for other errors
        return failureCount < 3;
      },
      retryDelay: (attemptIndex) => Math.min(1000 * 2 ** attemptIndex, 30000),
      refetchOnWindowFocus: false,
      refetchOnReconnect: true,
    },
    mutations: {
      // Global defaults for all mutations
      retry: (failureCount, error: any) => {
        // Don't retry mutations on 4xx errors
        if (error?.response?.status >= 400 && error?.response?.status < 500) {
          return false;
        }
        // Retry up to 2 times for server errors
        return failureCount < 2;
      },
    },
  },
});

// Error handling
queryClient.setQueryDefaults(['auth'], {
  retry: false, // Don't retry auth queries
  staleTime: 0,  // Auth queries should always be fresh
});

queryClient.setQueryDefaults(['dashboard', 'stats'], {
  staleTime: 2 * 60 * 1000, // Dashboard stats can be cached for 2 minutes
});

queryClient.setQueryDefaults(['analysis'], {
  staleTime: 10 * 60 * 1000, // Analysis results can be cached longer
});

// Set up error handling for failed queries
queryClient.setDefaultOptions({
  queries: {
    onError: (error: any) => {
      // Log errors for debugging
      console.error('Query error:', error);
      
      // Handle specific error types
      if (error?.response?.status === 401) {
        // Handle unauthorized errors globally
        console.warn('Unauthorized access detected');
        // Could trigger logout here
      }
      
      if (error?.response?.status === 403) {
        console.warn('Forbidden access detected');
      }
      
      if (error?.response?.status >= 500) {
        console.error('Server error detected');
      }
    },
  },
  mutations: {
    onError: (error: any) => {
      console.error('Mutation error:', error);
    },
  },
});

interface QueryProviderProps {
  children: ReactNode;
}

const QueryProvider = ({ children }: QueryProviderProps) => {
  return (
    <QueryClientProvider client={queryClient}>
      {children}
      {/* Show devtools in development */}
      {import.meta.env.DEV && (
        <ReactQueryDevtools
          initialIsOpen={false}
          position="bottom-right"
          buttonPosition="bottom-right"
        />
      )}
    </QueryClientProvider>
  );
};

export default QueryProvider;
export { queryClient };