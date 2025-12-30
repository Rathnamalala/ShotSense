import { CricketAnalysis } from '../../types';
import { getScoreColor, getShotTypeIcon } from '../../utils';
import { useState } from 'react';

interface AnalysisResultsProps {
  analysis: CricketAnalysis;
  onRetry?: () => void;
}

const AnalysisResults = ({ analysis, onRetry }: AnalysisResultsProps) => {
  // Handle both frontend and backend data structures
  const shotClassification = analysis.shot_classification || analysis.shotClassification;
  const overallScore = analysis.overall_score || 0;
  const improvements = analysis.improvement_suggestions || analysis.improvements || [];
  
  // Get image URL for the analysis
  const getImageUrl = () => {
    if (analysis.id) {
      return `/api/analysis/${analysis.id}/image`;
    }
    return null;
  };
  

  return (
    <div className="max-w-4xl mx-auto space-y-6">
      {/* Compact Results Header */}
      <div className="bg-white rounded-2xl shadow-lg p-6">
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          {/* Image Section */}
          <div className="order-2 lg:order-1">
            {getImageUrl() ? (
              <div className="aspect-square bg-gray-100 rounded-xl overflow-hidden">
                <img 
                  src={getImageUrl()!} 
                  alt="Cricket Analysis" 
                  className="w-full h-full object-cover"
                  onError={(e) => {
                    const target = e.target as HTMLImageElement;
                    target.style.display = 'none';
                    const placeholder = target.nextSibling as HTMLElement;
                    if (placeholder) placeholder.style.display = 'flex';
                  }}
                />
                <div className="w-full h-full flex items-center justify-center text-gray-500" style={{display: 'none'}}>
                  <div className="text-center">
                    <span className="text-4xl block mb-2">🏏</span>
                    <p>Image not available</p>
                  </div>
                </div>
              </div>
            ) : (
              <div className="aspect-square bg-gray-100 rounded-xl flex items-center justify-center">
                <div className="text-center text-gray-500">
                  <span className="text-4xl block mb-2">🏏</span>
                  <p>Image not available</p>
                </div>
              </div>
            )}
          </div>

          {/* Key Results */}
          <div className="order-1 lg:order-2 space-y-4">
            {/* Overall Score */}
            <div className="text-center p-6 bg-gradient-to-br from-cricket-primary to-cricket-primary-dark rounded-xl text-white">
              <div className="text-4xl font-bold mb-2">{Math.round(overallScore)}</div>
              <div className="text-sm opacity-90 uppercase tracking-wide">Overall Score</div>
              <div className="text-xs opacity-75">out of 100</div>
            </div>

            {/* Shot Type */}
            {shotClassification && (
              <div className="text-center p-4 bg-blue-50 rounded-xl border border-blue-200">
                <div className="text-3xl mb-2">
                  {getShotTypeIcon(shotClassification.predicted_shot || shotClassification.shotType)}
                </div>
                <div className="font-bold text-blue-900">
                  {shotClassification.predicted_shot || shotClassification.shotType}
                </div>
                {shotClassification.confidence && (
                  <div className="text-sm text-blue-600 mt-1">
                    {Math.round(shotClassification.confidence * 100)}% confidence
                  </div>
                )}
              </div>
            )}

            {/* Quick Stats */}
            <div className="grid grid-cols-2 gap-3 text-center">
              <div className="p-3 bg-gray-50 rounded-lg">
                <div className="text-xl font-bold text-gray-900">{analysis.technique_scores?.technique_score ? Math.round(analysis.technique_scores.technique_score) : '-'}</div>
                <div className="text-xs text-gray-600">Technique</div>
              </div>
              <div className="p-3 bg-gray-50 rounded-lg">
                <div className="text-xl font-bold text-gray-900">{analysis.technique_scores?.balance_score ? Math.round(analysis.technique_scores.balance_score) : '-'}</div>
                <div className="text-xs text-gray-600">Balance</div>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Feedback Section */}
      {improvements && improvements.length > 0 && (
        <div className="bg-white rounded-2xl shadow-lg p-6">
          <div className="flex items-center mb-4">
            <div className="w-10 h-10 bg-blue-100 rounded-lg flex items-center justify-center mr-3">
              <span className="text-xl">💡</span>
            </div>
            <h3 className="text-xl font-bold text-gray-900">Key Improvements</h3>
          </div>
          
          <div className="space-y-3">
            {improvements.slice(0, 3).map((improvement: string, index: number) => (
              <div key={index} className="flex items-start p-3 bg-blue-50 rounded-lg">
                <div className="w-6 h-6 bg-blue-500 rounded-full flex items-center justify-center mr-3 mt-0.5 flex-shrink-0">
                  <span className="text-white text-sm">{index + 1}</span>
                </div>
                <p className="text-blue-900 text-sm leading-relaxed">{improvement}</p>
              </div>
            ))}
          </div>
          
          {improvements.length > 3 && (
            <div className="mt-4 text-center">
              <button className="text-blue-600 text-sm font-medium hover:underline">
                Show {improvements.length - 3} more suggestions
              </button>
            </div>
          )}
        </div>
      )}

      {/* Action Buttons */}
      <div className="bg-white rounded-2xl shadow-lg p-6 text-center">
        <div className="flex flex-col sm:flex-row gap-4 justify-center">
          {onRetry && (
            <button
              onClick={onRetry}
              className="bg-cricket-primary text-white py-3 px-6 rounded-xl font-semibold hover:bg-cricket-primary-dark transition-colors"
            >
              🏏 Analyze Another Photo
            </button>
          )}
          
          <button
            onClick={() => window.print()}
            className="bg-gray-100 text-gray-700 py-3 px-6 rounded-xl font-semibold hover:bg-gray-200 transition-colors"
          >
            📄 Save Results
          </button>
        </div>
        
        <div className="mt-4 pt-4 border-t border-gray-200">
          <div className="flex items-center justify-center text-green-600 text-sm">
            <span className="w-2 h-2 bg-green-500 rounded-full mr-2"></span>
            <span>Results saved to your profile</span>
          </div>
        </div>
      </div>
    </div>
  );
};

export default AnalysisResults;