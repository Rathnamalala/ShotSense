import { Link } from 'react-router-dom';
import { formatDate, getScoreColor, getShotTypeIcon } from '../../utils';
import { CricketAnalysis } from '../../types';

interface RecentAnalysesProps {
  analyses: CricketAnalysis[];
  isLoading?: boolean;
}

const RecentAnalyses = ({ analyses, isLoading = false }: RecentAnalysesProps) => {
  if (isLoading) {
    return (
      <div className="bg-white rounded-xl p-6 shadow-sm border border-gray-200">
        <h2 className="text-lg font-semibold text-gray-900 mb-4">Recent Analyses</h2>
        <div className="space-y-4">
          {[1, 2, 3].map((i) => (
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

  if (analyses.length === 0) {
    return (
      <div className="bg-white rounded-xl p-6 shadow-sm border border-gray-200">
        <h2 className="text-lg font-semibold text-gray-900 mb-4">Recent Analyses</h2>
        <div className="text-center py-8">
          <div className="text-4xl mb-4">📈</div>
          <h3 className="text-lg font-medium text-gray-900 mb-2">No analyses yet</h3>
          <p className="text-gray-600 mb-4">
            Start by uploading your first batting image for analysis
          </p>
          <Link
            to="/analysis"
            className="inline-flex items-center px-4 py-2 bg-cricket-primary text-white rounded-lg hover:bg-cricket-primary-dark transition-colors"
          >
            Start Analysis
          </Link>
        </div>
      </div>
    );
  }

  return (
    <div className="bg-white rounded-xl p-6 shadow-sm border border-gray-200">
      <div className="flex items-center justify-between mb-4">
        <h2 className="text-lg font-semibold text-gray-900">Recent Analyses</h2>
        <Link
          to="/history"
          className="text-sm text-cricket-primary hover:text-cricket-primary-dark font-medium"
        >
          View All
        </Link>
      </div>

      <div className="space-y-4">
        {analyses.slice(0, 5).map((analysis) => {
          // Handle both backend and frontend data structures
          const scores = analysis.technique_scores || analysis.techniqueScores;
          const overallScore = analysis.overall_score || 
            (scores ? Math.round(Object.values(scores).filter(v => typeof v === 'number').reduce((a: number, b: any) => a + b, 0) / 
            Object.values(scores).filter(v => typeof v === 'number').length) : 0);

          return (
            <div
              key={analysis.id}
              className="flex items-center space-x-4 p-3 rounded-lg hover:bg-gray-50 transition-colors cursor-pointer"
            >
              {/* Shot Icon */}
              <div className="w-12 h-12 bg-cricket-primary/10 rounded-lg flex items-center justify-center">
                <span className="text-xl">
                  {analysis.shot_classification ? getShotTypeIcon(analysis.shot_classification.predicted_shot) : 
                   analysis.shotClassification ? getShotTypeIcon(analysis.shotClassification.shotType) : '🏏'}
                </span>
              </div>

              {/* Analysis Info */}
              <div className="flex-1 min-w-0">
                <div className="flex items-center justify-between">
                  <h3 className="text-sm font-medium text-gray-900 truncate">
                    {analysis.shot_classification?.predicted_shot || analysis.shotClassification?.shotType || 'Cricket Analysis'}
                  </h3>
                  <span className="text-xs text-gray-500">
                    {formatDate(analysis.created_at || analysis.createdAt || new Date().toISOString(), 'relative')}
                  </span>
                </div>
                
                <div className="flex items-center justify-between mt-1">
                  <p className="text-xs text-gray-600">
                    {(analysis.shot_classification?.confidence || analysis.shotClassification?.confidence)
                      ? `${Math.round((analysis.shot_classification?.confidence || analysis.shotClassification?.confidence) * 100)}% confidence`
                      : 'Processing...'
                    }
                  </p>
                  
                  {overallScore > 0 && (
                    <span className={`inline-flex items-center px-2 py-1 rounded-full text-xs font-medium ${
                      overallScore >= 80 ? 'bg-green-100 text-green-800' :
                      overallScore >= 60 ? 'bg-blue-100 text-blue-800' :
                      overallScore >= 40 ? 'bg-amber-100 text-amber-800' :
                      'bg-red-100 text-red-800'
                    }`}>
                      Score: {overallScore}
                    </span>
                  )}
                </div>
              </div>

              {/* Arrow */}
              <div className="text-gray-400">
                <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 5l7 7-7 7" />
                </svg>
              </div>
            </div>
          );
        })}
      </div>
    </div>
  );
};

export default RecentAnalyses;