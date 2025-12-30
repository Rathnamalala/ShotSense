import 'package:json_annotation/json_annotation.dart';

part 'analysis_model.g.dart';

/// Main Analysis Model
@JsonSerializable(explicitToJson: true)
class AnalysisModel {
  final String id;
  final String? title;
  final String? description;

  @JsonKey(name: 'original_filename')
  final String? originalFilename;

  @JsonKey(name: 'file_path')
  final String? filePath;

  @JsonKey(name: 'file_url')
  final String? fileUrl;

  @JsonKey(name: 'file_type')
  final String fileType;

  @JsonKey(name: 'file_size')
  final int? fileSize;

  @JsonKey(name: 'task_id')
  final String? taskId;

  @JsonKey(name: 'pose_data')
  final PoseDataModel? poseData;

  @JsonKey(name: 'angle_analysis')
  final AngleAnalysisModel? angleAnalysis;

  @JsonKey(name: 'shot_classification')
  final ShotClassificationModel? shotClassification;

  @JsonKey(name: 'technique_scores')
  final TechniqueScoresModel? techniqueScores;

  @JsonKey(name: 'overall_score')
  final double? overallScore;

  @JsonKey(name: 'analysis_summary')
  final String? analysisSummary;

  final String status;

  @JsonKey(name: 'processing_stage')
  final String? processingStage;

  @JsonKey(name: 'error_message')
  final String? errorMessage;

  @JsonKey(name: 'retry_count')
  final int? retryCount;

  @JsonKey(name: 'processing_metadata')
  final ProcessingMetadataModel? processingMetadata;

  @JsonKey(name: 'is_favorite')
  final bool isFavorite;

  @JsonKey(name: 'is_shared', defaultValue: false)
  final bool isShared;

  @JsonKey(name: 'share_token')
  final String? shareToken;

  @JsonKey(name: 'view_count', defaultValue: 0)
  final int viewCount;

  @JsonKey(name: 'user_feedback')
  final String? userFeedback;

  @JsonKey(name: 'user_rating')
  final int? userRating;

  @JsonKey(name: 'user_notes')
  final String? userNotes;

  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  @JsonKey(name: 'processed_at')
  final DateTime? processedAt;

  @JsonKey(name: 'last_viewed')
  final DateTime? lastViewed;

  @JsonKey(name: 'gemini_feedback')
  final Map<String, dynamic>? geminiFeedback;

  @JsonKey(name: 'gemini_generated_at')
  final DateTime? geminiGeneratedAt;

  @JsonKey(name: 'gemini_feedback_version')
  final String? geminiFeedbackVersion;

  AnalysisModel({
    required this.id,
    this.title,
    this.description,
    this.originalFilename,
    this.filePath,
    this.fileUrl,
    required this.fileType,
    this.fileSize,
    this.taskId,
    this.poseData,
    this.angleAnalysis,
    this.shotClassification,
    this.techniqueScores,
    this.overallScore,
    this.analysisSummary,
    required this.status,
    this.processingStage,
    this.errorMessage,
    this.retryCount,
    this.processingMetadata,
    required this.isFavorite,
    required this.isShared,
    this.shareToken,
    required this.viewCount,
    this.userFeedback,
    this.userRating,
    this.userNotes,
    required this.createdAt,
    this.updatedAt,
    this.processedAt,
    this.lastViewed,
    this.geminiFeedback,
    this.geminiGeneratedAt,
    this.geminiFeedbackVersion,
  });

  /// Check if analysis is completed
  bool get isCompleted => status == 'completed';

  /// Check if analysis is processing
  bool get isProcessing => status == 'processing';

  /// Check if analysis failed
  bool get isFailed => status == 'failed';

  /// Check if analysis is pending
  bool get isPending => status == 'pending';

