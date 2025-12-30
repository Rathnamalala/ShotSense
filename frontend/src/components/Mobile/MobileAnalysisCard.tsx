import { Link } from 'react-router-dom';
import { CricketAnalysis } from '../../types';
import { formatDate, getScoreColor, getShotTypeIcon } from '../../utils';

interface MobileAnalysisCardProps {
  analysis: CricketAnalysis;
  onShare?: () => void;
  onDelete?: () => void;
}

const MobileAnalysisCard = ({ analysis, onShare, onDelete }: MobileAnalysisCardProps) => {
  const overallScore = analysis.techniqueScores 
    ? Math.round(Object.values(analysis.techniqueScores).reduce((a, b) => a + b, 0) / Object.values(analysis.techniqueScores).length)
    : 0;

  return (
    <div className="bg-white rounded-lg p-4 shadow-sm border border-gray-200">
      {/* Header */}
      <div className="flex items-center justify-between mb-3">
        <div className="flex items-center space-x-3">
          <div className="w-10 h-10 bg-cricket-primary/10 rounded-full flex items-center justify-center">
            <span className="text-lg">
              {analysis.shotClassification ? getShotTypeIcon(analysis.shotClassification.shotType) : '🏏'}
            </span>
          </div>
          <div>
            <h3 className="font-semibold text-gray-900 text-sm">
              {analysis.shotClassification?.shotType || 'Analysis'}
            </h3>
            <p className="text-xs text-gray-500">
              {formatDate(analysis.createdAt || new Date().toISOString(), 'relative')}
            </p>
          </div>
        </div>
        
        {/* Score Badge */}
        {overallScore > 0 && (
          <div className={`px-2 py-1 rounded-full text-xs font-medium ${
            overallScore >= 80 ? 'bg-green-100 text-green-800' :
            overallScore >= 60 ? 'bg-blue-100 text-blue-800' :
            overallScore >= 40 ? 'bg-amber-100 text-amber-800' :
            'bg-red-100 text-red-800'
          }`}>
            {overallScore}
          </div>
        )}
      </div>

      {/* Technique Scores - Mobile optimized */}
      {analysis.techniqueScores && (
        <div className="mb-3">
          <div className="grid grid-cols-2 gap-2">
            {Object.entries(analysis.techniqueScores).slice(0, 4).map(([metric, score]) => (
              <div key={metric} className="text-center p-2 bg-gray-50 rounded">
                <div className={`text-sm font-semibold ${getScoreColor(score)}`}>
                  {score}
                </div>
                <div className="text-xs text-gray-600 capitalize">
                  {metric.replace(/([A-Z])/g, ' $1').trim()}
                </div>
              </div>
            ))}
          </div>
        </div>
      )}

      {/* Confidence */}
      {analysis.shotClassification?.confidence && (
        <div className="mb-3">
          <div className="flex items-center justify-between text-xs text-gray-600">
            <span>Confidence</span>
            <span className="font-medium">
              {Math.round(analysis.shotClassification.confidence * 100)}%
            </span>
          </div>
          <div className="w-full bg-gray-200 rounded-full h-1.5 mt-1">
            <div
              className="bg-cricket-primary h-1.5 rounded-full transition-all duration-300"
              style={{ width: `${analysis.shotClassification.confidence * 100}%` }}
            ></div>
          </div>
        </div>
      )}

      {/* Quick Insights */}
      {(analysis.strengths?.length || analysis.improvements?.length) && (
        <div className="mb-3 space-y-2">
          {analysis.strengths && analysis.strengths.length > 0 && (
            <div className="text-xs">
              <span className="text-green-600 font-medium">✓ Strength: </span>
              <span className="text-gray-700">{analysis.strengths[0]}</span>
            </div>
          )}
          {analysis.improvements && analysis.improvements.length > 0 && (
            <div className="text-xs">
              <span className="text-amber-600 font-medium">→ Focus: </span>
              <span className="text-gray-700">{analysis.improvements[0]}</span>
            </div>
          )}
        </div>
      )}

      {/* Actions */}
      <div className="flex items-center justify-between pt-3 border-t border-gray-100">
        <Link
          to={`/analysis/${analysis.id}`}
          className="text-cricket-primary text-sm font-medium hover:text-cricket-primary-dark"
        >
          View Details
        </Link>
        
        <div className="flex items-center space-x-3">
          {onShare && (
            <button
              onClick={onShare}
              className="text-gray-400 hover:text-gray-600"
            >
              <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M8.684 13.342C8.886 12.938 9 12.482 9 12c0-.482-.114-.938-.316-1.342m0 2.684a3 3 0 110-2.684m0 2.684l6.632 3.316m-6.632-6l6.632-3.316m0 0a3 3 0 105.367-2.684 3 3 0 00-5.367 2.684zm0 9.316a3 3 0 105.367 2.684 3 3 0 00-5.367-2.684z" />
              </svg>
            </button>
          )}
          
          {onDelete && (
            <button
              onClick={onDelete}
              className="text-gray-400 hover:text-red-500"
            >
              <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
              </svg>
            </button>
          )}
        </div>
      </div>
    </div>
  );
};

export default MobileAnalysisCard;