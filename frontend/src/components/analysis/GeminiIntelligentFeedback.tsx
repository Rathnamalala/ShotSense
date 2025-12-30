import React, { useState, useEffect } from 'react';
import { apiClient } from '../../services/api';

interface GeminiIntelligentFeedbackProps {
  analysisId: string;
}

interface GeminiFeedback {
  overall_assessment?: {
    summary: string;
    technical_level: string;
    key_strength: string;
    key_weakness: string;
    readiness_score: number;
  };
  visual_analysis?: {
    what_i_see: string;
    shot_phase: string;
    bat_path: string;
    body_mechanics: string;
    notable_details: string[];
  };
  biomechanical_breakdown?: {
    kinetic_chain?: any;
    power_generation?: {
      efficiency_score: number;
      sources: string[];
      improvement_potential: string;
    };
    balance_stability?: any;
  };
  angle_by_angle_intelligent_analysis?: any[];
  technique_priorities?: any[];
  personalized_coaching_plan?: {
    immediate_focus: string[];
    '30_day_plan': any;
    practice_structure?: any;
  };
  progress_intelligence?: any;
  motivational_coaching?: {
    genuine_praise: string;
    encouraging_message: string;
    realistic_expectations: string;
    mental_game_tip: string;
  };
  safety_considerations?: any[];
  equipment_recommendations?: any[];
  metadata?: {
    model: string;
    generated_at: string;
  };
  fallback?: boolean;
  error?: string;
}