  /// Get display status
  String get displayStatus {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'processing':
        return 'Processing...';
      case 'completed':
        return 'Completed';
      case 'failed':
        return 'Failed';
      default:
        return status;
    }
  }

  /// Get score rating text
  String get scoreRating {
    if (overallScore == null) return 'N/A';
    if (overallScore! >= 90) return 'Excellent';
    if (overallScore! >= 75) return 'Good';
    if (overallScore! >= 60) return 'Average';
    if (overallScore! >= 40) return 'Below Average';
    return 'Poor';
  }

  /// Get shot type from classification (convenience getter)
  String? get shotType => shotClassification?.predictedShot;

  factory AnalysisModel.fromJson(Map<String, dynamic> json) => _$AnalysisModelFromJson(json);
  Map<String, dynamic> toJson() => _$AnalysisModelToJson(this);

  AnalysisModel copyWith({
    String? id,
    String? title,
    String? description,
    String? originalFilename,
    String? filePath,
    String? fileUrl,
    String? fileType,
    int? fileSize,
    String? taskId,
    PoseDataModel? poseData,
    AngleAnalysisModel? angleAnalysis,
    ShotClassificationModel? shotClassification,
    TechniqueScoresModel? techniqueScores,
    double? overallScore,
    String? analysisSummary,
    String? status,
    String? processingStage,
    String? errorMessage,
    int? retryCount,
    ProcessingMetadataModel? processingMetadata,
    bool? isFavorite,
    bool? isShared,
    String? shareToken,
    int? viewCount,
    String? userFeedback,
    int? userRating,
    String? userNotes,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? processedAt,
    DateTime? lastViewed,
    Map<String, dynamic>? geminiFeedback,
    DateTime? geminiGeneratedAt,
    String? geminiFeedbackVersion,
  }) {
    return AnalysisModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      originalFilename: originalFilename ?? this.originalFilename,
      filePath: filePath ?? this.filePath,
      fileUrl: fileUrl ?? this.fileUrl,
      fileType: fileType ?? this.fileType,
      fileSize: fileSize ?? this.fileSize,
      taskId: taskId ?? this.taskId,
      poseData: poseData ?? this.poseData,
      angleAnalysis: angleAnalysis ?? this.angleAnalysis,
      shotClassification: shotClassification ?? this.shotClassification,
      techniqueScores: techniqueScores ?? this.techniqueScores,
      overallScore: overallScore ?? this.overallScore,
      analysisSummary: analysisSummary ?? this.analysisSummary,
      status: status ?? this.status,
      processingStage: processingStage ?? this.processingStage,
      errorMessage: errorMessage ?? this.errorMessage,
      retryCount: retryCount ?? this.retryCount,
      processingMetadata: processingMetadata ?? this.processingMetadata,
      isFavorite: isFavorite ?? this.isFavorite,
      isShared: isShared ?? this.isShared,
      shareToken: shareToken ?? this.shareToken,
      viewCount: viewCount ?? this.viewCount,
      userFeedback: userFeedback ?? this.userFeedback,
      userRating: userRating ?? this.userRating,
      userNotes: userNotes ?? this.userNotes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      processedAt: processedAt ?? this.processedAt,
      lastViewed: lastViewed ?? this.lastViewed,
      geminiFeedback: geminiFeedback ?? this.geminiFeedback,
      geminiGeneratedAt: geminiGeneratedAt ?? this.geminiGeneratedAt,
      geminiFeedbackVersion: geminiFeedbackVersion ?? this.geminiFeedbackVersion,
    );
  }
}

/// Pose Landmark Model
@JsonSerializable()
class PoseLandmarkModel {
  final double x;
  final double y;
  final double z;
  final double visibility;

  PoseLandmarkModel({
    required this.x,
    required this.y,
    required this.z,
    required this.visibility,
  });

  factory PoseLandmarkModel.fromJson(Map<String, dynamic> json) => _$PoseLandmarkModelFromJson(json);
  Map<String, dynamic> toJson() => _$PoseLandmarkModelToJson(this);
}

/// Pose Data Model
@JsonSerializable(explicitToJson: true)
class PoseDataModel {
  // Head and face
  final PoseLandmarkModel? nose;
  @JsonKey(name: 'left_eye')
  final PoseLandmarkModel? leftEye;
  @JsonKey(name: 'right_eye')
  final PoseLandmarkModel? rightEye;
  @JsonKey(name: 'left_ear')
  final PoseLandmarkModel? leftEar;
  @JsonKey(name: 'right_ear')
  final PoseLandmarkModel? rightEar;

