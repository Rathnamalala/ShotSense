import { useState } from 'react';
import { PoseData, StanceAnalysis } from '../../types';
import { getScoreColor, getScoreLabel } from '../../utils';

interface PoseAnalysisPanelProps {
  poseData: PoseData;
  stanceAnalysis?: StanceAnalysis;
  selectedPoint?: string | null;
  onPointSelect?: (point: string | null) => void;
}

const PoseAnalysisPanel = ({ 
  poseData, 
  stanceAnalysis, 
  selectedPoint, 
  onPointSelect 
}: PoseAnalysisPanelProps) => {
  const [activeTab, setActiveTab] = useState<'overview' | 'details' | 'analysis'>('overview');

  const getPointAnalysis = (pointName: string) => {
    const point = poseData.keypoints?.[pointName];
    if (!point) return null;

    const analyses: Record<string, any> = {
      nose: {
        title: 'Head Position',
        analysis: 'Head stability is crucial for maintaining balance and focus',
        optimal: 'Keep head steady and eyes level',
        confidence: point.confidence,
      },
      leftShoulder: {
        title: 'Left Shoulder',
        analysis: 'Shoulder alignment affects bat swing plane',
        optimal: 'Shoulders should be level and square to the wicket',
        confidence: point.confidence,
      },
      rightShoulder: {
        title: 'Right Shoulder',
        analysis: 'Lead shoulder positioning for shot execution',
        optimal: 'Slight dip allowed for natural batting stance',
        confidence: point.confidence,
      },
      leftElbow: {
        title: 'Left Elbow',
        analysis: 'Elbow height influences bat path and power',
        optimal: 'Keep elbow up and away from body',
        confidence: point.confidence,
      },
      rightElbow: {
        title: 'Right Elbow',
        analysis: 'Bottom hand elbow for control and direction',
        optimal: 'Comfortable position, not too rigid',
        confidence: point.confidence,
      },
      leftHip: {
        title: 'Left Hip',
        analysis: 'Hip alignment for weight transfer',
        optimal: 'Hips should face slightly towards bowler',
        confidence: point.confidence,
      },
      rightHip: {
        title: 'Right Hip',
        analysis: 'Balance and stability foundation',
        optimal: 'Even weight distribution initially',
        confidence: point.confidence,
      },
      leftKnee: {
        title: 'Left Knee',
        analysis: 'Knee flexibility for movement',
        optimal: 'Slightly bent, ready to move',
        confidence: point.confidence,
      },
      rightKnee: {
        title: 'Right Knee',
        analysis: 'Back leg stability and power base',
        optimal: 'Firm but not locked',
        confidence: point.confidence,
      },
      leftAnkle: {
        title: 'Left Foot',
        analysis: 'Front foot positioning for shots',
        optimal: 'Pointing towards the ball/bowler',
        confidence: point.confidence,
      },
      rightAnkle: {
        title: 'Right Foot',
        analysis: 'Back foot anchor for stability',
        optimal: 'Parallel to crease, weight balanced',
        confidence: point.confidence,
      },
    };

    return analyses[pointName];
  };

  const renderOverview = () => (
    <div className="space-y-4">
      <div>
        <h3 className="text-lg font-semibold text-gray-900 mb-3">Pose Analysis Overview</h3>
        
        {poseData.confidence && (
          <div className="mb-4 p-3 bg-gray-50 rounded-lg">
            <div className="flex items-center justify-between mb-2">
              <span className="text-sm font-medium text-gray-700">Overall Pose Detection</span>
              <span className={`text-sm font-semibold ${getScoreColor(poseData.confidence * 100)}`}>
                {Math.round(poseData.confidence * 100)}%
              </span>
            </div>
            <div className="w-full bg-gray-200 rounded-full h-2">
              <div
                className="bg-cricket-primary h-2 rounded-full transition-all duration-300"
                style={{ width: `${poseData.confidence * 100}%` }}
              ></div>
            </div>
          </div>
        )}

        <div className="grid grid-cols-2 gap-4">
          <div className="p-3 bg-blue-50 rounded-lg border border-blue-200">
            <div className="text-center">
              <div className="text-2xl mb-1">👁️</div>
              <p className="text-sm font-medium text-blue-800">Head Position</p>
              <p className="text-xs text-blue-600">
                {poseData.keypoints?.nose?.confidence 
                  ? `${Math.round(poseData.keypoints.nose.confidence * 100)}% detected`
                  : 'Not detected'
                }
              </p>
            </div>
          </div>

          <div className="p-3 bg-green-50 rounded-lg border border-green-200">
            <div className="text-center">
              <div className="text-2xl mb-1">💪</div>
              <p className="text-sm font-medium text-green-800">Arm Position</p>
              <p className="text-xs text-green-600">
                {poseData.keypoints?.leftElbow && poseData.keypoints?.rightElbow
                  ? 'Both arms detected'
                  : 'Partial detection'
                }
              </p>
            </div>
          </div>

          <div className="p-3 bg-purple-50 rounded-lg border border-purple-200">
            <div className="text-center">
              <div className="text-2xl mb-1">🦵</div>
              <p className="text-sm font-medium text-purple-800">Stance</p>
              <p className="text-xs text-purple-600">
                {poseData.keypoints?.leftHip && poseData.keypoints?.rightHip
                  ? 'Hip alignment good'
                  : 'Needs adjustment'
                }
              </p>
            </div>
          </div>

          <div className="p-3 bg-amber-50 rounded-lg border border-amber-200">
            <div className="text-center">
              <div className="text-2xl mb-1">👟</div>
              <p className="text-sm font-medium text-amber-800">Footwork</p>
              <p className="text-xs text-amber-600">
                {poseData.keypoints?.leftAnkle && poseData.keypoints?.rightAnkle
                  ? 'Foot placement tracked'
                  : 'Limited visibility'
                }
              </p>
            </div>
          </div>
        </div>
      </div>
    </div>
  );

  const renderDetails = () => (
    <div className="space-y-4">
      <h3 className="text-lg font-semibold text-gray-900 mb-3">Detailed Analysis</h3>
      
      {selectedPoint ? (
        <div className="space-y-4">
          {(() => {
            const analysis = getPointAnalysis(selectedPoint);
            if (!analysis) return <p className="text-gray-500">No analysis available for this point.</p>;

            return (
              <div className="p-4 bg-white border border-gray-200 rounded-lg">
                <div className="flex items-center justify-between mb-3">
                  <h4 className="text-lg font-semibold text-cricket-primary">{analysis.title}</h4>
                  <button
                    onClick={() => onPointSelect?.(null)}
                    className="text-gray-400 hover:text-gray-600"
                  >
                    ✕
                  </button>
                </div>
                
                <div className="space-y-3">
                  <div>
                    <p className="text-sm text-gray-600 mb-2">Analysis:</p>
                    <p className="text-sm text-gray-800">{analysis.analysis}</p>
                  </div>
                  
                  <div>
                    <p className="text-sm text-gray-600 mb-2">Optimal Position:</p>
                    <p className="text-sm text-green-700 bg-green-50 p-2 rounded">
                      {analysis.optimal}
                    </p>
                  </div>
                  
                  <div className="flex items-center justify-between pt-2 border-t border-gray-200">
                    <span className="text-sm text-gray-600">Detection Confidence:</span>
                    <span className={`text-sm font-semibold ${getScoreColor(analysis.confidence * 100)}`}>
                      {Math.round(analysis.confidence * 100)}%
                    </span>
                  </div>
                </div>
              </div>
            );
          })()}
        </div>
      ) : (
        <div className="text-center py-8 text-gray-500">
          <div className="text-4xl mb-4">👆</div>
          <p className="text-lg font-medium mb-2">Select a Point</p>
          <p className="text-sm">Click on any pose point in the image to see detailed analysis</p>
        </div>
      )}
    </div>
  );

  const renderAnalysis = () => (
    <div className="space-y-4">
      <h3 className="text-lg font-semibold text-gray-900 mb-3">Stance Analysis</h3>
      
      {stanceAnalysis ? (
        <div className="space-y-4">
          {Object.entries(stanceAnalysis).map(([key, value]) => (
            <div key={key} className="p-3 bg-gray-50 rounded-lg">
              <div className="flex items-center justify-between">
                <span className="text-sm font-medium text-gray-700 capitalize">
                  {key.replace(/([A-Z])/g, ' $1').trim()}:
                </span>
                <span className="text-sm font-semibold text-gray-900">
                  {typeof value === 'number' ? `${value}°` : value}
                </span>
              </div>
            </div>
          ))}
          
          <div className="mt-6 p-4 bg-cricket-primary/5 rounded-lg border border-cricket-primary/20">
            <h4 className="text-sm font-semibold text-cricket-primary mb-2">
              📋 Stance Summary
            </h4>
            <ul className="text-xs text-gray-700 space-y-1">
              <li>• Body alignment and posture analyzed</li>
              <li>• Weight distribution calculated</li>
              <li>• Joint angles measured</li>
              <li>• Balance points identified</li>
            </ul>
          </div>
        </div>
      ) : (
        <div className="text-center py-8 text-gray-500">
          <div className="text-4xl mb-4">📐</div>
          <p className="text-lg font-medium mb-2">No Stance Data</p>
          <p className="text-sm">Stance analysis will appear here when available</p>
        </div>
      )}
    </div>
  );

  return (
    <div className="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden">
      {/* Tab Navigation */}
      <div className="border-b border-gray-200">
        <nav className="-mb-px flex">
          {[
            { id: 'overview', label: 'Overview', icon: '📊' },
            { id: 'details', label: 'Point Details', icon: '🔍' },
            { id: 'analysis', label: 'Stance Analysis', icon: '📐' },
          ].map((tab) => (
            <button
              key={tab.id}
              onClick={() => setActiveTab(tab.id as any)}
              className={`flex-1 px-4 py-3 text-sm font-medium border-b-2 transition-colors ${
                activeTab === tab.id
                  ? 'border-cricket-primary text-cricket-primary bg-cricket-primary/5'
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              }`}
            >
              <span className="mr-2">{tab.icon}</span>
              {tab.label}
            </button>
          ))}
        </nav>
      </div>

      {/* Tab Content */}
      <div className="p-6 max-h-96 overflow-y-auto">
        {activeTab === 'overview' && renderOverview()}
        {activeTab === 'details' && renderDetails()}
        {activeTab === 'analysis' && renderAnalysis()}
      </div>
    </div>
  );
};

export default PoseAnalysisPanel;