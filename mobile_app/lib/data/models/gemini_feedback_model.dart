import 'package:json_annotation/json_annotation.dart';

part 'gemini_feedback_model.g.dart';

/// Gemini AI Feedback Model with collapsible sections
@JsonSerializable(explicitToJson: true)
class GeminiFeedbackModel {
  @JsonKey(name: 'executive_summary')
  final String? executiveSummary;

  @JsonKey(name: 'overall_assessment')
  final OverallAssessmentModel? overallAssessment;

  @JsonKey(name: 'shot_analysis')
  final ShotAnalysisModel? shotAnalysis;

  @JsonKey(name: 'technique_breakdown')
  final TechniqueBreakdownModel? techniqueBreakdown;

  @JsonKey(name: 'biomechanics')
  final BiomechanicsModel? biomechanics;

  @JsonKey(name: 'strengths')
  final List<String>? strengths;

  @JsonKey(name: 'areas_for_improvement')
  final List<ImprovementAreaModel>? areasForImprovement;

  @JsonKey(name: 'personalized_tips')
  final List<PersonalizedTipModel>? personalizedTips;

  @JsonKey(name: 'drill_recommendations')
  final List<DrillRecommendationModel>? drillRecommendations;

  @JsonKey(name: 'professional_comparison')
  final ProfessionalComparisonModel? professionalComparison;

  @JsonKey(name: 'progress_tracking')
  final ProgressTrackingModel? progressTracking;

  @JsonKey(name: 'next_steps')
  final NextStepsModel? nextSteps;

  @JsonKey(name: 'mental_game')
  final MentalGameModel? mentalGame;

  @JsonKey(name: 'equipment_suggestions')
  final List<String>? equipmentSuggestions;

  @JsonKey(name: 'injury_prevention')
  final InjuryPreventionModel? injuryPrevention;

  @JsonKey(name: 'match_situation_advice')
  final MatchSituationAdviceModel? matchSituationAdvice;

  @JsonKey(name: 'generated_at')
  final DateTime? generatedAt;

  @JsonKey(name: 'feedback_version')
  final String? feedbackVersion;

  GeminiFeedbackModel({
    this.executiveSummary,
    this.overallAssessment,
    this.shotAnalysis,
    this.techniqueBreakdown,
    this.biomechanics,
    this.strengths,
    this.areasForImprovement,
    this.personalizedTips,
    this.drillRecommendations,
    this.professionalComparison,
    this.progressTracking,
    this.nextSteps,
    this.mentalGame,
    this.equipmentSuggestions,
    this.injuryPrevention,
    this.matchSituationAdvice,
    this.generatedAt,
    this.feedbackVersion,
  });

  factory GeminiFeedbackModel.fromJson(Map<String, dynamic> json) =>
      _$GeminiFeedbackModelFromJson(json);
  Map<String, dynamic> toJson() => _$GeminiFeedbackModelToJson(this);
}

/// Overall Assessment Model
@JsonSerializable()
class OverallAssessmentModel {
  final String? summary;
  @JsonKey(name: 'skill_level')
  final String? skillLevel;
  @JsonKey(name: 'overall_rating')
  final double? overallRating;
  @JsonKey(name: 'key_highlights')
  final List<String>? keyHighlights;

  OverallAssessmentModel({
    this.summary,
    this.skillLevel,
    this.overallRating,
    this.keyHighlights,
  });

  factory OverallAssessmentModel.fromJson(Map<String, dynamic> json) =>
      _$OverallAssessmentModelFromJson(json);
  Map<String, dynamic> toJson() => _$OverallAssessmentModelToJson(this);
}

/// Shot Analysis Model
@JsonSerializable()
class ShotAnalysisModel {
  @JsonKey(name: 'shot_type')
  final String? shotType;
  @JsonKey(name: 'shot_quality')
  final String? shotQuality;
  final String? description;
  @JsonKey(name: 'execution_score')
  final double? executionScore;
  @JsonKey(name: 'when_to_use')
  final String? whenToUse;
  @JsonKey(name: 'common_mistakes')
  final List<String>? commonMistakes;