  // Upper body
  @JsonKey(name: 'left_shoulder')
  final PoseLandmarkModel? leftShoulder;
  @JsonKey(name: 'right_shoulder')
  final PoseLandmarkModel? rightShoulder;
  @JsonKey(name: 'left_elbow')
  final PoseLandmarkModel? leftElbow;
  @JsonKey(name: 'right_elbow')
  final PoseLandmarkModel? rightElbow;
  @JsonKey(name: 'left_wrist')
  final PoseLandmarkModel? leftWrist;
  @JsonKey(name: 'right_wrist')
  final PoseLandmarkModel? rightWrist;

  // Core
  @JsonKey(name: 'left_hip')
  final PoseLandmarkModel? leftHip;
  @JsonKey(name: 'right_hip')
  final PoseLandmarkModel? rightHip;

  // Lower body
  @JsonKey(name: 'left_knee')
  final PoseLandmarkModel? leftKnee;
  @JsonKey(name: 'right_knee')
  final PoseLandmarkModel? rightKnee;
  @JsonKey(name: 'left_ankle')
  final PoseLandmarkModel? leftAnkle;
  @JsonKey(name: 'right_ankle')
  final PoseLandmarkModel? rightAnkle;
  @JsonKey(name: 'left_foot')
  final PoseLandmarkModel? leftFoot;
  @JsonKey(name: 'right_foot')
  final PoseLandmarkModel? rightFoot;

  // Quality metrics
  @JsonKey(name: 'overall_confidence')
  final double? overallConfidence;
  @JsonKey(name: 'landmarks_detected')
  final int? landmarksDetected;
  @JsonKey(name: 'pose_quality_score')
  final double? poseQualityScore;

  PoseDataModel({
    this.nose,
    this.leftEye,
    this.rightEye,
    this.leftEar,
    this.rightEar,
    this.leftShoulder,
    this.rightShoulder,
    this.leftElbow,
    this.rightElbow,
    this.leftWrist,
    this.rightWrist,
    this.leftHip,
    this.rightHip,
    this.leftKnee,
    this.rightKnee,
    this.leftAnkle,
    this.rightAnkle,
    this.leftFoot,
    this.rightFoot,
    this.overallConfidence,
    this.landmarksDetected,
    this.poseQualityScore,
  });

  factory PoseDataModel.fromJson(Map<String, dynamic> json) => _$PoseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$PoseDataModelToJson(this);
}

/// Angle Analysis Model
@JsonSerializable()
class AngleAnalysisModel {
  // Upper body angles
  @JsonKey(name: 'left_shoulder_angle')
  final double? leftShoulderAngle;
  @JsonKey(name: 'right_shoulder_angle')
  final double? rightShoulderAngle;
  @JsonKey(name: 'left_elbow_angle')
  final double? leftElbowAngle;
  @JsonKey(name: 'right_elbow_angle')
  final double? rightElbowAngle;
  @JsonKey(name: 'spine_angle')
  final double? spineAngle;
  @JsonKey(name: 'head_angle')
  final double? headAngle;

  // Lower body angles
  @JsonKey(name: 'left_hip_angle')
  final double? leftHipAngle;
  @JsonKey(name: 'right_hip_angle')
  final double? rightHipAngle;
  @JsonKey(name: 'left_knee_angle')
  final double? leftKneeAngle;
  @JsonKey(name: 'right_knee_angle')
  final double? rightKneeAngle;
  @JsonKey(name: 'left_ankle_angle')
  final double? leftAnkleAngle;
  @JsonKey(name: 'right_ankle_angle')
  final double? rightAnkleAngle;

  // Cricket-specific angles
  @JsonKey(name: 'batting_stance_angle')
  final double? battingStanceAngle;
  @JsonKey(name: 'bat_swing_angle')
  final double? batSwingAngle;
  @JsonKey(name: 'weight_distribution')
  final double? weightDistribution;
  @JsonKey(name: 'balance_score')
  final double? balanceScore;

  AngleAnalysisModel({
    this.leftShoulderAngle,
    this.rightShoulderAngle,
    this.leftElbowAngle,
    this.rightElbowAngle,
    this.spineAngle,
    this.headAngle,
    this.leftHipAngle,
    this.rightHipAngle,
    this.leftKneeAngle,
    this.rightKneeAngle,
    this.leftAnkleAngle,
    this.rightAnkleAngle,
    this.battingStanceAngle,
    this.batSwingAngle,
    this.weightDistribution,
    this.balanceScore,
  });

