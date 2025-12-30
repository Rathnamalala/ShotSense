import { useState, useEffect } from 'react';
import { useParams, Link } from 'react-router-dom';
import { useAnalysis } from '../../hooks/useApi';
import { PoseOverlay, PoseAnalysisPanel } from '../../components/PoseVisualization';
import { AnalysisResults } from '../../components/Analysis';
import { getScoreColor, getScoreLabel, formatDate, getShotTypeIcon } from '../../utils';
import { apiClient } from '../../services/api';
import GeminiIntelligentFeedback from '../../components/analysis/GeminiIntelligentFeedback';

const DetailedAnalysis = () => {
  const { analysisId } = useParams<{ analysisId: string }>();
  const { data: analysis, isLoading, error } = useAnalysis(analysisId!);

  const [selectedPosePoint, setSelectedPosePoint] = useState<string | null>(null);
  const [showPoseOverlay, setShowPoseOverlay] = useState(true);
  const [imageUrl, setImageUrl] = useState<string | null>(null);
  const [imageLoading, setImageLoading] = useState(true);

  // Fetch image with authentication
  useEffect(() => {
    let objectUrl: string | null = null;

    const fetchImage = async () => {
      if (!analysisId) return;

      setImageLoading(true);
      try {
        const blob = await apiClient.downloadFile(`/api/analysis/${analysisId}/image`);
        objectUrl = URL.createObjectURL(blob);
        setImageUrl(objectUrl);
      } catch (error) {
        console.error('Failed to fetch image:', error);
        setImageUrl(null);
      } finally {
        setImageLoading(false);
      }
    };

    fetchImage();

    // Cleanup function to revoke object URL
    return () => {
      if (objectUrl) {
        URL.revokeObjectURL(objectUrl);
      }
    };
  }, [analysisId]);


  if (isLoading) {
    return (
      <div className="min-h-screen bg-gray-50 flex items-center justify-center">
        <div className="text-center">
          <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-cricket-primary mx-auto mb-4"></div>
          <p className="text-gray-600">Loading analysis...</p>
        </div>
      </div>
    );
  }

  if (error || !analysis) {
    return (
      <div className="min-h-screen bg-gray-50 flex items-center justify-center">
        <div className="text-center">
          <div className="text-6xl mb-4">😞</div>
          <h2 className="text-xl font-semibold text-gray-900 mb-2">Analysis Not Found</h2>
          <p className="text-gray-600 mb-4">The requested analysis could not be loaded.</p>
          <Link
            to="/app/history"
            className="inline-flex items-center px-4 py-2 bg-cricket-primary text-white rounded-lg hover:bg-cricket-primary-dark transition-colors"
          >
            ← Back to History
          </Link>
        </div>
      </div>
    );
  }

  // Get overall score from analysis data
  const overallScore = analysis.overall_score
    ? Math.round(analysis.overall_score)
    : analysis.techniqueScores
    ? Math.round(Object.values(analysis.techniqueScores).reduce((a, b) => a + b, 0) / Object.values(analysis.techniqueScores).length)
    : 0;

  // Get shot classification handling both backend formats
  const shotClassification = analysis.shot_classification || analysis.shotClassification;
  const shotType = shotClassification?.predicted_shot || shotClassification?.shotType;
  const shotConfidence = shotClassification?.confidence;

  return (
    <div className="min-h-screen bg-gray-50">
      {/* Header */}
      <div className="bg-white border-b border-gray-200">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="py-4">
            <div className="flex items-center justify-between">
              <div className="flex items-center space-x-3">
                <Link
                  to="/app/history"
                  className="text-gray-400 hover:text-gray-600 transition-colors"
                >
                  <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M10 19l-7-7m0 0l7-7m-7 7h18" />
                  </svg>
                </Link>
                <div>
                  <h1 className="text-xl font-bold text-gray-900">
                    {shotType || 'Cricket Analysis'}
                  </h1>
                  <p className="text-sm text-gray-600">
                    {formatDate(analysis.createdAt || new Date().toISOString(), 'short')}
                  </p>
                </div>
              </div>

              <div className="flex items-center space-x-2">
                <span className={`inline-flex items-center px-2 py-1 rounded-full text-xs font-medium ${
                  overallScore >= 80 ? 'bg-green-100 text-green-800' :
                  overallScore >= 60 ? 'bg-blue-100 text-blue-800' :
                  overallScore >= 40 ? 'bg-amber-100 text-amber-800' :
                  'bg-red-100 text-red-800'
                }`}>
                  <span className="w-1.5 h-1.5 rounded-full mr-1" style={{
                    backgroundColor: overallScore >= 80 ? '#16a34a' :
                                   overallScore >= 60 ? '#2563eb' :
                                   overallScore >= 40 ? '#d97706' : '#dc2626'
                  }}></span>
                  Score: {overallScore}
                </span>

                {shotConfidence && (
                  <span className="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-cricket-primary/10 text-cricket-primary">
                    🎯 {Math.round(shotConfidence * 100)}%
                  </span>
                )}
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Main Content - Single Page Layout */}
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-6 space-y-6">

        {/* Overview Section */}
        <div className="bg-white rounded-lg p-6 shadow-sm border border-gray-200">
          <h2 className="text-lg font-bold text-gray-900 mb-6 flex items-center">
            <span className="mr-2">📊</span>
            Overview
          </h2>

          <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
            {/* Image */}
            <div className="lg:col-span-1">
              {imageLoading ? (
                <div className="aspect-square bg-gray-100 rounded-xl flex items-center justify-center">
                  <div className="text-center text-gray-500">
                    <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-cricket-primary mx-auto mb-3"></div>
                    <p className="text-sm">Loading image...</p>
                  </div>
                </div>
              ) : imageUrl ? (
                <img
                  src={imageUrl}
                  alt="Cricket batting analysis"
                  className="w-full h-auto rounded-xl shadow-md"
                />
              ) : (
                <div className="aspect-square bg-gray-100 rounded-xl flex items-center justify-center">
                  <div className="text-center text-gray-500">
                    <div className="text-5xl mb-3">🏏</div>
                    <p className="text-sm font-medium">No image available</p>
                  </div>
                </div>
              )}
            </div>

            {/* Metrics */}
            <div className="lg:col-span-2 grid grid-cols-1 md:grid-cols-2 gap-6">
              {/* Overall Score */}
              <div className="text-center p-8 bg-gradient-to-br from-cricket-primary to-blue-600 rounded-xl text-white shadow-lg">
                <div className="text-6xl font-bold mb-3">{overallScore}</div>
                <div className="text-base opacity-90 uppercase tracking-wide font-semibold">Overall Score</div>
              </div>

              {/* Shot Classification */}
              {shotType && (
                <div className="text-center p-8 bg-gradient-to-br from-blue-50 to-indigo-50 rounded-xl border-2 border-blue-200">
                  <div className="text-5xl mb-3">
                    {getShotTypeIcon(shotType)}
                  </div>
                  <div className="text-2xl font-bold text-blue-900 mb-2">
                    {shotType}
                  </div>
                  {shotConfidence && (
                    <div className="text-sm text-blue-600 font-medium">
                      {Math.round(shotConfidence * 100)}% confidence
                    </div>
                  )}
                </div>
              )}
            </div>
          </div>
        </div>

        {/* Pose Analysis Section - Only show if pose data exists */}
        {analysis.poseData && (
          <div className="bg-white rounded-lg p-6 shadow-sm border border-gray-200">
            <h2 className="text-lg font-bold text-gray-900 mb-4 flex items-center">
              <span className="mr-2">🏃‍♂️</span>
              Pose Analysis
            </h2>

            <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
              {/* Pose Overlay */}
              <div className="lg:col-span-2">
                <div className="bg-gray-50 rounded-lg p-4">
                  <div className="flex items-center justify-between mb-3">
                    <h3 className="text-sm font-semibold text-gray-700">Pose Visualization</h3>
                    <button
                      onClick={() => setShowPoseOverlay(!showPoseOverlay)}
                      className={`px-3 py-1 text-xs rounded-md transition-colors ${
                        showPoseOverlay
                          ? 'bg-cricket-primary text-white'
                          : 'bg-gray-200 text-gray-700 hover:bg-gray-300'
                      }`}
                    >
                      {showPoseOverlay ? 'Hide' : 'Show'} Points
                    </button>
                  </div>

                  {imageLoading ? (
                    <div className="aspect-video bg-gray-100 rounded-lg flex items-center justify-center">
                      <div className="text-center text-gray-500">
                        <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-cricket-primary mx-auto mb-2"></div>
                        <p className="text-xs">Loading...</p>
                      </div>
                    </div>
                  ) : imageUrl && showPoseOverlay ? (
                    <PoseOverlay
                      imageUrl={imageUrl}
                      poseData={analysis.poseData}
                      selectedPoint={selectedPosePoint}
                      onPointClick={setSelectedPosePoint}
                      className="rounded-lg overflow-hidden"
                    />
                  ) : imageUrl ? (
                    <img
                      src={imageUrl}
                      alt="Cricket batting analysis"
                      className="w-full h-auto rounded-lg"
                    />
                  ) : (
                    <div className="aspect-video bg-gray-100 rounded-lg flex items-center justify-center">
                      <div className="text-center text-gray-500">
                        <div className="text-4xl mb-2">🏏</div>
                        <p className="text-sm">No image</p>
                      </div>
                    </div>
                  )}
                </div>
              </div>

              {/* Pose Panel */}
              <div className="lg:col-span-1">
                <PoseAnalysisPanel
                  poseData={analysis.poseData}
                  stanceAnalysis={analysis.stanceAnalysis}
                  selectedPoint={selectedPosePoint}
                  onPointSelect={setSelectedPosePoint}
                />
              </div>
            </div>
          </div>
        )}

        {/* Technique Details Section - Only show if technique data exists */}
        {(analysis.techniqueScores || analysis.strengths || analysis.improvements) && (
          <div className="bg-white rounded-lg p-6 shadow-sm border border-gray-200">
            <h2 className="text-lg font-bold text-gray-900 mb-4 flex items-center">
              <span className="mr-2">🎯</span>
              Technique Details
            </h2>

            {/* Technique Scores */}
            {analysis.techniqueScores && (
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mb-6">
                {Object.entries(analysis.techniqueScores).map(([metric, score]) => (
                  <div key={metric} className="p-4 bg-gray-50 rounded-lg">
                    <div className="flex items-center justify-between mb-3">
                      <h3 className="text-sm font-semibold text-gray-900 capitalize">
                        {metric.replace(/([A-Z])/g, ' $1').trim()}
                      </h3>
                      <span className={`text-xl font-bold ${getScoreColor(score)}`}>
                        {score}
                      </span>
                    </div>

                    <div className="mb-3">
                      <div className="flex items-center justify-between text-xs mb-1">
                        <span className="text-gray-600">Performance</span>
                        <span className={`font-medium ${getScoreColor(score)}`}>
                          {getScoreLabel(score)}
                        </span>
                      </div>
                      <div className="w-full bg-gray-200 rounded-full h-2">
                        <div
                          className={`h-2 rounded-full transition-all ${
                            score >= 80 ? 'bg-green-500' :
                            score >= 60 ? 'bg-blue-500' :
                            score >= 40 ? 'bg-amber-500' : 'bg-red-500'
                          }`}
                          style={{ width: `${score}%` }}
                        ></div>
                      </div>
                    </div>

                    <p className="text-xs text-gray-600">
                      {metric === 'balance' && 'Weight distribution and stability'}
                      {metric === 'timing' && 'Hand-eye coordination and timing'}
                      {metric === 'posture' && 'Body alignment and head position'}
                      {metric === 'footwork' && 'Foot positioning and movement'}
                    </p>
                  </div>
                ))}
              </div>
            )}

            {/* Strengths and Improvements */}
            {(analysis.strengths || analysis.improvements) && (
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                {analysis.strengths && analysis.strengths.length > 0 && (
                  <div className="bg-green-50 rounded-lg p-4 border border-green-200">
                    <h3 className="text-base font-semibold mb-3 flex items-center text-green-800">
                      <span className="mr-2">💪</span>
                      Strengths
                    </h3>
                    <ul className="space-y-2">
                      {analysis.strengths.map((strength, index) => (
                        <li key={index} className="flex items-start">
                          <span className="text-green-500 mr-2 mt-0.5 text-xs">✓</span>
                          <span className="text-green-800 text-sm">{strength}</span>
                        </li>
                      ))}
                    </ul>
                  </div>
                )}

                {analysis.improvements && analysis.improvements.length > 0 && (
                  <div className="bg-amber-50 rounded-lg p-4 border border-amber-200">
                    <h3 className="text-base font-semibold mb-3 flex items-center text-amber-800">
                      <span className="mr-2">🎯</span>
                      Areas for Improvement
                    </h3>
                    <ul className="space-y-2">
                      {analysis.improvements.map((improvement, index) => (
                        <li key={index} className="flex items-start">
                          <span className="text-amber-500 mr-2 mt-0.5 text-xs">→</span>
                          <span className="text-amber-800 text-sm">{improvement}</span>
                        </li>
                      ))}
                    </ul>
                  </div>
                )}
              </div>
            )}
          </div>
        )}

        {/* Feedbacks Section */}
        {analysisId && (
          <div className="bg-white rounded-lg p-6 shadow-sm border border-gray-200">
            <h2 className="text-lg font-bold text-gray-900 mb-4 flex items-center">
              <span className="mr-2">🤖</span>
              Feedbacks
            </h2>
            <GeminiIntelligentFeedback analysisId={analysisId} />
          </div>
        )}
      </div>
    </div>
  );
};

export default DetailedAnalysis;
