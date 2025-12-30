import { useState, useEffect } from 'react';
import { Link } from 'react-router-dom';
import { useAuthStore } from '../../stores/auth';
import { useImageAnalysisStore } from '../../stores/imageAnalysis';
import { MobileHeader, ResponsiveContainer } from '../../components/Layout';
import { useResponsive } from '../../hooks/useResponsive';
import { CricketAnalysis } from '../../types';
import { AnalysisService } from '../../services/analysis';
import { formatDate, getScoreColor, getShotTypeIcon } from '../../utils';
import toast from 'react-hot-toast';

type SortBy = 'date' | 'score' | 'shot';
type SortOrder = 'asc' | 'desc';
type FilterBy = 'all' | 'Pull Shot' | 'Drive' | 'Leg Glance' | 'Sweep Shot';

const AnalysisHistory = () => {
  const { user } = useAuthStore();
  const { isMobile } = useResponsive();
  const { recentAnalyses, loadRecentAnalyses } = useImageAnalysisStore();
  const [analyses, setAnalyses] = useState<CricketAnalysis[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [sortBy, setSortBy] = useState<SortBy>('date');
  const [sortOrder, setSortOrder] = useState<SortOrder>('desc');
  const [filterBy, setFilterBy] = useState<FilterBy>('all');
  const [searchTerm, setSearchTerm] = useState('');
  const [currentPage, setCurrentPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const itemsPerPage = 12;

  useEffect(() => {
    const loadAnalysisHistory = async () => {
      if (!user) return;
      
      setIsLoading(true);
      
      try {
        // Load recent analyses from store
        await loadRecentAnalyses();
        
        // Get all user's analysis history
        const userAnalyses = await AnalysisService.getAnalysisHistory({
          page: 1,
          limit: 100 // Get more analyses for history page
        });
        
        setAnalyses(userAnalyses.analyses);
        setTotalPages(Math.ceil(userAnalyses.analyses.length / itemsPerPage));
        
      } catch (error: any) {
        console.error('Failed to load analysis history:', error);
        toast.error('Failed to load analysis history');
      } finally {
        setIsLoading(false);
      }
    };

    loadAnalysisHistory();
  }, [user, loadRecentAnalyses]);

  // Get unique shot types from analyses
  const shotTypes = analyses.map(a => 
    a.shot_classification?.predicted_shot || a.shotClassification?.shotType || 'Unknown'
  ).filter((type, index, array) => type !== 'Unknown' && array.indexOf(type) === index);

  // Filter and sort analyses
  const filteredAndSortedAnalyses = analyses
    .filter(analysis => {
      // Filter by shot type
      const shotType = analysis.shot_classification?.predicted_shot || analysis.shotClassification?.shotType;
      const shotMatch = filterBy === 'all' || shotType === filterBy;
      
      // Filter by search term
      const searchMatch = searchTerm === '' || 
        shotType?.toLowerCase().includes(searchTerm.toLowerCase()) ||
        analysis.title?.toLowerCase().includes(searchTerm.toLowerCase());
      
      return shotMatch && searchMatch;
    })
    .sort((a, b) => {
      let aValue: any, bValue: any;
      
      switch (sortBy) {
        case 'date':
          aValue = new Date(a.created_at || a.createdAt);
          bValue = new Date(b.created_at || b.createdAt);
          break;
        case 'score':
          aValue = a.overall_score || 0;
          bValue = b.overall_score || 0;
          break;
        case 'shot':
          aValue = a.shot_classification?.predicted_shot || a.shotClassification?.shotType || '';
          bValue = b.shot_classification?.predicted_shot || b.shotClassification?.shotType || '';
          break;
        default:
          return 0;
      }
      
      if (sortOrder === 'asc') {
        return aValue > bValue ? 1 : -1;
      } else {
        return aValue < bValue ? 1 : -1;
      }
    });

  // Paginate results
  const startIndex = (currentPage - 1) * itemsPerPage;
  const paginatedAnalyses = filteredAndSortedAnalyses.slice(startIndex, startIndex + itemsPerPage);
  const totalFilteredPages = Math.ceil(filteredAndSortedAnalyses.length / itemsPerPage);

  return (
    <div className="min-h-screen bg-gray-50">
      {/* Mobile Header */}
      <MobileHeader />
      
      {/* Desktop Header */}
      <div className="hidden lg:block bg-white border-b border-gray-200">
        <ResponsiveContainer>
          <div className="py-6">
            <div className="flex items-center justify-between">
              <div>
                <h1 className="text-2xl lg:text-3xl font-bold text-gray-900">
                  Analysis History 📊
                </h1>
                <p className="mt-1 text-sm lg:text-base text-gray-600">
                  View and manage all your cricket batting analyses
                </p>
              </div>
              <div className="flex items-center space-x-4">
                <Link
                  to="/app/analysis"
                  className="inline-flex items-center px-4 py-2 bg-cricket-primary text-white font-semibold rounded-lg hover:bg-cricket-primary-dark transition-colors"
                >
                  🏏 New Analysis
                </Link>
              </div>
            </div>
          </div>
        </ResponsiveContainer>
      </div>

      {/* Main Content */}
      <ResponsiveContainer className="py-4 lg:py-8">
        {/* Filters and Search */}
        <div className="bg-white rounded-xl p-6 shadow-sm border border-gray-200 mb-6">
          <div className="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-4">
            {/* Search */}
            <div className="relative flex-1 max-w-md">
              <input
                type="text"
                placeholder="Search analyses..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                className="w-full pl-10 pr-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-cricket-primary focus:border-cricket-primary"
              />
              <div className="absolute left-3 top-2.5 text-gray-400">
                <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
                </svg>
              </div>
            </div>

            {/* Filters */}
            <div className="flex flex-wrap gap-3">
              {/* Shot Type Filter */}
              <select
                value={filterBy}
                onChange={(e) => setFilterBy(e.target.value as FilterBy)}
                className="px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-cricket-primary focus:border-cricket-primary"
              >
                <option value="all">All Shots</option>
                {shotTypes.map(type => (
                  <option key={type} value={type}>{type}</option>
                ))}
              </select>

              {/* Sort By */}
              <select
                value={sortBy}
                onChange={(e) => setSortBy(e.target.value as SortBy)}
                className="px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-cricket-primary focus:border-cricket-primary"
              >
                <option value="date">Sort by Date</option>
                <option value="score">Sort by Score</option>
                <option value="shot">Sort by Shot Type</option>
              </select>

              {/* Sort Order */}
              <button
                onClick={() => setSortOrder(sortOrder === 'asc' ? 'desc' : 'asc')}
                className="px-3 py-2 border border-gray-300 rounded-lg text-sm hover:bg-gray-50 flex items-center"
              >
                {sortOrder === 'desc' ? '↓' : '↑'}
                <span className="ml-1">{sortOrder === 'desc' ? 'Desc' : 'Asc'}</span>
              </button>
            </div>
          </div>

          {/* Results Summary */}
          <div className="flex items-center justify-between mt-4 pt-4 border-t border-gray-200">
            <span className="text-sm text-gray-600">
              {filteredAndSortedAnalyses.length} of {analyses.length} analyses
            </span>
            {(filterBy !== 'all' || searchTerm) && (
              <button
                onClick={() => {
                  setFilterBy('all');
                  setSearchTerm('');
                  setCurrentPage(1);
                }}
                className="text-sm text-cricket-primary hover:text-cricket-primary-dark"
              >
                Clear filters
              </button>
            )}
          </div>
        </div>

        {/* Analysis Grid */}
        {isLoading ? (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
            {[1, 2, 3, 4, 5, 6, 7, 8].map((i) => (
              <div key={i} className="bg-white rounded-xl p-6 shadow-sm border border-gray-200 animate-pulse">
                <div className="flex items-center space-x-4 mb-4">
                  <div className="w-12 h-12 bg-gray-200 rounded-lg"></div>
                  <div className="flex-1 space-y-2">
                    <div className="h-4 bg-gray-200 rounded w-3/4"></div>
                    <div className="h-3 bg-gray-200 rounded w-1/2"></div>
                  </div>
                </div>
                <div className="space-y-2">
                  <div className="h-3 bg-gray-200 rounded"></div>
                  <div className="h-3 bg-gray-200 rounded w-2/3"></div>
                </div>
              </div>
            ))}
          </div>
        ) : paginatedAnalyses.length === 0 ? (
          <div className="bg-white rounded-xl p-12 shadow-sm border border-gray-200 text-center">
            <div className="text-6xl mb-4">🔍</div>
            <h3 className="text-xl font-semibold text-gray-900 mb-2">No analyses found</h3>
            <p className="text-gray-600 mb-6">
              {searchTerm || filterBy !== 'all' 
                ? 'Try adjusting your filters or search term'
                : 'Start by uploading your first batting image for analysis'
              }
            </p>
            {(!searchTerm && filterBy === 'all') && (
              <Link
                to="/app/analysis"
                className="inline-flex items-center px-6 py-3 bg-cricket-primary text-white rounded-lg hover:bg-cricket-primary-dark transition-colors"
              >
                🏏 Start Analysis
              </Link>
            )}
          </div>
        ) : (
          <>
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
              {paginatedAnalyses.map((analysis) => {
                const scores = analysis.technique_scores || analysis.techniqueScores;
                const overallScore = analysis.overall_score || 
                  (scores ? Math.round(Object.values(scores).filter(v => typeof v === 'number').reduce((a: number, b: any) => a + b, 0) / 
                  Object.values(scores).filter(v => typeof v === 'number').length) : 0);

                const shotType = analysis.shot_classification?.predicted_shot || analysis.shotClassification?.shotType || 'Cricket Analysis';
                const confidence = analysis.shot_classification?.confidence || analysis.shotClassification?.confidence;

                return (
                  <Link
                    key={analysis.id}
                    to={`/app/analysis/${analysis.id}`}
                    className="group bg-white rounded-xl p-6 shadow-sm border border-gray-200 hover:shadow-lg hover:border-cricket-primary/20 transition-all duration-300"
                  >
                    {/* Header */}
                    <div className="flex items-center space-x-4 mb-4">
                      <div className="w-12 h-12 bg-cricket-primary/10 rounded-lg flex items-center justify-center flex-shrink-0">
                        <span className="text-2xl">
                          {getShotTypeIcon(shotType)}
                        </span>
                      </div>
                      <div className="flex-1 min-w-0">
                        <h3 className="font-semibold text-gray-900 truncate group-hover:text-cricket-primary transition-colors">
                          {shotType}
                        </h3>
                        <p className="text-sm text-gray-500">
                          {formatDate(analysis.created_at || analysis.createdAt || new Date().toISOString(), 'relative')}
                        </p>
                      </div>
                    </div>

                    {/* Score */}
                    {overallScore > 0 && (
                      <div className="mb-4">
                        <div className="flex items-center justify-between mb-2">
                          <span className="text-sm font-medium text-gray-700">Overall Score</span>
                          <span className={`text-lg font-bold ${getScoreColor(overallScore)}`}>
                            {overallScore}/100
                          </span>
                        </div>
                        <div className="w-full bg-gray-200 rounded-full h-2">
                          <div 
                            className={`h-2 rounded-full transition-all duration-300 ${
                              overallScore >= 90 ? 'bg-green-500' :
                              overallScore >= 80 ? 'bg-blue-500' :
                              overallScore >= 70 ? 'bg-amber-500' :
                              overallScore >= 60 ? 'bg-orange-500' :
                              'bg-red-500'
                            }`}
                            style={{ width: `${overallScore}%` }}
                          ></div>
                        </div>
                      </div>
                    )}

                    {/* Details */}
                    <div className="space-y-2">
                      {confidence && (
                        <div className="flex justify-between text-sm">
                          <span className="text-gray-600">Confidence</span>
                          <span className="font-medium">{Math.round(confidence * 100)}%</span>
                        </div>
                      )}
                      <div className="flex justify-between text-sm">
                        <span className="text-gray-600">Status</span>
                        <span className={`inline-flex items-center px-2 py-1 rounded-full text-xs font-medium ${
                          analysis.status === 'completed' ? 'bg-green-100 text-green-800' :
                          analysis.status === 'processing' ? 'bg-yellow-100 text-yellow-800' :
                          'bg-red-100 text-red-800'
                        }`}>
                          {analysis.status || 'completed'}
                        </span>
                      </div>
                    </div>

                    {/* Arrow */}
                    <div className="flex justify-end mt-4">
                      <svg className="w-4 h-4 text-gray-400 group-hover:text-cricket-primary transition-colors" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 5l7 7-7 7" />
                      </svg>
                    </div>
                  </Link>
                );
              })}
            </div>

            {/* Pagination */}
            {totalFilteredPages > 1 && (
              <div className="flex items-center justify-center space-x-4 mt-8">
                <button
                  onClick={() => setCurrentPage(Math.max(1, currentPage - 1))}
                  disabled={currentPage === 1}
                  className="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-lg hover:bg-gray-50 disabled:opacity-50 disabled:cursor-not-allowed"
                >
                  Previous
                </button>
                
                <span className="text-sm text-gray-700">
                  Page {currentPage} of {totalFilteredPages}
                </span>
                
                <button
                  onClick={() => setCurrentPage(Math.min(totalFilteredPages, currentPage + 1))}
                  disabled={currentPage === totalFilteredPages}
                  className="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-lg hover:bg-gray-50 disabled:opacity-50 disabled:cursor-not-allowed"
                >
                  Next
                </button>
              </div>
            )}
          </>
        )}
      </ResponsiveContainer>
    </div>
  );
};

export default AnalysisHistory;