const GeminiIntelligentFeedback: React.FC<GeminiIntelligentFeedbackProps> = ({ analysisId }) => {
  const [feedback, setFeedback] = useState<GeminiFeedback | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  // Track which sections are expanded
  const [expandedSections, setExpandedSections] = useState<Set<string>>(new Set());

  const toggleSection = (section: string) => {
    setExpandedSections(prev => {
      const newSet = new Set(prev);
      if (newSet.has(section)) {
        newSet.delete(section);
      } else {
        newSet.add(section);
      }
      return newSet;
    });
  };

  useEffect(() => {
    loadGeminiFeedback();
  }, [analysisId]);

  const loadGeminiFeedback = async () => {
    try {
      setLoading(true);
      setError(null);

      // Gemini AI processing can take 30-60 seconds, so we need a longer timeout
      const response = await apiClient.get(`/api/analysis/${analysisId}/gemini-feedback`, {
        timeout: 120000, // 2 minutes timeout for AI processing
      });

      if (response.data.success) {
        setFeedback(response.data.feedback);
      } else {
        setError(response.data.message || 'Failed to load AI feedback');
      }
    } catch (err: any) {
      console.error('Gemini feedback error:', err);
      setError(err.response?.data?.message || err.message || 'Failed to load AI coaching feedback');
    } finally {
      setLoading(false);
    }
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center p-12 bg-gradient-to-br from-blue-50 to-purple-50 rounded-2xl">
        <div className="text-center">
          <div className="animate-spin rounded-full h-16 w-16 border-b-4 border-cricket-primary mx-auto mb-4"></div>
          <p className="text-lg font-semibold text-gray-700">AI Coach is analyzing your technique...</p>
          <p className="text-sm text-gray-500 mt-2">This may take 30-60 seconds for first-time analysis</p>
          <div className="mt-4 flex items-center justify-center space-x-2">
            <div className="w-2 h-2 bg-cricket-primary rounded-full animate-bounce" style={{ animationDelay: '0ms' }}></div>
            <div className="w-2 h-2 bg-cricket-primary rounded-full animate-bounce" style={{ animationDelay: '150ms' }}></div>
            <div className="w-2 h-2 bg-cricket-primary rounded-full animate-bounce" style={{ animationDelay: '300ms' }}></div>
          </div>
        </div>
      </div>
    );
  }

  if (error) {
    return (
      <div className="bg-red-50 border-2 border-red-200 rounded-2xl p-6">
        <div className="flex items-start">
          <div className="flex-shrink-0">
            <span className="text-3xl">⚠️</span>
          </div>
          <div className="ml-4 flex-1">
            <h3 className="text-lg font-semibold text-red-800 mb-2">AI Feedback Unavailable</h3>
            <p className="text-red-700 mb-4">{error}</p>
            <button
              onClick={loadGeminiFeedback}
              className="bg-red-600 text-white px-4 py-2 rounded-lg hover:bg-red-700 transition-colors"
            >
              Try Again
            </button>
          </div>
        </div>
      </div>
    );
  }

  if (!feedback || feedback.fallback) {
    return (
      <div className="bg-yellow-50 border-2 border-yellow-200 rounded-2xl p-6">
        <div className="flex items-start">
          <span className="text-3xl mr-4">ℹ️</span>
          <div>
            <h3 className="text-lg font-semibold text-yellow-800 mb-2">AI Feedback Temporarily Unavailable</h3>
            <p className="text-yellow-700 mb-2">{feedback?.error || 'Advanced AI feedback is not available right now.'}</p>
            <p className="text-sm text-yellow-600">The basic analysis is still available in the other tabs.</p>
          </div>
        </div>
      </div>
    );
  }

  const getPriorityColor = (priority: string) => {
    switch (priority) {
      case 1: return 'border-red-300 bg-red-50';
      case 2: return 'border-amber-300 bg-amber-50';
      case 3: return 'border-blue-300 bg-blue-50';
      default: return 'border-gray-300 bg-gray-50';
    }
  };

  const getPriorityBadge = (priority: number) => {
    const colors = {
      1: 'bg-red-600 text-white',
      2: 'bg-amber-600 text-white',
      3: 'bg-blue-600 text-white',
    };
    return colors[priority as keyof typeof colors] || 'bg-gray-600 text-white';
  };

  const getQualityColor = (quality: string) => {
    switch (quality.toLowerCase()) {
      case 'excellent': return 'text-green-700 bg-green-100';
      case 'good': return 'text-blue-700 bg-blue-100';
      case 'needs work': return 'text-yellow-700 bg-yellow-100';
      case 'poor': return 'text-red-700 bg-red-100';
      default: return 'text-gray-700 bg-gray-100';
    }
  };

  // Helper to get first 2 sentences
  const getFirstTwoSentences = (text: string): string => {
    if (!text) return '';
    const sentences = text.match(/[^.!?]+[.!?]+/g) || [];
    return sentences.slice(0, 2).join(' ').trim();
  };

  return (
    <div className="space-y-4">
      {/* Overall Assessment */}
      {feedback.overall_assessment && (
        <div className="bg-white rounded-2xl shadow-lg border border-gray-200 overflow-hidden">
          <button
            onClick={() => toggleSection('overall')}
            className="w-full flex items-center justify-between p-6 hover:bg-gray-50 transition-colors"
          >
            <div className="flex items-center">
              <span className="text-3xl mr-3">🎯</span>
              <h2 className="text-xl font-bold text-gray-900">Performance Assessment</h2>
            </div>
            <span className="text-2xl text-gray-600">{expandedSections.has('overall') ? '−' : '+'}</span>
          </button>
          {expandedSections.has('overall') && (
            <div className="px-6 pb-6">
              <div className="bg-gray-50 rounded-lg p-4">
                <p className="text-gray-800 leading-relaxed">
                  {getFirstTwoSentences(feedback.overall_assessment.summary)}
                </p>
              </div>
            </div>
          )}
        </div>
      )}

      {/* Visual Analysis */}
      {feedback.visual_analysis && (
        <div className="bg-white rounded-2xl shadow-lg border border-gray-200 overflow-hidden">
          <button
            onClick={() => toggleSection('visual')}
            className="w-full flex items-center justify-between p-6 hover:bg-gray-50 transition-colors"
          >
            <div className="flex items-center">
              <span className="text-3xl mr-3">👁️</span>
              <h3 className="text-xl font-bold text-gray-900">Visual Observation</h3>
            </div>
            <span className="text-2xl text-gray-600">{expandedSections.has('visual') ? '−' : '+'}</span>
          </button>
          {expandedSections.has('visual') && (
            <div className="px-6 pb-6">
              <div className="bg-gray-50 rounded-lg p-4">
                <p className="text-gray-800 leading-relaxed">{getFirstTwoSentences(feedback.visual_analysis.what_i_see)}</p>
              </div>
            </div>
          )}
        </div>
      )}

      {/* Biomechanical Breakdown */}
      {feedback.biomechanical_breakdown?.power_generation && (
        <div className="bg-white rounded-2xl shadow-lg border border-gray-200 overflow-hidden">
          <button
            onClick={() => toggleSection('power')}
            className="w-full flex items-center justify-between p-6 hover:bg-gray-50 transition-colors"
          >
            <div className="flex items-center">
              <span className="text-3xl mr-3">⚙️</span>
              <h3 className="text-xl font-bold text-gray-900">Power Analysis</h3>
            </div>
            <span className="text-2xl text-gray-600">{expandedSections.has('power') ? '−' : '+'}</span>
          </button>
          {expandedSections.has('power') && (
            <div className="px-6 pb-6">
              <div className="bg-gray-50 rounded-lg p-4">
                <p className="text-gray-800 leading-relaxed">
                  {getFirstTwoSentences(feedback.biomechanical_breakdown.power_generation.improvement_potential)}
                </p>
              </div>
            </div>
          )}
        </div>
      )}

      {/* Angle Analysis */}
      {feedback.angle_by_angle_intelligent_analysis && feedback.angle_by_angle_intelligent_analysis.length > 0 && (
        <div className="bg-white rounded-2xl shadow-lg border border-gray-200 overflow-hidden">
          <button
            onClick={() => toggleSection('angles')}
            className="w-full flex items-center justify-between p-6 hover:bg-gray-50 transition-colors"
          >
            <div className="flex items-center">
              <span className="text-3xl mr-3">📐</span>
              <h3 className="text-xl font-bold text-gray-900">Key Angles</h3>
            </div>
            <span className="text-2xl text-gray-600">{expandedSections.has('angles') ? '−' : '+'}</span>
          </button>
          {expandedSections.has('angles') && (
            <div className="px-6 pb-6">
              <div className="space-y-4">
                {feedback.angle_by_angle_intelligent_analysis.slice(0, 2).map((angle, idx) => (
                  <div key={idx} className="bg-gray-50 rounded-lg p-4">
                    <div className="flex justify-between items-start mb-2">
                      <h4 className="font-bold text-gray-900">{angle.joint}</h4>
                      <span className="text-2xl font-mono font-bold text-gray-900">{angle.measured_angle}°</span>
                    </div>
                    <p className="text-gray-800 text-sm leading-relaxed">
                      {getFirstTwoSentences(angle.contextual_assessment)}
                    </p>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      )}

      {/* Technique Priorities */}
      {feedback.technique_priorities && feedback.technique_priorities.length > 0 && (
        <div className="bg-white rounded-2xl shadow-lg border border-gray-200 overflow-hidden">
          <button
            onClick={() => toggleSection('focus')}
            className="w-full flex items-center justify-between p-6 hover:bg-gray-50 transition-colors"
          >
            <div className="flex items-center">
              <span className="text-3xl mr-3">🎯</span>
              <h3 className="text-xl font-bold text-gray-900">Focus Areas</h3>
            </div>
            <span className="text-2xl text-gray-600">{expandedSections.has('focus') ? '−' : '+'}</span>
          </button>
          {expandedSections.has('focus') && (
            <div className="px-6 pb-6">
              <div className="space-y-4">
                {feedback.technique_priorities.slice(0, 2).map((priority, idx) => (
                  <div key={idx} className="bg-gray-50 rounded-lg p-4">
                    <h4 className="font-bold text-gray-900 mb-2">{priority.category}</h4>
                    <p className="text-gray-800 text-sm leading-relaxed">
                      {getFirstTwoSentences(priority.why_it_matters)}
                    </p>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      )}

      {/* Coaching Plan */}
      {feedback.personalized_coaching_plan?.immediate_focus && feedback.personalized_coaching_plan.immediate_focus.length > 0 && (
        <div className="bg-white rounded-2xl shadow-lg border border-gray-200 overflow-hidden">
          <button
            onClick={() => toggleSection('practice')}
            className="w-full flex items-center justify-between p-6 hover:bg-gray-50 transition-colors"
          >
            <div className="flex items-center">
              <span className="text-3xl mr-3">📅</span>
              <h3 className="text-xl font-bold text-gray-900">Practice Focus</h3>
            </div>
            <span className="text-2xl text-gray-600">{expandedSections.has('practice') ? '−' : '+'}</span>
          </button>
          {expandedSections.has('practice') && (
            <div className="px-6 pb-6">
              <div className="bg-gray-50 rounded-lg p-4">
                <p className="text-gray-800 leading-relaxed">
                  {feedback.personalized_coaching_plan.immediate_focus.slice(0, 2).join('. ') + '.'}
                </p>
              </div>
            </div>
          )}
        </div>
      )}

      {/* Motivational Coaching */}
      {feedback.motivational_coaching?.encouraging_message && (
        <div className="bg-white rounded-2xl shadow-lg border border-gray-200 overflow-hidden">
          <button
            onClick={() => toggleSection('encouragement')}
            className="w-full flex items-center justify-between p-6 hover:bg-gray-50 transition-colors"
          >
            <div className="flex items-center">
              <span className="text-3xl mr-3">💚</span>
              <h3 className="text-xl font-bold text-gray-900">Encouragement</h3>
            </div>
            <span className="text-2xl text-gray-600">{expandedSections.has('encouragement') ? '−' : '+'}</span>
          </button>
          {expandedSections.has('encouragement') && (
            <div className="px-6 pb-6">
              <div className="bg-gray-50 rounded-lg p-4">
                <p className="text-gray-800 leading-relaxed">
                  {getFirstTwoSentences(feedback.motivational_coaching.encouraging_message)}
                </p>
              </div>
            </div>
          )}
        </div>
      )}

      {/* Safety Considerations */}
      {feedback.safety_considerations && feedback.safety_considerations.length > 0 && (
        <div className="bg-white rounded-2xl shadow-lg border border-gray-200 overflow-hidden">
          <button
            onClick={() => toggleSection('safety')}
            className="w-full flex items-center justify-between p-6 hover:bg-gray-50 transition-colors"
          >
            <div className="flex items-center">
              <span className="text-3xl mr-3">🛡️</span>
              <h3 className="text-xl font-bold text-gray-900">Safety Note</h3>
            </div>
            <span className="text-2xl text-gray-600">{expandedSections.has('safety') ? '−' : '+'}</span>
          </button>
          {expandedSections.has('safety') && (
            <div className="px-6 pb-6">
              <div className="bg-gray-50 rounded-lg p-4">
                <p className="text-gray-800 leading-relaxed">
                  {getFirstTwoSentences(feedback.safety_considerations[0]?.explanation || '')}
                </p>
              </div>
            </div>
          )}
        </div>
      )}

      {/* Equipment */}
      {feedback.equipment_recommendations && feedback.equipment_recommendations.length > 0 && (
        <div className="bg-white rounded-2xl shadow-lg border border-gray-200 overflow-hidden">
          <button
            onClick={() => toggleSection('equipment')}
            className="w-full flex items-center justify-between p-6 hover:bg-gray-50 transition-colors"
          >
            <div className="flex items-center">
              <span className="text-3xl mr-3">🏏</span>
              <h3 className="text-xl font-bold text-gray-900">Equipment</h3>
            </div>
            <span className="text-2xl text-gray-600">{expandedSections.has('equipment') ? '−' : '+'}</span>
          </button>
          {expandedSections.has('equipment') && (
            <div className="px-6 pb-6">
              <div className="bg-gray-50 rounded-lg p-4">
                <p className="text-gray-800 leading-relaxed">
                  {getFirstTwoSentences(feedback.equipment_recommendations[0]?.suggestion || '')}
                </p>
              </div>
            </div>
          )}
        </div>
      )}
    </div>
  );
};

export default GeminiIntelligentFeedback;