  ShotAnalysisModel({
    this.shotType,
    this.shotQuality,
    this.description,
    this.executionScore,
    this.whenToUse,
    this.commonMistakes,
  });

  factory ShotAnalysisModel.fromJson(Map<String, dynamic> json) =>
      _$ShotAnalysisModelFromJson(json);
  Map<String, dynamic> toJson() => _$ShotAnalysisModelToJson(this);
}

/// Technique Breakdown Model
@JsonSerializable(explicitToJson: true)
class TechniqueBreakdownModel {
  final StanceModel? stance;
  final FootworkModel? footwork;
  @JsonKey(name: 'bat_swing')
  final BatSwingModel? batSwing;
  @JsonKey(name: 'body_position')
  final BodyPositionModel? bodyPosition;
  @JsonKey(name: 'follow_through')
  final FollowThroughModel? followThrough;

  TechniqueBreakdownModel({
    this.stance,
    this.footwork,
    this.batSwing,
    this.bodyPosition,
    this.followThrough,
  });

  factory TechniqueBreakdownModel.fromJson(Map<String, dynamic> json) =>
      _$TechniqueBreakdownModelFromJson(json);
  Map<String, dynamic> toJson() => _$TechniqueBreakdownModelToJson(this);
}

/// Stance Model
@JsonSerializable()
class StanceModel {
  final double? score;
  final String? feedback;
  final List<String>? positives;
  final List<String>? improvements;

  StanceModel({
    this.score,
    this.feedback,
    this.positives,
    this.improvements,
  });

  factory StanceModel.fromJson(Map<String, dynamic> json) =>
      _$StanceModelFromJson(json);
  Map<String, dynamic> toJson() => _$StanceModelToJson(this);
}

/// Footwork Model
@JsonSerializable()
class FootworkModel {
  final double? score;
  final String? feedback;
  final List<String>? positives;
  final List<String>? improvements;
  @JsonKey(name: 'movement_quality')
  final String? movementQuality;

  FootworkModel({
    this.score,
    this.feedback,
    this.positives,
    this.improvements,
    this.movementQuality,
  });

  factory FootworkModel.fromJson(Map<String, dynamic> json) =>
      _$FootworkModelFromJson(json);
  Map<String, dynamic> toJson() => _$FootworkModelToJson(this);
}

/// Bat Swing Model
@JsonSerializable()
class BatSwingModel {
  final double? score;
  final String? feedback;
  @JsonKey(name: 'swing_path')
  final String? swingPath;
  @JsonKey(name: 'bat_speed')
  final String? batSpeed;
  final List<String>? positives;
  final List<String>? improvements;

  BatSwingModel({
    this.score,
    this.feedback,
    this.swingPath,
    this.batSpeed,
    this.positives,
    this.improvements,
  });

  factory BatSwingModel.fromJson(Map<String, dynamic> json) =>
      _$BatSwingModelFromJson(json);
  Map<String, dynamic> toJson() => _$BatSwingModelToJson(this);
}

/// Body Position Model
@JsonSerializable()
class BodyPositionModel {
  final double? score;
  final String? feedback;
  @JsonKey(name: 'head_position')
  final String? headPosition;
  final String? balance;
  final List<String>? positives;
  final List<String>? improvements;

  BodyPositionModel({
    this.score,
    this.feedback,
    this.headPosition,
    this.balance,
    this.positives,
    this.improvements,
  });

  factory BodyPositionModel.fromJson(Map<String, dynamic> json) =>
      _$BodyPositionModelFromJson(json);
  Map<String, dynamic> toJson() => _$BodyPositionModelToJson(this);
}

/// Follow Through Model
@JsonSerializable()
class FollowThroughModel {
  final double? score;
  final String? feedback;
  @JsonKey(name: 'completion_quality')
  final String? completionQuality;
  final List<String>? positives;
  final List<String>? improvements;

