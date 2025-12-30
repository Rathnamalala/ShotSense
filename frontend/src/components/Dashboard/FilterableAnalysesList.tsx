import { useState, useMemo } from 'react';
import { Link } from 'react-router-dom';
import { formatDate, getScoreColor, getShotTypeIcon } from '../../utils';
import { CricketAnalysis } from '../../types';

interface FilterableAnalysesListProps {
  analyses: CricketAnalysis[];
  isLoading?: boolean;
  compact?: boolean; // For dashboard sidebar use
}

type SortBy = 'date' | 'score' | 'shot';
type SortOrder = 'asc' | 'desc';
type FilterBy = 'all' | 'Pull Shot' | 'Drive' | 'Leg Glance' | 'Sweep Shot';

const FilterableAnalysesList = ({ analyses, isLoading = false, compact = false }: FilterableAnalysesListProps) => {
  const [sortBy, setSortBy] = useState<SortBy>('date');
  const [sortOrder, setSortOrder] = useState<SortOrder>('desc');
  const [filterBy, setFilterBy] = useState<FilterBy>('all');
  const [searchTerm, setSearchTerm] = useState('');

  // Get unique shot types from analyses
  const shotTypes = useMemo(() => {
    const types = new Set(
      analyses.map(a => 
        a.shot_classification?.predicted_shot || a.shotClassification?.shotType || 'Unknown'
      )
    );
    return Array.from(types).filter(type => type !== 'Unknown');
  }, [analyses]);

  // Filter and sort analyses
  const filteredAndSortedAnalyses = useMemo(() => {
    let filtered = analyses.filter(analysis => {
      // Filter by shot type
      const shotType = analysis.shot_classification?.predicted_shot || analysis.shotClassification?.shotType;
      const shotMatch = filterBy === 'all' || shotType === filterBy;
      
      // Filter by search term
      const searchMatch = searchTerm === '' || 
        shotType?.toLowerCase().includes(searchTerm.toLowerCase()) ||
        analysis.title?.toLowerCase().includes(searchTerm.toLowerCase());
      
      return shotMatch && searchMatch;
    });

    // Sort analyses
    filtered.sort((a, b) => {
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

    return filtered;
  }, [analyses, sortBy, sortOrder, filterBy, searchTerm]);

  if (isLoading) {
    return (
      <div className="bg-white rounded-xl p-6 shadow-sm border border-gray-200">
        <h2 className="text-lg font-semibold text-gray-900 mb-4">Recent Analyses</h2>
        <div className="space-y-4">
          {[1, 2, 3, 4, 5].map((i) => (
            <div key={i} className="animate-pulse">
              <div className="flex items-center space-x-4">
                <div className="w-12 h-12 bg-gray-200 rounded-lg"></div>
                <div className="flex-1 space-y-2">
                  <div className="h-4 bg-gray-200 rounded w-3/4"></div>
                  <div className="h-3 bg-gray-200 rounded w-1/2"></div>
                </div>
                <div className="w-16 h-8 bg-gray-200 rounded"></div>
              </div>
            </div>
          ))}
        </div>
      </div>
    );
  }

  return (
    <div className="bg-white rounded-xl p-6 shadow-sm border border-gray-200">
      <div className="flex items-center justify-between mb-4">
        <h2 className="text-lg font-semibold text-gray-900">Recent Analyses</h2>
        <Link
          to="/app/history"
          className="text-sm text-cricket-primary hover:text-cricket-primary-dark font-medium"
        >
          View All
        </Link>
      </div>

      {!compact && (
        <>
          {/* Filters and Search */}
          <div className="space-y-4 mb-6">
            {/* Search */}
            <div className="relative">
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
                className="px-3 py-1 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-cricket-primary focus:border-cricket-primary"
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
                className="px-3 py-1 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-cricket-primary focus:border-cricket-primary"
              >
                <option value="date">Sort by Date</option>
                <option value="score">Sort by Score</option>
                <option value="shot">Sort by Shot Type</option>
              </select>

              {/* Sort Order */}
              <button
                onClick={() => setSortOrder(sortOrder === 'asc' ? 'desc' : 'asc')}
                className="px-3 py-1 border border-gray-300 rounded-lg text-sm hover:bg-gray-50 flex items-center"
              >
                {sortOrder === 'desc' ? '↓' : '↑'}
                <span className="ml-1">{sortOrder === 'desc' ? 'Desc' : 'Asc'}</span>
              </button>
            </div>
          </div>
        </>
      )}
      
      {/* Quick filters for compact mode */}
      {compact && (
        <div className="flex items-center justify-between mb-4">
          <select
            value={filterBy}
            onChange={(e) => setFilterBy(e.target.value as FilterBy)}
            className="px-3 py-1 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-cricket-primary focus:border-cricket-primary"
          >
            <option value="all">All Shots</option>
            {shotTypes.map(type => (
              <option key={type} value={type}>{type}</option>
            ))}
          </select>
          <button
            onClick={() => setSortBy(sortBy === 'date' ? 'score' : 'date')}
            className="px-3 py-1 border border-gray-300 rounded-lg text-sm hover:bg-gray-50"
          >
            {sortBy === 'date' ? '📅 Date' : '📊 Score'}
          </button>
        </div>
      )}

      {/* Results Count */}
      <div className="flex items-center justify-between mb-4">
        <span className="text-sm text-gray-600">
          {filteredAndSortedAnalyses.length} of {analyses.length} analyses
        </span>
        {(filterBy !== 'all' || searchTerm) && (
          <button
            onClick={() => {
              setFilterBy('all');
              setSearchTerm('');
            }}
            className="text-xs text-cricket-primary hover:text-cricket-primary-dark"
          >
            Clear filters
          </button>
        )}
      </div>

      {/* Analyses List */}
      <div className={`space-y-3 overflow-y-auto ${compact ? 'max-h-[500px]' : 'max-h-[450px]'}`}>
        {filteredAndSortedAnalyses.length === 0 ? (
          <div className="text-center py-8">
            <div className="text-4xl mb-4">🔍</div>
            <h3 className="text-lg font-medium text-gray-900 mb-2">No analyses found</h3>
            <p className="text-gray-600 mb-4">
              {searchTerm || filterBy !== 'all' 
                ? 'Try adjusting your filters or search term'
                : 'Start by uploading your first batting image for analysis'
              }
            </p>
            {(!searchTerm && filterBy === 'all') && (
              <Link
                to="/app/analysis"
                className="inline-flex items-center px-4 py-2 bg-cricket-primary text-white rounded-lg hover:bg-cricket-primary-dark transition-colors"
              >
                Start Analysis
              </Link>
            )}
          </div>
        ) : (
          filteredAndSortedAnalyses.map((analysis) => {
            // Handle both backend and frontend data structures
            const scores = analysis.technique_scores || analysis.techniqueScores;
            const overallScore = analysis.overall_score || 
              (scores ? Math.round(Object.values(scores).filter(v => typeof v === 'number').reduce((a: number, b: any) => a + b, 0) / 
              Object.values(scores).filter(v => typeof v === 'number').length) : 0);

            const shotType = analysis.shot_classification?.predicted_shot || analysis.shotClassification?.shotType || 'Cricket Analysis';
            const confidence = analysis.shot_classification?.confidence || analysis.shotClassification?.confidence;

            return (
              <div
                key={analysis.id}
                className="flex items-center space-x-4 p-3 rounded-lg hover:bg-gray-50 transition-colors cursor-pointer border border-gray-100"
              >
                {/* Shot Icon */}
                <div className="w-12 h-12 bg-cricket-primary/10 rounded-lg flex items-center justify-center flex-shrink-0">
                  <span className="text-xl">
                    {getShotTypeIcon(shotType)}
                  </span>
                </div>

                {/* Analysis Info */}
                <div className="flex-1 min-w-0">
                  <div className="flex items-center justify-between">
                    <h3 className="text-sm font-medium text-gray-900 truncate">
                      {shotType}
                    </h3>
                    <span className="text-xs text-gray-500 ml-2 flex-shrink-0">
                      {formatDate(analysis.created_at || analysis.createdAt || new Date().toISOString(), 'relative')}
                    </span>
                  </div>
                  
                  <div className="flex items-center justify-between mt-1">
                    <p className="text-xs text-gray-600">
                      {confidence 
                        ? `${Math.round(confidence * 100)}% confidence`
                        : 'Processing...'
                      }
                    </p>
                    
                    {overallScore > 0 && (
                      <span className={`inline-flex items-center px-2 py-1 rounded-full text-xs font-medium ${
                        overallScore >= 90 ? 'bg-green-100 text-green-800' :
                        overallScore >= 80 ? 'bg-blue-100 text-blue-800' :
                        overallScore >= 70 ? 'bg-amber-100 text-amber-800' :
                        overallScore >= 60 ? 'bg-orange-100 text-orange-800' :
                        'bg-red-100 text-red-800'
                      }`}>
                        {overallScore}/100
                      </span>
                    )}
                  </div>
                </div>

                {/* Arrow */}
                <div className="text-gray-400 flex-shrink-0">
                  <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 5l7 7-7 7" />
                  </svg>
                </div>
              </div>
            );
          })
        )}
      </div>
    </div>
  );
};

export default FilterableAnalysesList;