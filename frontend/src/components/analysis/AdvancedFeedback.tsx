import { AdvancedFeedback as AdvancedFeedbackType } from '../../utils/techniqueAdvancement';

interface AdvancedFeedbackProps {
  feedback: AdvancedFeedbackType;
  showProgressiveSteps?: boolean;
}

const AdvancedFeedback = ({ feedback, showProgressiveSteps = true }: AdvancedFeedbackProps) => {
  const getPriorityColor = (priority: string) => {
    switch (priority) {
      case 'High': return 'border-red-200 bg-red-50';
      case 'Medium': return 'border-amber-200 bg-amber-50';
      case 'Low': return 'border-blue-200 bg-blue-50';
      default: return 'border-gray-200 bg-gray-50';
    }
  };

  const getPriorityTextColor = (priority: string) => {
    switch (priority) {
      case 'High': return 'text-red-800';
      case 'Medium': return 'text-amber-800';
      case 'Low': return 'text-blue-800';
      default: return 'text-gray-800';
    }
  };

  const getPriorityBadgeColor = (priority: string) => {
    switch (priority) {
      case 'High': return 'bg-red-600 text-white';
      case 'Medium': return 'bg-amber-600 text-white';
      case 'Low': return 'bg-blue-600 text-white';
      default: return 'bg-gray-600 text-white';
    }
  };

  return (
    <div className="space-y-6">
      {/* Overall Assessment */}
      <div className="bg-gradient-to-r from-cricket-primary to-cricket-primary-dark rounded-xl p-6 text-white">
        <h3 className="text-xl font-bold mb-3 flex items-center">
          <span className="mr-3">🎯</span>
          Advanced Technique Assessment
        </h3>
        <p className="text-cricket-primary-light leading-relaxed">
          {feedback.overallAssessment}
        </p>
      </div>

      {/* Areas for Improvement - Enhanced */}
      {feedback.improvements.length > 0 && (
        <div className="bg-white rounded-xl p-6 border border-gray-200 shadow-sm">
          <h3 className="text-xl font-semibold mb-6 flex items-center">
            <span className="mr-3">📐</span>
            Precision Improvements
            <span className="ml-2 text-sm font-normal text-gray-600">
              ({feedback.improvements.length} adjustments identified)
            </span>
          </h3>
          
          <div className="space-y-6">
            {feedback.improvements.map((improvement, index) => (
              <div key={index} className={`rounded-lg border-2 p-6 ${getPriorityColor(improvement.priority)}`}>
                {/* Header with Priority and Values */}
                <div className="flex items-start justify-between mb-4">
                  <div className="flex items-start space-x-3">
                    <span className={`px-3 py-1 rounded-full text-xs font-bold ${getPriorityBadgeColor(improvement.priority)}`}>
                      {improvement.priority} Priority
                    </span>
                    <div>
                      <h4 className={`font-bold text-lg ${getPriorityTextColor(improvement.priority)}`}>
                        {improvement.improvement}
                      </h4>
                      <p className={`text-sm mt-1 ${getPriorityTextColor(improvement.priority)} opacity-75`}>
                        {improvement.category} • {improvement.impact}
                      </p>
                    </div>
                  </div>
                  
                  {/* Angle Comparison */}
                  <div className="text-right">
                    <div className="bg-white rounded-lg p-3 shadow-sm border">
                      <div className="text-xs text-gray-600 mb-1">Current → Target</div>
                      <div className="font-mono text-lg font-bold">
                        <span className="text-red-600">{improvement.currentValue.toFixed(1)}°</span>
                        <span className="text-gray-400 mx-2">→</span>
                        <span className="text-green-600">{improvement.optimalValue.toFixed(1)}°</span>
                      </div>
                      <div className="text-xs text-gray-500 mt-1">
                        Δ {improvement.difference.toFixed(1)}°
                      </div>
                    </div>
                  </div>
                </div>

                {/* Explanation */}
                <div className={`mb-4 p-4 bg-white/70 rounded-lg ${getPriorityTextColor(improvement.priority)}`}>
                  <h5 className="font-semibold mb-2 flex items-center">
                    <span className="mr-2">💡</span>
                    Why This Matters
                  </h5>
                  <p className="text-sm leading-relaxed">{improvement.explanation}</p>
                </div>

                {/* Measurement Target */}
                <div className="mb-4">
                  <div className={`inline-flex items-center px-3 py-2 rounded-lg bg-white/90 ${getPriorityTextColor(improvement.priority)}`}>
                    <span className="mr-2">📏</span>
                    <span className="font-semibold text-sm">{improvement.measurement}</span>
                  </div>
                </div>

                {/* Progressive Steps */}
                {showProgressiveSteps && (
                  <div className={`bg-white/50 rounded-lg p-4 ${getPriorityTextColor(improvement.priority)}`}>
                    <h5 className="font-semibold mb-3 flex items-center">
                      <span className="mr-2">📈</span>
                      Progressive Training Plan
                    </h5>
                    <div className="space-y-2">
                      {improvement.progressiveSteps.map((step, stepIndex) => (
                        <div key={stepIndex} className="flex items-start">
                          <span className="bg-cricket-primary text-white rounded-full w-6 h-6 flex items-center justify-center text-xs font-bold mr-3 mt-0.5 flex-shrink-0">
                            {stepIndex + 1}
                          </span>
                          <span className="text-sm leading-relaxed">{step}</span>
                        </div>
                      ))}
                    </div>
                  </div>
                )}
              </div>
            ))}
          </div>
        </div>
      )}

      {/* Strengths - Enhanced */}
      {feedback.strengths.length > 0 && (
        <div className="bg-green-50 rounded-xl p-6 border border-green-200">
          <h3 className="text-xl font-semibold mb-4 flex items-center text-green-800">
            <span className="mr-3">💪</span>
            Technical Strengths
            <span className="ml-2 text-sm font-normal text-green-600">
              ({feedback.strengths.length} aspects performing well)
            </span>
          </h3>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            {feedback.strengths.map((strength, index) => (
              <div key={index} className="bg-white rounded-lg p-4 border border-green-200">
                <h4 className="font-bold text-green-900 mb-2 flex items-center">
                  <span className="mr-2">✅</span>
                  {strength.aspect}
                </h4>
                <p className="text-green-800 text-sm mb-3">{strength.description}</p>
                <div className="bg-green-100 rounded p-2">
                  <p className="text-green-700 text-xs font-medium">
                    <strong>Keep doing:</strong> {strength.maintain}
                  </p>
                </div>
              </div>
            ))}
          </div>
        </div>
      )}

      {/* Biomechanical Insight */}
      <div className="bg-purple-50 rounded-xl p-6 border border-purple-200">
        <h3 className="text-xl font-semibold mb-4 flex items-center text-purple-800">
          <span className="mr-3">🔬</span>
          Biomechanical Analysis
        </h3>
        <div className="bg-white rounded-lg p-4 border border-purple-200">
          <p className="text-purple-800 leading-relaxed">{feedback.biomechanicalInsight}</p>
        </div>
      </div>

      {/* Practice Recommendations */}
      <div className="bg-blue-50 rounded-xl p-6 border border-blue-200">
        <h3 className="text-xl font-semibold mb-4 flex items-center text-blue-800">
          <span className="mr-3">🎯</span>
          Recommended Practice Drills
        </h3>
        <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
          {feedback.practiceRecommendations.map((rec, index) => (
            <div key={index} className="bg-white rounded-lg p-4 border border-blue-200">
              <h4 className="font-bold text-blue-900 mb-2 flex items-center">
                <span className="bg-blue-600 text-white rounded-full w-6 h-6 flex items-center justify-center text-xs font-bold mr-2">
                  {index + 1}
                </span>
                {rec.drill}
              </h4>
              <p className="text-blue-800 text-sm mb-3">
                <strong>Focus:</strong> {rec.focus}
              </p>
              <div className="bg-blue-100 rounded p-2">
                <p className="text-blue-700 text-xs">
                  <strong>Progression:</strong> {rec.progression}
                </p>
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* Progress Tracking Tip */}
      <div className="bg-yellow-50 border border-yellow-200 rounded-xl p-4">
        <div className="flex items-start">
          <div className="flex-shrink-0">
            <span className="text-yellow-600 text-xl">💡</span>
          </div>
          <div className="ml-3">
            <h4 className="text-yellow-800 font-semibold">Track Your Progress</h4>
            <p className="text-yellow-700 text-sm mt-1">
              Take weekly progress photos from the same angle and compare your joint angles. 
              Small consistent improvements lead to significant technique enhancement over time.
            </p>
          </div>
        </div>
      </div>
    </div>
  );
};

export default AdvancedFeedback;