  FollowThroughModel({
    this.score,
    this.feedback,
    this.completionQuality,
    this.positives,
    this.improvements,
  });

  factory FollowThroughModel.fromJson(Map<String, dynamic> json) =>
      _$FollowThroughModelFromJson(json);
  Map<String, dynamic> toJson() => _$FollowThroughModelToJson(this);
}

/// Biomechanics Model
@JsonSerializable()
class BiomechanicsModel {
  @JsonKey(name: 'weight_transfer')
  final String? weightTransfer;
  @JsonKey(name: 'hip_rotation')
  final String? hipRotation;
  @JsonKey(name: 'shoulder_alignment')
  final String? shoulderAlignment;
  @JsonKey(name: 'kinetic_chain')
  final String? kineticChain;
  @JsonKey(name: 'power_generation')
  final String? powerGeneration;

  BiomechanicsModel({
    this.weightTransfer,
    this.hipRotation,
    this.shoulderAlignment,
    this.kineticChain,
    this.powerGeneration,
  });

  factory BiomechanicsModel.fromJson(Map<String, dynamic> json) =>
      _$BiomechanicsModelFromJson(json);
  Map<String, dynamic> toJson() => _$BiomechanicsModelToJson(this);
}

/// Improvement Area Model
@JsonSerializable()
class ImprovementAreaModel {
  final String? area;
  final String? description;
  final String? priority;
  @JsonKey(name: 'action_steps')
  final List<String>? actionSteps;

  ImprovementAreaModel({
    this.area,
    this.description,
    this.priority,
    this.actionSteps,
  });

  factory ImprovementAreaModel.fromJson(Map<String, dynamic> json) =>
      _$ImprovementAreaModelFromJson(json);
  Map<String, dynamic> toJson() => _$ImprovementAreaModelToJson(this);
}

/// Personalized Tip Model
@JsonSerializable()
class PersonalizedTipModel {
  final String? title;
  final String? description;
  final String? category;
  final String? difficulty;

  PersonalizedTipModel({
    this.title,
    this.description,
    this.category,
    this.difficulty,
  });

  factory PersonalizedTipModel.fromJson(Map<String, dynamic> json) =>
      _$PersonalizedTipModelFromJson(json);
  Map<String, dynamic> toJson() => _$PersonalizedTipModelToJson(this);
}

/// Drill Recommendation Model
@JsonSerializable()
class DrillRecommendationModel {
  final String? name;
  final String? description;
  final String? objective;
  final String? duration;
  final String? difficulty;
  @JsonKey(name: 'equipment_needed')
  final List<String>? equipmentNeeded;
  final List<String>? steps;

  DrillRecommendationModel({
    this.name,
    this.description,
    this.objective,
    this.duration,
    this.difficulty,
    this.equipmentNeeded,
    this.steps,
  });

  factory DrillRecommendationModel.fromJson(Map<String, dynamic> json) =>
      _$DrillRecommendationModelFromJson(json);
  Map<String, dynamic> toJson() => _$DrillRecommendationModelToJson(this);
}

/// Professional Comparison Model
@JsonSerializable()
class ProfessionalComparisonModel {
  @JsonKey(name: 'similar_player')
  final String? similarPlayer;
  final String? similarities;
  @JsonKey(name: 'learning_points')
  final List<String>? learningPoints;
  @JsonKey(name: 'video_references')
  final List<String>? videoReferences;

  ProfessionalComparisonModel({
    this.similarPlayer,
    this.similarities,
    this.learningPoints,
    this.videoReferences,
  });

  factory ProfessionalComparisonModel.fromJson(Map<String, dynamic> json) =>
      _$ProfessionalComparisonModelFromJson(json);
  Map<String, dynamic> toJson() => _$ProfessionalComparisonModelToJson(this);
}

