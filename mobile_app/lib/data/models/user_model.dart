import 'package:json_annotation/json_annotation.dart';
import 'package:intl/intl.dart';

part 'user_model.g.dart';

/// User model matching backend User schema
@JsonSerializable(explicitToJson: true)
class UserModel {
  final String id;
  final String email;
  final String username;

  @JsonKey(name: 'first_name')
  final String firstName;

  @JsonKey(name: 'last_name')
  final String lastName;

  @JsonKey(name: 'date_of_birth')
  final DateTime? dateOfBirth;

  final String? gender;
  final String? phone;
  final String? country;

  @JsonKey(name: 'profile_image')
  final String? profileImage;

  final String? bio;

  @JsonKey(name: 'is_active', defaultValue: true)
  final bool isActive;

  @JsonKey(name: 'is_verified', defaultValue: false)
  final bool isVerified;

  @JsonKey(name: 'is_premium', defaultValue: false)
  final bool isPremium;

  final String role;

  @JsonKey(name: 'cricket_profile')
  final CricketProfileModel? cricketProfile;

  @JsonKey(name: 'player_stats')
  final PlayerStatsModel? playerStats;

  final PreferencesModel? preferences;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  @JsonKey(name: 'last_login')
  final DateTime? lastLogin;

  @JsonKey(name: 'last_activity')
  final DateTime? lastActivity;

  UserModel({
    required this.id,
    required this.email,
    required this.username,
    required this.firstName,
    required this.lastName,
    this.dateOfBirth,
    this.gender,
    this.phone,
    this.country,
    this.profileImage,
    this.bio,
    required this.isActive,
    required this.isVerified,
    required this.isPremium,
    required this.role,
    this.cricketProfile,
    this.playerStats,
    this.preferences,
    this.createdAt,
    this.updatedAt,
    this.lastLogin,
    this.lastActivity,
  });

  /// Full name getter
  String get fullName => '$firstName $lastName';

  /// Check if user is coach
  bool get isCoach => role == 'coach';

  /// Check if user is admin
  bool get isAdmin => role == 'admin';

  /// Check if user is player
  bool get isPlayer => role == 'player';

  /// JSON serialization
  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  /// Copy with method for immutability
  UserModel copyWith({
    String? id,
    String? email,
    String? username,
    String? firstName,
    String? lastName,
    DateTime? dateOfBirth,
    String? gender,
    String? phone,
    String? country,
    String? profileImage,
    String? bio,
    bool? isActive,
    bool? isVerified,
    bool? isPremium,
    String? role,
    CricketProfileModel? cricketProfile,
    PlayerStatsModel? playerStats,
    PreferencesModel? preferences,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLogin,
    DateTime? lastActivity,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      phone: phone ?? this.phone,
      country: country ?? this.country,
      profileImage: profileImage ?? this.profileImage,
      bio: bio ?? this.bio,
      isActive: isActive ?? this.isActive,
      isVerified: isVerified ?? this.isVerified,
      isPremium: isPremium ?? this.isPremium,
      role: role ?? this.role,
      cricketProfile: cricketProfile ?? this.cricketProfile,
      playerStats: playerStats ?? this.playerStats,
      preferences: preferences ?? this.preferences,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLogin: lastLogin ?? this.lastLogin,
      lastActivity: lastActivity ?? this.lastActivity,
    );
  }
}

/// Cricket Profile Model
@JsonSerializable()
class CricketProfileModel {
  final String? position;

  @JsonKey(name: 'batting_style')
  final String? battingStyle;

  @JsonKey(name: 'bowling_style')
  final String? bowlingStyle;

  @JsonKey(name: 'years_playing')
  final int? yearsPlaying;

  @JsonKey(name: 'team_name')
  final String? teamName;

  @JsonKey(name: 'coach_name')
  final String? coachName;

  final List<String>? goals;
  final List<String>? strengths;
  final List<String>? weaknesses;

