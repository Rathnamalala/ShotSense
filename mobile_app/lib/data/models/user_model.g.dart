// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => $checkedCreate(
      'UserModel',
      json,
      ($checkedConvert) {
        final val = UserModel(
          id: $checkedConvert('id', (v) => v as String),
          email: $checkedConvert('email', (v) => v as String),
          username: $checkedConvert('username', (v) => v as String),
          firstName: $checkedConvert('first_name', (v) => v as String),
          lastName: $checkedConvert('last_name', (v) => v as String),
          dateOfBirth: $checkedConvert('date_of_birth',
              (v) => v == null ? null : DateTime.parse(v as String)),
          gender: $checkedConvert('gender', (v) => v as String?),
          phone: $checkedConvert('phone', (v) => v as String?),
          country: $checkedConvert('country', (v) => v as String?),
          profileImage: $checkedConvert('profile_image', (v) => v as String?),
          bio: $checkedConvert('bio', (v) => v as String?),
          isActive: $checkedConvert('is_active', (v) => v as bool? ?? true),
          isVerified:
              $checkedConvert('is_verified', (v) => v as bool? ?? false),
          isPremium: $checkedConvert('is_premium', (v) => v as bool? ?? false),
          role: $checkedConvert('role', (v) => v as String),
          cricketProfile: $checkedConvert(
              'cricket_profile',
              (v) => v == null
                  ? null
                  : CricketProfileModel.fromJson(v as Map<String, dynamic>)),
          playerStats: $checkedConvert(
              'player_stats',
              (v) => v == null
                  ? null
                  : PlayerStatsModel.fromJson(v as Map<String, dynamic>)),
          preferences: $checkedConvert(
              'preferences',
              (v) => v == null
                  ? null
                  : PreferencesModel.fromJson(v as Map<String, dynamic>)),
          createdAt: $checkedConvert('created_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
          updatedAt: $checkedConvert('updated_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
          lastLogin: $checkedConvert('last_login',
              (v) => v == null ? null : DateTime.parse(v as String)),
          lastActivity: $checkedConvert('last_activity',
              (v) => v == null ? null : DateTime.parse(v as String)),
        );
        return val;
      },
      fieldKeyMap: const {
        'firstName': 'first_name',
        'lastName': 'last_name',
        'dateOfBirth': 'date_of_birth',
        'profileImage': 'profile_image',
        'isActive': 'is_active',
        'isVerified': 'is_verified',
        'isPremium': 'is_premium',
        'cricketProfile': 'cricket_profile',
        'playerStats': 'player_stats',
        'createdAt': 'created_at',
        'updatedAt': 'updated_at',
        'lastLogin': 'last_login',
        'lastActivity': 'last_activity'
      },
    );

Map<String, dynamic> _$UserModelToJson(UserModel instance) {
  final val = <String, dynamic>{
    'id': instance.id,
    'email': instance.email,
    'username': instance.username,
    'first_name': instance.firstName,
    'last_name': instance.lastName,
  };

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('date_of_birth', instance.dateOfBirth?.toIso8601String());
  writeNotNull('gender', instance.gender);
  writeNotNull('phone', instance.phone);
  writeNotNull('country', instance.country);
  writeNotNull('profile_image', instance.profileImage);
  writeNotNull('bio', instance.bio);
  val['is_active'] = instance.isActive;
  val['is_verified'] = instance.isVerified;
  val['is_premium'] = instance.isPremium;
  val['role'] = instance.role;
  writeNotNull('cricket_profile', instance.cricketProfile?.toJson());
  writeNotNull('player_stats', instance.playerStats?.toJson());
  writeNotNull('preferences', instance.preferences?.toJson());
  writeNotNull('created_at', instance.createdAt?.toIso8601String());
  writeNotNull('updated_at', instance.updatedAt?.toIso8601String());
  writeNotNull('last_login', instance.lastLogin?.toIso8601String());
  writeNotNull('last_activity', instance.lastActivity?.toIso8601String());
  return val;
}

CricketProfileModel _$CricketProfileModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'CricketProfileModel',
      json,
      ($checkedConvert) {
        final val = CricketProfileModel(
          position: $checkedConvert('position', (v) => v as String?),
          battingStyle: $checkedConvert('batting_style', (v) => v as String?),
          bowlingStyle: $checkedConvert('bowling_style', (v) => v as String?),
          yearsPlaying:
              $checkedConvert('years_playing', (v) => (v as num?)?.toInt()),
          teamName: $checkedConvert('team_name', (v) => v as String?),
          coachName: $checkedConvert('coach_name', (v) => v as String?),
          goals: $checkedConvert('goals',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          strengths: $checkedConvert('strengths',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          weaknesses: $checkedConvert('weaknesses',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
        );
        return val;
      },
      fieldKeyMap: const {
        'battingStyle': 'batting_style',
        'bowlingStyle': 'bowling_style',
        'yearsPlaying': 'years_playing',
        'teamName': 'team_name',
        'coachName': 'coach_name'
      },
    );

Map<String, dynamic> _$CricketProfileModelToJson(CricketProfileModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('position', instance.position);
  writeNotNull('batting_style', instance.battingStyle);
  writeNotNull('bowling_style', instance.bowlingStyle);
  writeNotNull('years_playing', instance.yearsPlaying);
  writeNotNull('team_name', instance.teamName);
  writeNotNull('coach_name', instance.coachName);
  writeNotNull('goals', instance.goals);
  writeNotNull('strengths', instance.strengths);
  writeNotNull('weaknesses', instance.weaknesses);
  return val;
}

PlayerStatsModel _$PlayerStatsModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'PlayerStatsModel',
      json,
      ($checkedConvert) {
        final val = PlayerStatsModel(
          totalAnalyses:
              $checkedConvert('total_analyses', (v) => (v as num).toInt()),
          favoriteShots: $checkedConvert('favorite_shots',
              (v) => (v as List<dynamic>).map((e) => e as String).toList()),
          avgTechniqueScore: $checkedConvert(
              'avg_technique_score', (v) => (v as num).toDouble()),
          avgBalanceScore: $checkedConvert(
              'avg_balance_score', (v) => (v as num).toDouble()),
          avgTimingScore:
              $checkedConvert('avg_timing_score', (v) => (v as num).toDouble()),
          avgPowerScore:
              $checkedConvert('avg_power_score', (v) => (v as num).toDouble()),
          avgAccuracyScore: $checkedConvert(
              'avg_accuracy_score', (v) => (v as num).toDouble()),
          overallRating:
              $checkedConvert('overall_rating', (v) => (v as num).toDouble()),
          improvementRate:
              $checkedConvert('improvement_rate', (v) => (v as num).toDouble()),
          lastAnalysisDate: $checkedConvert('last_analysis_date',
              (v) => PlayerStatsModel._parseDateString(v)),
          preferredStance:
              $checkedConvert('preferred_stance', (v) => v as String?),
          playingLevel: $checkedConvert('playing_level', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {
        'totalAnalyses': 'total_analyses',
        'favoriteShots': 'favorite_shots',
        'avgTechniqueScore': 'avg_technique_score',
        'avgBalanceScore': 'avg_balance_score',
        'avgTimingScore': 'avg_timing_score',
        'avgPowerScore': 'avg_power_score',
        'avgAccuracyScore': 'avg_accuracy_score',
        'overallRating': 'overall_rating',
        'improvementRate': 'improvement_rate',
        'lastAnalysisDate': 'last_analysis_date',
        'preferredStance': 'preferred_stance',
        'playingLevel': 'playing_level'
      },
    );

Map<String, dynamic> _$PlayerStatsModelToJson(PlayerStatsModel instance) {
  final val = <String, dynamic>{
    'total_analyses': instance.totalAnalyses,
    'favorite_shots': instance.favoriteShots,
    'avg_technique_score': instance.avgTechniqueScore,
    'avg_balance_score': instance.avgBalanceScore,
    'avg_timing_score': instance.avgTimingScore,
    'avg_power_score': instance.avgPowerScore,
    'avg_accuracy_score': instance.avgAccuracyScore,
    'overall_rating': instance.overallRating,
    'improvement_rate': instance.improvementRate,
  };

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('last_analysis_date',
      PlayerStatsModel._dateToString(instance.lastAnalysisDate));
  writeNotNull('preferred_stance', instance.preferredStance);
  val['playing_level'] = instance.playingLevel;
  return val;
}

PreferencesModel _$PreferencesModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'PreferencesModel',
      json,
      ($checkedConvert) {
        final val = PreferencesModel(
          notificationsEnabled:
              $checkedConvert('notifications_enabled', (v) => v as bool),
          emailNotifications:
              $checkedConvert('email_notifications', (v) => v as bool),
          analysisAutoSave:
              $checkedConvert('analysis_auto_save', (v) => v as bool),
          preferredFeedbackDetail:
              $checkedConvert('preferred_feedback_detail', (v) => v as String),
          theme: $checkedConvert('theme', (v) => v as String),
          language: $checkedConvert('language', (v) => v as String),
          timezone: $checkedConvert('timezone', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {
        'notificationsEnabled': 'notifications_enabled',
        'emailNotifications': 'email_notifications',
        'analysisAutoSave': 'analysis_auto_save',
        'preferredFeedbackDetail': 'preferred_feedback_detail'
      },
    );

Map<String, dynamic> _$PreferencesModelToJson(PreferencesModel instance) =>
    <String, dynamic>{
      'notifications_enabled': instance.notificationsEnabled,
      'email_notifications': instance.emailNotifications,
      'analysis_auto_save': instance.analysisAutoSave,
      'preferred_feedback_detail': instance.preferredFeedbackDetail,
      'theme': instance.theme,
      'language': instance.language,
      'timezone': instance.timezone,
    };