/// Progress Tracking Model
@JsonSerializable()
class ProgressTrackingModel {
  @JsonKey(name: 'previous_score')
  final double? previousScore;
  @JsonKey(name: 'current_score')
  final double? currentScore;
  @JsonKey(name: 'improvement_percentage')
  final double? improvementPercentage;
  final String? trend;
  @JsonKey(name: 'areas_improved')
  final List<String>? areasImproved;
  @JsonKey(name: 'areas_to_focus')
  final List<String>? areasToFocus;

  ProgressTrackingModel({
    this.previousScore,
    this.currentScore,
    this.improvementPercentage,
    this.trend,
    this.areasImproved,
    this.areasToFocus,
  });

  factory ProgressTrackingModel.fromJson(Map<String, dynamic> json) =>
      _$ProgressTrackingModelFromJson(json);
  Map<String, dynamic> toJson() => _$ProgressTrackingModelToJson(this);
}

/// Next Steps Model
@JsonSerializable()
class NextStepsModel {
  @JsonKey(name: 'immediate_focus')
  final List<String>? immediateFocus;
  @JsonKey(name: 'short_term_goals')
  final List<String>? shortTermGoals;
  @JsonKey(name: 'long_term_goals')
  final List<String>? longTermGoals;
  @JsonKey(name: 'practice_plan')
  final String? practicePlan;

  NextStepsModel({
    this.immediateFocus,
    this.shortTermGoals,
    this.longTermGoals,
    this.practicePlan,
  });

  factory NextStepsModel.fromJson(Map<String, dynamic> json) =>
      _$NextStepsModelFromJson(json);
  Map<String, dynamic> toJson() => _$NextStepsModelToJson(this);
}

/// Mental Game Model
@JsonSerializable()
class MentalGameModel {
  @JsonKey(name: 'confidence_tips')
  final List<String>? confidenceTips;
  @JsonKey(name: 'focus_techniques')
  final List<String>? focusTechniques;
  @JsonKey(name: 'pressure_management')
  final String? pressureManagement;
  @JsonKey(name: 'visualization_exercises')
  final List<String>? visualizationExercises;

  MentalGameModel({
    this.confidenceTips,
    this.focusTechniques,
    this.pressureManagement,
    this.visualizationExercises,
  });

  factory MentalGameModel.fromJson(Map<String, dynamic> json) =>
      _$MentalGameModelFromJson(json);
  Map<String, dynamic> toJson() => _$MentalGameModelToJson(this);
}

/// Injury Prevention Model
@JsonSerializable()
class InjuryPreventionModel {
  @JsonKey(name: 'risk_areas')
  final List<String>? riskAreas;
  @JsonKey(name: 'prevention_tips')
  final List<String>? preventionTips;
  @JsonKey(name: 'stretching_exercises')
  final List<String>? stretchingExercises;
  @JsonKey(name: 'strengthening_exercises')
  final List<String>? strengtheningExercises;

  InjuryPreventionModel({
    this.riskAreas,
    this.preventionTips,
    this.stretchingExercises,
    this.strengtheningExercises,
  });

  factory InjuryPreventionModel.fromJson(Map<String, dynamic> json) =>
      _$InjuryPreventionModelFromJson(json);
  Map<String, dynamic> toJson() => _$InjuryPreventionModelToJson(this);
}

/// Match Situation Advice Model
@JsonSerializable()
class MatchSituationAdviceModel {
  @JsonKey(name: 'powerplay_usage')
  final String? powerplayUsage;
  @JsonKey(name: 'middle_overs_strategy')
  final String? middleOversStrategy;
  @JsonKey(name: 'death_overs_execution')
  final String? deathOversExecution;
  @JsonKey(name: 'match_ups')
  final List<String>? matchUps;

  MatchSituationAdviceModel({
    this.powerplayUsage,
    this.middleOversStrategy,
    this.deathOversExecution,
    this.matchUps,
  });

  factory MatchSituationAdviceModel.fromJson(Map<String, dynamic> json) =>
      _$MatchSituationAdviceModelFromJson(json);
  Map<String, dynamic> toJson() => _$MatchSituationAdviceModelToJson(this);
}