  CricketProfileModel({
    this.position,
    this.battingStyle,
    this.bowlingStyle,
    this.yearsPlaying,
    this.teamName,
    this.coachName,
    this.goals,
    this.strengths,
    this.weaknesses,
  });

  factory CricketProfileModel.fromJson(Map<String, dynamic> json) => _$CricketProfileModelFromJson(json);
  Map<String, dynamic> toJson() => _$CricketProfileModelToJson(this);
}

/// Player Statistics Model
@JsonSerializable()
class PlayerStatsModel {
  @JsonKey(name: 'total_analyses')
  final int totalAnalyses;

  @JsonKey(name: 'favorite_shots')
  final List<String> favoriteShots;

  @JsonKey(name: 'avg_technique_score')
  final double avgTechniqueScore;

  @JsonKey(name: 'avg_balance_score')
  final double avgBalanceScore;

  @JsonKey(name: 'avg_timing_score')
  final double avgTimingScore;

  @JsonKey(name: 'avg_power_score')
  final double avgPowerScore;

  @JsonKey(name: 'avg_accuracy_score')
  final double avgAccuracyScore;

  @JsonKey(name: 'overall_rating')
  final double overallRating;

  @JsonKey(name: 'improvement_rate')
  final double improvementRate;

  @JsonKey(
    name: 'last_analysis_date',
    fromJson: _parseDateString,
    toJson: _dateToString,
  )
  final DateTime? lastAnalysisDate;

  @JsonKey(name: 'preferred_stance')
  final String? preferredStance;

  @JsonKey(name: 'playing_level')
  final String playingLevel;

  PlayerStatsModel({
    required this.totalAnalyses,
    required this.favoriteShots,
    required this.avgTechniqueScore,
    required this.avgBalanceScore,
    required this.avgTimingScore,
    required this.avgPowerScore,
    required this.avgAccuracyScore,
    required this.overallRating,
    required this.improvementRate,
    this.lastAnalysisDate,
    this.preferredStance,
    required this.playingLevel,
  });

  /// Custom date parser to handle multiple date formats
  static DateTime? _parseDateString(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;

    final dateStr = value.toString();

    try {
      // Try parsing as ISO 8601 first
      return DateTime.parse(dateStr);
    } catch (e) {
      try {
        // Try parsing HTTP date format (e.g., "Thu, 16 Oct 2025 08:01:58 GMT")
        final httpDateFormat = DateFormat('EEE, dd MMM yyyy HH:mm:ss');
        return httpDateFormat.parse(dateStr.replaceAll(' GMT', ''));
      } catch (e2) {
        // If all parsing fails, return null
        return null;
      }
    }
  }

  /// Convert DateTime to string for JSON
  static String? _dateToString(DateTime? date) {
    return date?.toIso8601String();
  }

  factory PlayerStatsModel.fromJson(Map<String, dynamic> json) => _$PlayerStatsModelFromJson(json);
  Map<String, dynamic> toJson() => _$PlayerStatsModelToJson(this);
}

/// User Preferences Model
@JsonSerializable()
class PreferencesModel {
  @JsonKey(name: 'notifications_enabled')
  final bool notificationsEnabled;

  @JsonKey(name: 'email_notifications')
  final bool emailNotifications;

  @JsonKey(name: 'analysis_auto_save')
  final bool analysisAutoSave;

  @JsonKey(name: 'preferred_feedback_detail')
  final String preferredFeedbackDetail;

  final String theme;
  final String language;
  final String timezone;

  PreferencesModel({
    required this.notificationsEnabled,
    required this.emailNotifications,
    required this.analysisAutoSave,
    required this.preferredFeedbackDetail,
    required this.theme,
    required this.language,
    required this.timezone,
  });

  factory PreferencesModel.fromJson(Map<String, dynamic> json) => _$PreferencesModelFromJson(json);
  Map<String, dynamic> toJson() => _$PreferencesModelToJson(this);
}
