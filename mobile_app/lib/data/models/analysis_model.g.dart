// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analysis_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalysisModel _$AnalysisModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'AnalysisModel',
      json,
      ($checkedConvert) {
        final val = AnalysisModel(
          id: $checkedConvert('id', (v) => v as String),
          title: $checkedConvert('title', (v) => v as String?),
          description: $checkedConvert('description', (v) => v as String?),
          originalFilename:
              $checkedConvert('original_filename', (v) => v as String?),
          filePath: $checkedConvert('file_path', (v) => v as String?),
          fileUrl: $checkedConvert('file_url', (v) => v as String?),
          fileType: $checkedConvert('file_type', (v) => v as String),
          fileSize: $checkedConvert('file_size', (v) => (v as num?)?.toInt()),
          taskId: $checkedConvert('task_id', (v) => v as String?),
          poseData: $checkedConvert(
              'pose_data',
              (v) => v == null
                  ? null
                  : PoseDataModel.fromJson(v as Map<String, dynamic>)),
          angleAnalysis: $checkedConvert(
              'angle_analysis',
              (v) => v == null
                  ? null
                  : AngleAnalysisModel.fromJson(v as Map<String, dynamic>)),
          shotClassification: $checkedConvert(
              'shot_classification',
              (v) => v == null
                  ? null
                  : ShotClassificationModel.fromJson(
                      v as Map<String, dynamic>)),
          techniqueScores: $checkedConvert(
              'technique_scores',
              (v) => v == null
                  ? null
                  : TechniqueScoresModel.fromJson(v as Map<String, dynamic>)),
          overallScore:
              $checkedConvert('overall_score', (v) => (v as num?)?.toDouble()),
          analysisSummary:
              $checkedConvert('analysis_summary', (v) => v as String?),
          status: $checkedConvert('status', (v) => v as String),
          processingStage:
              $checkedConvert('processing_stage', (v) => v as String?),
          errorMessage: $checkedConvert('error_message', (v) => v as String?),
          retryCount:
              $checkedConvert('retry_count', (v) => (v as num?)?.toInt()),
          processingMetadata: $checkedConvert(
              'processing_metadata',
              (v) => v == null
                  ? null
                  : ProcessingMetadataModel.fromJson(
                      v as Map<String, dynamic>)),
          isFavorite: $checkedConvert('is_favorite', (v) => v as bool),
          isShared: $checkedConvert('is_shared', (v) => v as bool? ?? false),
          shareToken: $checkedConvert('share_token', (v) => v as String?),
          viewCount:
              $checkedConvert('view_count', (v) => (v as num?)?.toInt() ?? 0),
          userFeedback: $checkedConvert('user_feedback', (v) => v as String?),
          userRating:
              $checkedConvert('user_rating', (v) => (v as num?)?.toInt()),
          userNotes: $checkedConvert('user_notes', (v) => v as String?),
          createdAt:
              $checkedConvert('created_at', (v) => DateTime.parse(v as String)),
          updatedAt: $checkedConvert('updated_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
          processedAt: $checkedConvert('processed_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
          lastViewed: $checkedConvert('last_viewed',
              (v) => v == null ? null : DateTime.parse(v as String)),
          geminiFeedback: $checkedConvert(
              'gemini_feedback', (v) => v as Map<String, dynamic>?),
          geminiGeneratedAt: $checkedConvert('gemini_generated_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
          geminiFeedbackVersion:
              $checkedConvert('gemini_feedback_version', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {
        'originalFilename': 'original_filename',
        'filePath': 'file_path',
        'fileUrl': 'file_url',
        'fileType': 'file_type',
        'fileSize': 'file_size',
        'taskId': 'task_id',
        'poseData': 'pose_data',
        'angleAnalysis': 'angle_analysis',
        'shotClassification': 'shot_classification',
        'techniqueScores': 'technique_scores',
        'overallScore': 'overall_score',
        'analysisSummary': 'analysis_summary',
        'processingStage': 'processing_stage',
        'errorMessage': 'error_message',
        'retryCount': 'retry_count',
        'processingMetadata': 'processing_metadata',
        'isFavorite': 'is_favorite',
        'isShared': 'is_shared',
        'shareToken': 'share_token',
        'viewCount': 'view_count',
        'userFeedback': 'user_feedback',
        'userRating': 'user_rating',
        'userNotes': 'user_notes',
        'createdAt': 'created_at',
        'updatedAt': 'updated_at',
        'processedAt': 'processed_at',
        'lastViewed': 'last_viewed',
        'geminiFeedback': 'gemini_feedback',
        'geminiGeneratedAt': 'gemini_generated_at',
        'geminiFeedbackVersion': 'gemini_feedback_version'
      },
    );

Map<String, dynamic> _$AnalysisModelToJson(AnalysisModel instance) {
  final val = <String, dynamic>{
    'id': instance.id,
  };

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('title', instance.title);
  writeNotNull('description', instance.description);
  writeNotNull('original_filename', instance.originalFilename);
  writeNotNull('file_path', instance.filePath);
  writeNotNull('file_url', instance.fileUrl);
  val['file_type'] = instance.fileType;
  writeNotNull('file_size', instance.fileSize);
  writeNotNull('task_id', instance.taskId);
  writeNotNull('pose_data', instance.poseData?.toJson());
  writeNotNull('angle_analysis', instance.angleAnalysis?.toJson());
  writeNotNull('shot_classification', instance.shotClassification?.toJson());
  writeNotNull('technique_scores', instance.techniqueScores?.toJson());
  writeNotNull('overall_score', instance.overallScore);
  writeNotNull('analysis_summary', instance.analysisSummary);
  val['status'] = instance.status;
  writeNotNull('processing_stage', instance.processingStage);
  writeNotNull('error_message', instance.errorMessage);
  writeNotNull('retry_count', instance.retryCount);
  writeNotNull('processing_metadata', instance.processingMetadata?.toJson());
  val['is_favorite'] = instance.isFavorite;
  val['is_shared'] = instance.isShared;
  writeNotNull('share_token', instance.shareToken);
  val['view_count'] = instance.viewCount;
  writeNotNull('user_feedback', instance.userFeedback);
  writeNotNull('user_rating', instance.userRating);
  writeNotNull('user_notes', instance.userNotes);
  val['created_at'] = instance.createdAt.toIso8601String();
  writeNotNull('updated_at', instance.updatedAt?.toIso8601String());
  writeNotNull('processed_at', instance.processedAt?.toIso8601String());
  writeNotNull('last_viewed', instance.lastViewed?.toIso8601String());
  writeNotNull('gemini_feedback', instance.geminiFeedback);
  writeNotNull(
      'gemini_generated_at', instance.geminiGeneratedAt?.toIso8601String());
  writeNotNull('gemini_feedback_version', instance.geminiFeedbackVersion);
  return val;
}

PoseLandmarkModel _$PoseLandmarkModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'PoseLandmarkModel',
      json,
      ($checkedConvert) {
        final val = PoseLandmarkModel(
          x: $checkedConvert('x', (v) => (v as num).toDouble()),
          y: $checkedConvert('y', (v) => (v as num).toDouble()),
          z: $checkedConvert('z', (v) => (v as num).toDouble()),
          visibility:
              $checkedConvert('visibility', (v) => (v as num).toDouble()),
        );
        return val;
      },
    );

Map<String, dynamic> _$PoseLandmarkModelToJson(PoseLandmarkModel instance) =>
    <String, dynamic>{
      'x': instance.x,
      'y': instance.y,
      'z': instance.z,
      'visibility': instance.visibility,
    };

PoseDataModel _$PoseDataModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'PoseDataModel',
      json,
      ($checkedConvert) {
        final val = PoseDataModel(
          nose: $checkedConvert(
              'nose',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          leftEye: $checkedConvert(
              'left_eye',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          rightEye: $checkedConvert(
              'right_eye',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          leftEar: $checkedConvert(
              'left_ear',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          rightEar: $checkedConvert(
              'right_ear',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          leftShoulder: $checkedConvert(
              'left_shoulder',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          rightShoulder: $checkedConvert(
              'right_shoulder',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          leftElbow: $checkedConvert(
              'left_elbow',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          rightElbow: $checkedConvert(
              'right_elbow',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          leftWrist: $checkedConvert(
              'left_wrist',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          rightWrist: $checkedConvert(
              'right_wrist',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          leftHip: $checkedConvert(
              'left_hip',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          rightHip: $checkedConvert(
              'right_hip',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          leftKnee: $checkedConvert(
              'left_knee',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          rightKnee: $checkedConvert(
              'right_knee',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          leftAnkle: $checkedConvert(
              'left_ankle',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          rightAnkle: $checkedConvert(
              'right_ankle',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          leftFoot: $checkedConvert(
              'left_foot',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          rightFoot: $checkedConvert(
              'right_foot',
              (v) => v == null
                  ? null
                  : PoseLandmarkModel.fromJson(v as Map<String, dynamic>)),
          overallConfidence: $checkedConvert(
              'overall_confidence', (v) => (v as num?)?.toDouble()),
          landmarksDetected: $checkedConvert(
              'landmarks_detected', (v) => (v as num?)?.toInt()),
          poseQualityScore: $checkedConvert(
              'pose_quality_score', (v) => (v as num?)?.toDouble()),
        );
        return val;
      },
      fieldKeyMap: const {
        'leftEye': 'left_eye',
        'rightEye': 'right_eye',
        'leftEar': 'left_ear',
        'rightEar': 'right_ear',
        'leftShoulder': 'left_shoulder',
        'rightShoulder': 'right_shoulder',
        'leftElbow': 'left_elbow',
        'rightElbow': 'right_elbow',
        'leftWrist': 'left_wrist',
        'rightWrist': 'right_wrist',
        'leftHip': 'left_hip',
        'rightHip': 'right_hip',
        'leftKnee': 'left_knee',
        'rightKnee': 'right_knee',
        'leftAnkle': 'left_ankle',
        'rightAnkle': 'right_ankle',
        'leftFoot': 'left_foot',
        'rightFoot': 'right_foot',
        'overallConfidence': 'overall_confidence',
        'landmarksDetected': 'landmarks_detected',
        'poseQualityScore': 'pose_quality_score'
      },
    );

Map<String, dynamic> _$PoseDataModelToJson(PoseDataModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('nose', instance.nose?.toJson());
  writeNotNull('left_eye', instance.leftEye?.toJson());
  writeNotNull('right_eye', instance.rightEye?.toJson());
  writeNotNull('left_ear', instance.leftEar?.toJson());
  writeNotNull('right_ear', instance.rightEar?.toJson());
  writeNotNull('left_shoulder', instance.leftShoulder?.toJson());
  writeNotNull('right_shoulder', instance.rightShoulder?.toJson());
  writeNotNull('left_elbow', instance.leftElbow?.toJson());
  writeNotNull('right_elbow', instance.rightElbow?.toJson());
  writeNotNull('left_wrist', instance.leftWrist?.toJson());
  writeNotNull('right_wrist', instance.rightWrist?.toJson());
  writeNotNull('left_hip', instance.leftHip?.toJson());
  writeNotNull('right_hip', instance.rightHip?.toJson());
  writeNotNull('left_knee', instance.leftKnee?.toJson());
  writeNotNull('right_knee', instance.rightKnee?.toJson());
  writeNotNull('left_ankle', instance.leftAnkle?.toJson());
  writeNotNull('right_ankle', instance.rightAnkle?.toJson());
  writeNotNull('left_foot', instance.leftFoot?.toJson());
  writeNotNull('right_foot', instance.rightFoot?.toJson());
  writeNotNull('overall_confidence', instance.overallConfidence);
  writeNotNull('landmarks_detected', instance.landmarksDetected);
  writeNotNull('pose_quality_score', instance.poseQualityScore);
  return val;
}

AngleAnalysisModel _$AngleAnalysisModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'AngleAnalysisModel',
      json,
      ($checkedConvert) {
        final val = AngleAnalysisModel(
          leftShoulderAngle: $checkedConvert(
              'left_shoulder_angle', (v) => (v as num?)?.toDouble()),
          rightShoulderAngle: $checkedConvert(
              'right_shoulder_angle', (v) => (v as num?)?.toDouble()),
          leftElbowAngle: $checkedConvert(
              'left_elbow_angle', (v) => (v as num?)?.toDouble()),
          rightElbowAngle: $checkedConvert(
              'right_elbow_angle', (v) => (v as num?)?.toDouble()),
          spineAngle:
              $checkedConvert('spine_angle', (v) => (v as num?)?.toDouble()),
          headAngle:
              $checkedConvert('head_angle', (v) => (v as num?)?.toDouble()),
          leftHipAngle:
              $checkedConvert('left_hip_angle', (v) => (v as num?)?.toDouble()),
          rightHipAngle: $checkedConvert(
              'right_hip_angle', (v) => (v as num?)?.toDouble()),
          leftKneeAngle: $checkedConvert(
              'left_knee_angle', (v) => (v as num?)?.toDouble()),
          rightKneeAngle: $checkedConvert(
              'right_knee_angle', (v) => (v as num?)?.toDouble()),
          leftAnkleAngle: $checkedConvert(
              'left_ankle_angle', (v) => (v as num?)?.toDouble()),
          rightAnkleAngle: $checkedConvert(
              'right_ankle_angle', (v) => (v as num?)?.toDouble()),
          battingStanceAngle: $checkedConvert(
              'batting_stance_angle', (v) => (v as num?)?.toDouble()),
          batSwingAngle: $checkedConvert(
              'bat_swing_angle', (v) => (v as num?)?.toDouble()),
          weightDistribution: $checkedConvert(
              'weight_distribution', (v) => (v as num?)?.toDouble()),
          balanceScore:
              $checkedConvert('balance_score', (v) => (v as num?)?.toDouble()),
        );
        return val;
      },
      fieldKeyMap: const {
        'leftShoulderAngle': 'left_shoulder_angle',
        'rightShoulderAngle': 'right_shoulder_angle',
        'leftElbowAngle': 'left_elbow_angle',
        'rightElbowAngle': 'right_elbow_angle',
        'spineAngle': 'spine_angle',
        'headAngle': 'head_angle',
        'leftHipAngle': 'left_hip_angle',
        'rightHipAngle': 'right_hip_angle',
        'leftKneeAngle': 'left_knee_angle',
        'rightKneeAngle': 'right_knee_angle',
        'leftAnkleAngle': 'left_ankle_angle',
        'rightAnkleAngle': 'right_ankle_angle',
        'battingStanceAngle': 'batting_stance_angle',
        'batSwingAngle': 'bat_swing_angle',
        'weightDistribution': 'weight_distribution',
        'balanceScore': 'balance_score'
      },
    );

Map<String, dynamic> _$AngleAnalysisModelToJson(AngleAnalysisModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('left_shoulder_angle', instance.leftShoulderAngle);
  writeNotNull('right_shoulder_angle', instance.rightShoulderAngle);
  writeNotNull('left_elbow_angle', instance.leftElbowAngle);
  writeNotNull('right_elbow_angle', instance.rightElbowAngle);
  writeNotNull('spine_angle', instance.spineAngle);
  writeNotNull('head_angle', instance.headAngle);
  writeNotNull('left_hip_angle', instance.leftHipAngle);
  writeNotNull('right_hip_angle', instance.rightHipAngle);
  writeNotNull('left_knee_angle', instance.leftKneeAngle);
  writeNotNull('right_knee_angle', instance.rightKneeAngle);
  writeNotNull('left_ankle_angle', instance.leftAnkleAngle);
  writeNotNull('right_ankle_angle', instance.rightAnkleAngle);
  writeNotNull('batting_stance_angle', instance.battingStanceAngle);
  writeNotNull('bat_swing_angle', instance.batSwingAngle);
  writeNotNull('weight_distribution', instance.weightDistribution);
  writeNotNull('balance_score', instance.balanceScore);
  return val;
}

ShotClassificationModel _$ShotClassificationModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'ShotClassificationModel',
      json,
      ($checkedConvert) {
        final val = ShotClassificationModel(
          predictedShot: $checkedConvert('predicted_shot', (v) => v as String),
          confidence:
              $checkedConvert('confidence', (v) => (v as num).toDouble()),
          shotProbabilities: $checkedConvert(
              'shot_probabilities', (v) => v as Map<String, dynamic>?),
          shotCategory: $checkedConvert('shot_category', (v) => v as String?),
          shotPower: $checkedConvert('shot_power', (v) => v as String?),
          shotDirection: $checkedConvert('shot_direction', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {
        'predictedShot': 'predicted_shot',
        'shotProbabilities': 'shot_probabilities',
        'shotCategory': 'shot_category',
        'shotPower': 'shot_power',
        'shotDirection': 'shot_direction'
      },
    );

Map<String, dynamic> _$ShotClassificationModelToJson(
    ShotClassificationModel instance) {
  final val = <String, dynamic>{
    'predicted_shot': instance.predictedShot,
    'confidence': instance.confidence,
  };

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('shot_probabilities', instance.shotProbabilities);
  writeNotNull('shot_category', instance.shotCategory);
  writeNotNull('shot_power', instance.shotPower);
  writeNotNull('shot_direction', instance.shotDirection);
  return val;
}

TechniqueScoresModel _$TechniqueScoresModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'TechniqueScoresModel',
      json,
      ($checkedConvert) {
        final val = TechniqueScoresModel(
          techniqueScore:
              $checkedConvert('technique_score', (v) => (v as num).toDouble()),
          balanceScore:
              $checkedConvert('balance_score', (v) => (v as num).toDouble()),
          timingScore:
              $checkedConvert('timing_score', (v) => (v as num).toDouble()),
          powerScore:
              $checkedConvert('power_score', (v) => (v as num).toDouble()),
          accuracyScore:
              $checkedConvert('accuracy_score', (v) => (v as num).toDouble()),
          stanceScore:
              $checkedConvert('stance_score', (v) => (v as num?)?.toDouble()),
          footworkScore:
              $checkedConvert('footwork_score', (v) => (v as num?)?.toDouble()),
          batSwingScore: $checkedConvert(
              'bat_swing_score', (v) => (v as num?)?.toDouble()),
          followThroughScore: $checkedConvert(
              'follow_through_score', (v) => (v as num?)?.toDouble()),
          headPositionScore: $checkedConvert(
              'head_position_score', (v) => (v as num?)?.toDouble()),
          overallRating: $checkedConvert('overall_rating', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {
        'techniqueScore': 'technique_score',
        'balanceScore': 'balance_score',
        'timingScore': 'timing_score',
        'powerScore': 'power_score',
        'accuracyScore': 'accuracy_score',
        'stanceScore': 'stance_score',
        'footworkScore': 'footwork_score',
        'batSwingScore': 'bat_swing_score',
        'followThroughScore': 'follow_through_score',
        'headPositionScore': 'head_position_score',
        'overallRating': 'overall_rating'
      },
    );

Map<String, dynamic> _$TechniqueScoresModelToJson(
    TechniqueScoresModel instance) {
  final val = <String, dynamic>{
    'technique_score': instance.techniqueScore,
    'balance_score': instance.balanceScore,
    'timing_score': instance.timingScore,
    'power_score': instance.powerScore,
    'accuracy_score': instance.accuracyScore,
  };

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('stance_score', instance.stanceScore);
  writeNotNull('footwork_score', instance.footworkScore);
  writeNotNull('bat_swing_score', instance.batSwingScore);
  writeNotNull('follow_through_score', instance.followThroughScore);
  writeNotNull('head_position_score', instance.headPositionScore);
  writeNotNull('overall_rating', instance.overallRating);
  return val;
}

ProcessingMetadataModel _$ProcessingMetadataModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'ProcessingMetadataModel',
      json,
      ($checkedConvert) {
        final val = ProcessingMetadataModel(
          processingTime: $checkedConvert(
              'processing_time', (v) => (v as num?)?.toDouble()),
          modelVersion: $checkedConvert('model_version', (v) => v as String?),
          algorithmVersion:
              $checkedConvert('algorithm_version', (v) => v as String?),
          imageQuality: $checkedConvert('image_quality', (v) => v as String?),
          resolution: $checkedConvert('resolution', (v) => v as String?),
          fileSize: $checkedConvert('file_size', (v) => (v as num?)?.toInt()),
          poseDetectionTime: $checkedConvert(
              'pose_detection_time', (v) => (v as num?)?.toDouble()),
          classificationTime: $checkedConvert(
              'classification_time', (v) => (v as num?)?.toDouble()),
          analysisTime:
              $checkedConvert('analysis_time', (v) => (v as num?)?.toDouble()),
        );
        return val;
      },
      fieldKeyMap: const {
        'processingTime': 'processing_time',
        'modelVersion': 'model_version',
        'algorithmVersion': 'algorithm_version',
        'imageQuality': 'image_quality',
        'fileSize': 'file_size',
        'poseDetectionTime': 'pose_detection_time',
        'classificationTime': 'classification_time',
        'analysisTime': 'analysis_time'
      },
    );

Map<String, dynamic> _$ProcessingMetadataModelToJson(
    ProcessingMetadataModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('processing_time', instance.processingTime);
  writeNotNull('model_version', instance.modelVersion);
  writeNotNull('algorithm_version', instance.algorithmVersion);
  writeNotNull('image_quality', instance.imageQuality);
  writeNotNull('resolution', instance.resolution);
  writeNotNull('file_size', instance.fileSize);
  writeNotNull('pose_detection_time', instance.poseDetectionTime);
  writeNotNull('classification_time', instance.classificationTime);
  writeNotNull('analysis_time', instance.analysisTime);
  return val;
}