  factory AngleAnalysisModel.fromJson(Map<String, dynamic> json) => _$AngleAnalysisModelFromJson(json);
  Map<String, dynamic> toJson() => _$AngleAnalysisModelToJson(this);
}

/// Shot Classification Model
@JsonSerializable()
class ShotClassificationModel {
  @JsonKey(name: 'predicted_shot')
  final String predictedShot;

  final double confidence;

  @JsonKey(name: 'shot_probabilities')
  final Map<String, dynamic>? shotProbabilities;

  @JsonKey(name: 'shot_category')
  final String? shotCategory;

  @JsonKey(name: 'shot_power')
  final String? shotPower;

  @JsonKey(name: 'shot_direction')
  final String? shotDirection;

  ShotClassificationModel({
    required this.predictedShot,
    required this.confidence,
    this.shotProbabilities,
    this.shotCategory,
    this.shotPower,
    this.shotDirection,
  });

  /// Get formatted confidence percentage
  String get confidencePercentage => '${(confidence * 100).toStringAsFixed(1)}%';

  /// Get shot category display name
  String get shotCategoryDisplay {
    return shotCategory?.replaceAll('_', ' ') ?? 'Unknown';
  }

  factory ShotClassificationModel.fromJson(Map<String, dynamic> json) => _$ShotClassificationModelFromJson(json);
  Map<String, dynamic> toJson() => _$ShotClassificationModelToJson(this);
}

/// Technique Scores Model
@JsonSerializable()
class TechniqueScoresModel {
  @JsonKey(name: 'technique_score')
  final double techniqueScore;

  @JsonKey(name: 'balance_score')
  final double balanceScore;

  @JsonKey(name: 'timing_score')
  final double timingScore;

  @JsonKey(name: 'power_score')
  final double powerScore;

  @JsonKey(name: 'accuracy_score')
  final double accuracyScore;

  // Component scores
  @JsonKey(name: 'stance_score')
  final double? stanceScore;

  @JsonKey(name: 'footwork_score')
  final double? footworkScore;

  @JsonKey(name: 'bat_swing_score')
  final double? batSwingScore;

  @JsonKey(name: 'follow_through_score')
  final double? followThroughScore;

  @JsonKey(name: 'head_position_score')
  final double? headPositionScore;

  @JsonKey(name: 'overall_rating')
  final String? overallRating;

  TechniqueScoresModel({
    required this.techniqueScore,
    required this.balanceScore,
    required this.timingScore,
    required this.powerScore,
    required this.accuracyScore,
    this.stanceScore,
    this.footworkScore,
    this.batSwingScore,
    this.followThroughScore,
    this.headPositionScore,
    this.overallRating,
  });

  /// Calculate average of all main scores
  double get averageScore {
    return (techniqueScore + balanceScore + timingScore + powerScore + accuracyScore) / 5;
  }

  factory TechniqueScoresModel.fromJson(Map<String, dynamic> json) => _$TechniqueScoresModelFromJson(json);
  Map<String, dynamic> toJson() => _$TechniqueScoresModelToJson(this);
}

/// Processing Metadata Model
@JsonSerializable()
class ProcessingMetadataModel {
  @JsonKey(name: 'processing_time')
  final double? processingTime;

  @JsonKey(name: 'model_version')
  final String? modelVersion;

  @JsonKey(name: 'algorithm_version')
  final String? algorithmVersion;

  @JsonKey(name: 'image_quality')
  final String? imageQuality;

  final String? resolution;

  @JsonKey(name: 'file_size')
  final int? fileSize;

  @JsonKey(name: 'pose_detection_time')
  final double? poseDetectionTime;

  @JsonKey(name: 'classification_time')
  final double? classificationTime;

  @JsonKey(name: 'analysis_time')
  final double? analysisTime;

  ProcessingMetadataModel({
    this.processingTime,
    this.modelVersion,
    this.algorithmVersion,
    this.imageQuality,
    this.resolution,
    this.fileSize,
    this.poseDetectionTime,
    this.classificationTime,
    this.analysisTime,
  });

  factory ProcessingMetadataModel.fromJson(Map<String, dynamic> json) => _$ProcessingMetadataModelFromJson(json);
  Map<String, dynamic> toJson() => _$ProcessingMetadataModelToJson(this);
}
