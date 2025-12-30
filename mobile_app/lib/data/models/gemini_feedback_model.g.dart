// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gemini_feedback_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GeminiFeedbackModel _$GeminiFeedbackModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'GeminiFeedbackModel',
      json,
      ($checkedConvert) {
        final val = GeminiFeedbackModel(
          executiveSummary:
              $checkedConvert('executive_summary', (v) => v as String?),
          overallAssessment: $checkedConvert(
              'overall_assessment',
              (v) => v == null
                  ? null
                  : OverallAssessmentModel.fromJson(v as Map<String, dynamic>)),
          shotAnalysis: $checkedConvert(
              'shot_analysis',
              (v) => v == null
                  ? null
                  : ShotAnalysisModel.fromJson(v as Map<String, dynamic>)),
          techniqueBreakdown: $checkedConvert(
              'technique_breakdown',
              (v) => v == null
                  ? null
                  : TechniqueBreakdownModel.fromJson(
                      v as Map<String, dynamic>)),
          biomechanics: $checkedConvert(
              'biomechanics',
              (v) => v == null
                  ? null
                  : BiomechanicsModel.fromJson(v as Map<String, dynamic>)),
          strengths: $checkedConvert('strengths',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          areasForImprovement: $checkedConvert(
              'areas_for_improvement',
              (v) => (v as List<dynamic>?)
                  ?.map((e) =>
                      ImprovementAreaModel.fromJson(e as Map<String, dynamic>))
                  .toList()),
          personalizedTips: $checkedConvert(
              'personalized_tips',
              (v) => (v as List<dynamic>?)
                  ?.map((e) =>
                      PersonalizedTipModel.fromJson(e as Map<String, dynamic>))
                  .toList()),
          drillRecommendations: $checkedConvert(
              'drill_recommendations',
              (v) => (v as List<dynamic>?)
                  ?.map((e) => DrillRecommendationModel.fromJson(
                      e as Map<String, dynamic>))
                  .toList()),
          professionalComparison: $checkedConvert(
              'professional_comparison',
              (v) => v == null
                  ? null
                  : ProfessionalComparisonModel.fromJson(
                      v as Map<String, dynamic>)),
          progressTracking: $checkedConvert(
              'progress_tracking',
              (v) => v == null
                  ? null
                  : ProgressTrackingModel.fromJson(v as Map<String, dynamic>)),
          nextSteps: $checkedConvert(
              'next_steps',
              (v) => v == null
                  ? null
                  : NextStepsModel.fromJson(v as Map<String, dynamic>)),
          mentalGame: $checkedConvert(
              'mental_game',
              (v) => v == null
                  ? null
                  : MentalGameModel.fromJson(v as Map<String, dynamic>)),
          equipmentSuggestions: $checkedConvert('equipment_suggestions',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          injuryPrevention: $checkedConvert(
              'injury_prevention',
              (v) => v == null
                  ? null
                  : InjuryPreventionModel.fromJson(v as Map<String, dynamic>)),
          matchSituationAdvice: $checkedConvert(
              'match_situation_advice',
              (v) => v == null
                  ? null
                  : MatchSituationAdviceModel.fromJson(
                      v as Map<String, dynamic>)),
          generatedAt: $checkedConvert('generated_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
          feedbackVersion:
              $checkedConvert('feedback_version', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {
        'executiveSummary': 'executive_summary',
        'overallAssessment': 'overall_assessment',
        'shotAnalysis': 'shot_analysis',
        'techniqueBreakdown': 'technique_breakdown',
        'areasForImprovement': 'areas_for_improvement',
        'personalizedTips': 'personalized_tips',
        'drillRecommendations': 'drill_recommendations',
        'professionalComparison': 'professional_comparison',
        'progressTracking': 'progress_tracking',
        'nextSteps': 'next_steps',
        'mentalGame': 'mental_game',
        'equipmentSuggestions': 'equipment_suggestions',
        'injuryPrevention': 'injury_prevention',
        'matchSituationAdvice': 'match_situation_advice',
        'generatedAt': 'generated_at',
        'feedbackVersion': 'feedback_version'
      },
    );

Map<String, dynamic> _$GeminiFeedbackModelToJson(GeminiFeedbackModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('executive_summary', instance.executiveSummary);
  writeNotNull('overall_assessment', instance.overallAssessment?.toJson());
  writeNotNull('shot_analysis', instance.shotAnalysis?.toJson());
  writeNotNull('technique_breakdown', instance.techniqueBreakdown?.toJson());
  writeNotNull('biomechanics', instance.biomechanics?.toJson());
  writeNotNull('strengths', instance.strengths);
  writeNotNull('areas_for_improvement',
      instance.areasForImprovement?.map((e) => e.toJson()).toList());
  writeNotNull('personalized_tips',
      instance.personalizedTips?.map((e) => e.toJson()).toList());
  writeNotNull('drill_recommendations',
      instance.drillRecommendations?.map((e) => e.toJson()).toList());
  writeNotNull(
      'professional_comparison', instance.professionalComparison?.toJson());
  writeNotNull('progress_tracking', instance.progressTracking?.toJson());
  writeNotNull('next_steps', instance.nextSteps?.toJson());
  writeNotNull('mental_game', instance.mentalGame?.toJson());
  writeNotNull('equipment_suggestions', instance.equipmentSuggestions);
  writeNotNull('injury_prevention', instance.injuryPrevention?.toJson());
  writeNotNull(
      'match_situation_advice', instance.matchSituationAdvice?.toJson());
  writeNotNull('generated_at', instance.generatedAt?.toIso8601String());
  writeNotNull('feedback_version', instance.feedbackVersion);
  return val;
}

OverallAssessmentModel _$OverallAssessmentModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'OverallAssessmentModel',
      json,
      ($checkedConvert) {
        final val = OverallAssessmentModel(
          summary: $checkedConvert('summary', (v) => v as String?),
          skillLevel: $checkedConvert('skill_level', (v) => v as String?),
          overallRating:
              $checkedConvert('overall_rating', (v) => (v as num?)?.toDouble()),
          keyHighlights: $checkedConvert('key_highlights',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
        );
        return val;
      },
      fieldKeyMap: const {
        'skillLevel': 'skill_level',
        'overallRating': 'overall_rating',
        'keyHighlights': 'key_highlights'
      },
    );

Map<String, dynamic> _$OverallAssessmentModelToJson(
    OverallAssessmentModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('summary', instance.summary);
  writeNotNull('skill_level', instance.skillLevel);
  writeNotNull('overall_rating', instance.overallRating);
  writeNotNull('key_highlights', instance.keyHighlights);
  return val;
}

ShotAnalysisModel _$ShotAnalysisModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ShotAnalysisModel',
      json,
      ($checkedConvert) {
        final val = ShotAnalysisModel(
          shotType: $checkedConvert('shot_type', (v) => v as String?),
          shotQuality: $checkedConvert('shot_quality', (v) => v as String?),
          description: $checkedConvert('description', (v) => v as String?),
          executionScore: $checkedConvert(
              'execution_score', (v) => (v as num?)?.toDouble()),
          whenToUse: $checkedConvert('when_to_use', (v) => v as String?),
          commonMistakes: $checkedConvert('common_mistakes',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
        );
        return val;
      },
      fieldKeyMap: const {
        'shotType': 'shot_type',
        'shotQuality': 'shot_quality',
        'executionScore': 'execution_score',
        'whenToUse': 'when_to_use',
        'commonMistakes': 'common_mistakes'
      },
    );

Map<String, dynamic> _$ShotAnalysisModelToJson(ShotAnalysisModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('shot_type', instance.shotType);
  writeNotNull('shot_quality', instance.shotQuality);
  writeNotNull('description', instance.description);
  writeNotNull('execution_score', instance.executionScore);
  writeNotNull('when_to_use', instance.whenToUse);
  writeNotNull('common_mistakes', instance.commonMistakes);
  return val;
}

TechniqueBreakdownModel _$TechniqueBreakdownModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'TechniqueBreakdownModel',
      json,
      ($checkedConvert) {
        final val = TechniqueBreakdownModel(
          stance: $checkedConvert(
              'stance',
              (v) => v == null
                  ? null
                  : StanceModel.fromJson(v as Map<String, dynamic>)),
          footwork: $checkedConvert(
              'footwork',
              (v) => v == null
                  ? null
                  : FootworkModel.fromJson(v as Map<String, dynamic>)),
          batSwing: $checkedConvert(
              'bat_swing',
              (v) => v == null
                  ? null
                  : BatSwingModel.fromJson(v as Map<String, dynamic>)),
          bodyPosition: $checkedConvert(
              'body_position',
              (v) => v == null
                  ? null
                  : BodyPositionModel.fromJson(v as Map<String, dynamic>)),
          followThrough: $checkedConvert(
              'follow_through',
              (v) => v == null
                  ? null
                  : FollowThroughModel.fromJson(v as Map<String, dynamic>)),
        );
        return val;
      },
      fieldKeyMap: const {
        'batSwing': 'bat_swing',
        'bodyPosition': 'body_position',
        'followThrough': 'follow_through'
      },
    );

Map<String, dynamic> _$TechniqueBreakdownModelToJson(
    TechniqueBreakdownModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('stance', instance.stance?.toJson());
  writeNotNull('footwork', instance.footwork?.toJson());
  writeNotNull('bat_swing', instance.batSwing?.toJson());
  writeNotNull('body_position', instance.bodyPosition?.toJson());
  writeNotNull('follow_through', instance.followThrough?.toJson());
  return val;
}

StanceModel _$StanceModelFromJson(Map<String, dynamic> json) => $checkedCreate(
      'StanceModel',
      json,
      ($checkedConvert) {
        final val = StanceModel(
          score: $checkedConvert('score', (v) => (v as num?)?.toDouble()),
          feedback: $checkedConvert('feedback', (v) => v as String?),
          positives: $checkedConvert('positives',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          improvements: $checkedConvert('improvements',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
        );
        return val;
      },
    );

Map<String, dynamic> _$StanceModelToJson(StanceModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('score', instance.score);
  writeNotNull('feedback', instance.feedback);
  writeNotNull('positives', instance.positives);
  writeNotNull('improvements', instance.improvements);
  return val;
}

FootworkModel _$FootworkModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'FootworkModel',
      json,
      ($checkedConvert) {
        final val = FootworkModel(
          score: $checkedConvert('score', (v) => (v as num?)?.toDouble()),
          feedback: $checkedConvert('feedback', (v) => v as String?),
          positives: $checkedConvert('positives',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          improvements: $checkedConvert('improvements',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          movementQuality:
              $checkedConvert('movement_quality', (v) => v as String?),
        );
        return val;
      },
    );

Map<String, dynamic> _$FootworkModelToJson(FootworkModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('score', instance.score);
  writeNotNull('feedback', instance.feedback);
  writeNotNull('positives', instance.positives);
  writeNotNull('improvements', instance.improvements);
  writeNotNull('movement_quality', instance.movementQuality);
  return val;
}

BatSwingModel _$BatSwingModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'BatSwingModel',
      json,
      ($checkedConvert) {
        final val = BatSwingModel(
          score: $checkedConvert('score', (v) => (v as num?)?.toDouble()),
          feedback: $checkedConvert('feedback', (v) => v as String?),
          swingPath: $checkedConvert('swing_path', (v) => v as String?),
          batSpeed: $checkedConvert('bat_speed', (v) => v as String?),
          positives: $checkedConvert('positives',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          improvements: $checkedConvert('improvements',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
        );
        return val;
      },
      fieldKeyMap: const {'swingPath': 'swing_path', 'batSpeed': 'bat_speed'},
    );

Map<String, dynamic> _$BatSwingModelToJson(BatSwingModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('score', instance.score);
  writeNotNull('feedback', instance.feedback);
  writeNotNull('swing_path', instance.swingPath);
  writeNotNull('bat_speed', instance.batSpeed);
  writeNotNull('positives', instance.positives);
  writeNotNull('improvements', instance.improvements);
  return val;
}

BodyPositionModel _$BodyPositionModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'BodyPositionModel',
      json,
      ($checkedConvert) {
        final val = BodyPositionModel(
          score: $checkedConvert('score', (v) => (v as num?)?.toDouble()),
          feedback: $checkedConvert('feedback', (v) => v as String?),
          headPosition: $checkedConvert('head_position', (v) => v as String?),
          balance: $checkedConvert('balance', (v) => v as String?),
          positives: $checkedConvert('positives',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          improvements: $checkedConvert('improvements',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
        );
        return val;
      },
      fieldKeyMap: const {'headPosition': 'head_position'},
    );

Map<String, dynamic> _$BodyPositionModelToJson(BodyPositionModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('score', instance.score);
  writeNotNull('feedback', instance.feedback);
  writeNotNull('head_position', instance.headPosition);
  writeNotNull('balance', instance.balance);
  writeNotNull('positives', instance.positives);
  writeNotNull('improvements', instance.improvements);
  return val;
}

FollowThroughModel _$FollowThroughModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'FollowThroughModel',
      json,
      ($checkedConvert) {
        final val = FollowThroughModel(
          score: $checkedConvert('score', (v) => (v as num?)?.toDouble()),
          feedback: $checkedConvert('feedback', (v) => v as String?),
          completionQuality:
              $checkedConvert('completion_quality', (v) => v as String?),
          positives: $checkedConvert('positives',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          improvements: $checkedConvert('improvements',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
        );
        return val;
      },
      fieldKeyMap: const {'completionQuality': 'completion_quality'},
    );

Map<String, dynamic> _$FollowThroughModelToJson(FollowThroughModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('score', instance.score);
  writeNotNull('feedback', instance.feedback);
  writeNotNull('completion_quality', instance.completionQuality);
  writeNotNull('positives', instance.positives);
  writeNotNull('improvements', instance.improvements);
  return val;
}

BiomechanicsModel _$BiomechanicsModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'BiomechanicsModel',
      json,
      ($checkedConvert) {
        final val = BiomechanicsModel(
          weightTransfer:
              $checkedConvert('weight_transfer', (v) => v as String?),
          hipRotation: $checkedConvert('hip_rotation', (v) => v as String?),
          shoulderAlignment:
              $checkedConvert('shoulder_alignment', (v) => v as String?),
          kineticChain: $checkedConvert('kinetic_chain', (v) => v as String?),
          powerGeneration:
              $checkedConvert('power_generation', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {
        'weightTransfer': 'weight_transfer',
        'hipRotation': 'hip_rotation',
        'shoulderAlignment': 'shoulder_alignment',
        'kineticChain': 'kinetic_chain',
        'powerGeneration': 'power_generation'
      },
    );

Map<String, dynamic> _$BiomechanicsModelToJson(BiomechanicsModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('weight_transfer', instance.weightTransfer);
  writeNotNull('hip_rotation', instance.hipRotation);
  writeNotNull('shoulder_alignment', instance.shoulderAlignment);
  writeNotNull('kinetic_chain', instance.kineticChain);
  writeNotNull('power_generation', instance.powerGeneration);
  return val;
}

ImprovementAreaModel _$ImprovementAreaModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'ImprovementAreaModel',
      json,
      ($checkedConvert) {
        final val = ImprovementAreaModel(
          area: $checkedConvert('area', (v) => v as String?),
          description: $checkedConvert('description', (v) => v as String?),
          priority: $checkedConvert('priority', (v) => v as String?),
          actionSteps: $checkedConvert('action_steps',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
        );
        return val;
      },
      fieldKeyMap: const {'actionSteps': 'action_steps'},
    );

Map<String, dynamic> _$ImprovementAreaModelToJson(
    ImprovementAreaModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('area', instance.area);
  writeNotNull('description', instance.description);
  writeNotNull('priority', instance.priority);
  writeNotNull('action_steps', instance.actionSteps);
  return val;
}

PersonalizedTipModel _$PersonalizedTipModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'PersonalizedTipModel',
      json,
      ($checkedConvert) {
        final val = PersonalizedTipModel(
          title: $checkedConvert('title', (v) => v as String?),
          description: $checkedConvert('description', (v) => v as String?),
          category: $checkedConvert('category', (v) => v as String?),
          difficulty: $checkedConvert('difficulty', (v) => v as String?),
        );
        return val;
      },
    );

Map<String, dynamic> _$PersonalizedTipModelToJson(
    PersonalizedTipModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('title', instance.title);
  writeNotNull('description', instance.description);
  writeNotNull('category', instance.category);
  writeNotNull('difficulty', instance.difficulty);
  return val;
}

DrillRecommendationModel _$DrillRecommendationModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'DrillRecommendationModel',
      json,
      ($checkedConvert) {
        final val = DrillRecommendationModel(
          name: $checkedConvert('name', (v) => v as String?),
          description: $checkedConvert('description', (v) => v as String?),
          objective: $checkedConvert('objective', (v) => v as String?),
          duration: $checkedConvert('duration', (v) => v as String?),
          difficulty: $checkedConvert('difficulty', (v) => v as String?),
          equipmentNeeded: $checkedConvert('equipment_needed',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          steps: $checkedConvert('steps',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
        );
        return val;
      },
      fieldKeyMap: const {'equipmentNeeded': 'equipment_needed'},
    );

Map<String, dynamic> _$DrillRecommendationModelToJson(
    DrillRecommendationModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('name', instance.name);
  writeNotNull('description', instance.description);
  writeNotNull('objective', instance.objective);
  writeNotNull('duration', instance.duration);
  writeNotNull('difficulty', instance.difficulty);
  writeNotNull('equipment_needed', instance.equipmentNeeded);
  writeNotNull('steps', instance.steps);
  return val;
}

ProfessionalComparisonModel _$ProfessionalComparisonModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'ProfessionalComparisonModel',
      json,
      ($checkedConvert) {
        final val = ProfessionalComparisonModel(
          similarPlayer: $checkedConvert('similar_player', (v) => v as String?),
          similarities: $checkedConvert('similarities', (v) => v as String?),
          learningPoints: $checkedConvert('learning_points',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          videoReferences: $checkedConvert('video_references',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
        );
        return val;
      },
      fieldKeyMap: const {
        'similarPlayer': 'similar_player',
        'learningPoints': 'learning_points',
        'videoReferences': 'video_references'
      },
    );

Map<String, dynamic> _$ProfessionalComparisonModelToJson(
    ProfessionalComparisonModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('similar_player', instance.similarPlayer);
  writeNotNull('similarities', instance.similarities);
  writeNotNull('learning_points', instance.learningPoints);
  writeNotNull('video_references', instance.videoReferences);
  return val;
}

ProgressTrackingModel _$ProgressTrackingModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'ProgressTrackingModel',
      json,
      ($checkedConvert) {
        final val = ProgressTrackingModel(
          previousScore:
              $checkedConvert('previous_score', (v) => (v as num?)?.toDouble()),
          currentScore:
              $checkedConvert('current_score', (v) => (v as num?)?.toDouble()),
          improvementPercentage: $checkedConvert(
              'improvement_percentage', (v) => (v as num?)?.toDouble()),
          trend: $checkedConvert('trend', (v) => v as String?),
          areasImproved: $checkedConvert('areas_improved',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          areasToFocus: $checkedConvert('areas_to_focus',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
        );
        return val;
      },
      fieldKeyMap: const {
        'previousScore': 'previous_score',
        'currentScore': 'current_score',
        'improvementPercentage': 'improvement_percentage',
        'areasImproved': 'areas_improved',
        'areasToFocus': 'areas_to_focus'
      },
    );

Map<String, dynamic> _$ProgressTrackingModelToJson(
    ProgressTrackingModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('previous_score', instance.previousScore);
  writeNotNull('current_score', instance.currentScore);
  writeNotNull('improvement_percentage', instance.improvementPercentage);
  writeNotNull('trend', instance.trend);
  writeNotNull('areas_improved', instance.areasImproved);
  writeNotNull('areas_to_focus', instance.areasToFocus);
  return val;
}

NextStepsModel _$NextStepsModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'NextStepsModel',
      json,
      ($checkedConvert) {
        final val = NextStepsModel(
          immediateFocus: $checkedConvert('immediate_focus',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          shortTermGoals: $checkedConvert('short_term_goals',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          longTermGoals: $checkedConvert('long_term_goals',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          practicePlan: $checkedConvert('practice_plan', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {
        'immediateFocus': 'immediate_focus',
        'shortTermGoals': 'short_term_goals',
        'longTermGoals': 'long_term_goals',
        'practicePlan': 'practice_plan'
      },
    );

Map<String, dynamic> _$NextStepsModelToJson(NextStepsModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('immediate_focus', instance.immediateFocus);
  writeNotNull('short_term_goals', instance.shortTermGoals);
  writeNotNull('long_term_goals', instance.longTermGoals);
  writeNotNull('practice_plan', instance.practicePlan);
  return val;
}

MentalGameModel _$MentalGameModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'MentalGameModel',
      json,
      ($checkedConvert) {
        final val = MentalGameModel(
          confidenceTips: $checkedConvert('confidence_tips',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          focusTechniques: $checkedConvert('focus_techniques',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          pressureManagement:
              $checkedConvert('pressure_management', (v) => v as String?),
          visualizationExercises: $checkedConvert('visualization_exercises',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
        );
        return val;
      },
      fieldKeyMap: const {
        'confidenceTips': 'confidence_tips',
        'focusTechniques': 'focus_techniques',
        'pressureManagement': 'pressure_management',
        'visualizationExercises': 'visualization_exercises'
      },
    );

Map<String, dynamic> _$MentalGameModelToJson(MentalGameModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('confidence_tips', instance.confidenceTips);
  writeNotNull('focus_techniques', instance.focusTechniques);
  writeNotNull('pressure_management', instance.pressureManagement);
  writeNotNull('visualization_exercises', instance.visualizationExercises);
  return val;
}

InjuryPreventionModel _$InjuryPreventionModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'InjuryPreventionModel',
      json,
      ($checkedConvert) {
        final val = InjuryPreventionModel(
          riskAreas: $checkedConvert('risk_areas',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          preventionTips: $checkedConvert('prevention_tips',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          stretchingExercises: $checkedConvert('stretching_exercises',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          strengtheningExercises: $checkedConvert('strengthening_exercises',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
        );
        return val;
      },
      fieldKeyMap: const {
        'riskAreas': 'risk_areas',
        'preventionTips': 'prevention_tips',
        'stretchingExercises': 'stretching_exercises',
        'strengtheningExercises': 'strengthening_exercises'
      },
    );

Map<String, dynamic> _$InjuryPreventionModelToJson(
    InjuryPreventionModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('risk_areas', instance.riskAreas);
  writeNotNull('prevention_tips', instance.preventionTips);
  writeNotNull('stretching_exercises', instance.stretchingExercises);
  writeNotNull('strengthening_exercises', instance.strengtheningExercises);
  return val;
}

MatchSituationAdviceModel _$MatchSituationAdviceModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'MatchSituationAdviceModel',
      json,
      ($checkedConvert) {
        final val = MatchSituationAdviceModel(
          powerplayUsage:
              $checkedConvert('powerplay_usage', (v) => v as String?),
          middleOversStrategy:
              $checkedConvert('middle_overs_strategy', (v) => v as String?),
          deathOversExecution:
              $checkedConvert('death_overs_execution', (v) => v as String?),
          matchUps: $checkedConvert('match_ups',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
        );
        return val;
      },
      fieldKeyMap: const {
        'powerplayUsage': 'powerplay_usage',
        'middleOversStrategy': 'middle_overs_strategy',
        'deathOversExecution': 'death_overs_execution',
        'matchUps': 'match_ups'
      },
    );

Map<String, dynamic> _$MatchSituationAdviceModelToJson(
    MatchSituationAdviceModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('powerplay_usage', instance.powerplayUsage);
  writeNotNull('middle_overs_strategy', instance.middleOversStrategy);
  writeNotNull('death_overs_execution', instance.deathOversExecution);
  writeNotNull('match_ups', instance.matchUps);
  return val;
}
