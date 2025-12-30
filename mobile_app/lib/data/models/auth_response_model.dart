import 'package:json_annotation/json_annotation.dart';
import 'user_model.dart';

part 'auth_response_model.g.dart';

/// Authentication Response Model
@JsonSerializable(explicitToJson: true)
class AuthResponseModel {
  final bool success;
  final String message;

  @JsonKey(name: 'access_token')
  final String? accessToken;

  @JsonKey(name: 'refresh_token')
  final String? refreshToken;

  final UserModel? user;

  AuthResponseModel({
    required this.success,
    required this.message,
    this.accessToken,
    this.refreshToken,
    this.user,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    // Handle both response formats:
    // 1. Tokens at root level
    // 2. Tokens inside user object (backend format)

    final userJson = json['user'] as Map<String, dynamic>?;
    String? accessToken = json['access_token'] as String?;
    String? refreshToken = json['refresh_token'] as String?;

    // If tokens are in user object, extract them
    if (userJson != null) {
      accessToken ??= userJson['access_token'] as String?;
      refreshToken ??= userJson['refresh_token'] as String?;
    }

    return AuthResponseModel(
      success: json['success'] as bool,
      message: json['message'] as String,
      accessToken: accessToken,
      refreshToken: refreshToken,
      user: userJson != null ? UserModel.fromJson(userJson) : null,
    );
  }

  Map<String, dynamic> toJson() => _$AuthResponseModelToJson(this);

  /// Check if authentication was successful
  bool get isAuthenticated => success && accessToken != null && user != null;
}

/// Login Request Model
@JsonSerializable()
class LoginRequestModel {
  final String email;
  final String password;

  @JsonKey(name: 'remember_me')
  final bool? rememberMe;

  LoginRequestModel({
    required this.email,
    required this.password,
    this.rememberMe,
  });

  factory LoginRequestModel.fromJson(Map<String, dynamic> json) => _$LoginRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$LoginRequestModelToJson(this);
}

/// Register Request Model
@JsonSerializable()
class RegisterRequestModel {
  final String email;
  final String username;
  final String password;

  @JsonKey(name: 'first_name')
  final String firstName;

  @JsonKey(name: 'last_name')
  final String lastName;

  final String? phone;
  final String? country;

  @JsonKey(name: 'batting_style')
  final String? battingStyle;

  @JsonKey(name: 'playing_level')
  final String? playingLevel;

  RegisterRequestModel({
    required this.email,
    required this.username,
    required this.password,
    required this.firstName,
    required this.lastName,
    this.phone,
    this.country,
    this.battingStyle,
    this.playingLevel,
  });

  factory RegisterRequestModel.fromJson(Map<String, dynamic> json) => _$RegisterRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$RegisterRequestModelToJson(this);
}

/// Token Refresh Request Model
@JsonSerializable()
class RefreshTokenRequestModel {
  @JsonKey(name: 'refresh_token')
  final String refreshToken;

  RefreshTokenRequestModel({
    required this.refreshToken,
  });

  factory RefreshTokenRequestModel.fromJson(Map<String, dynamic> json) => _$RefreshTokenRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$RefreshTokenRequestModelToJson(this);
}

/// Token Refresh Response Model
@JsonSerializable()
class RefreshTokenResponseModel {
  final bool success;
  final String message;

  @JsonKey(name: 'access_token')
  final String? accessToken;

  @JsonKey(name: 'refresh_token')
  final String? refreshToken;

  RefreshTokenResponseModel({
    required this.success,
    required this.message,
    this.accessToken,
    this.refreshToken,
  });

  factory RefreshTokenResponseModel.fromJson(Map<String, dynamic> json) => _$RefreshTokenResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$RefreshTokenResponseModelToJson(this);
}

/// Forgot Password Request Model
@JsonSerializable()
class ForgotPasswordRequestModel {
  final String email;

  ForgotPasswordRequestModel({
    required this.email,
  });

  factory ForgotPasswordRequestModel.fromJson(Map<String, dynamic> json) => _$ForgotPasswordRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$ForgotPasswordRequestModelToJson(this);
}

/// Reset Password Request Model
@JsonSerializable()
class ResetPasswordRequestModel {
  final String token;

  @JsonKey(name: 'new_password')
  final String newPassword;

  ResetPasswordRequestModel({
    required this.token,
    required this.newPassword,
  });

  factory ResetPasswordRequestModel.fromJson(Map<String, dynamic> json) => _$ResetPasswordRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$ResetPasswordRequestModelToJson(this);
}

/// Change Password Request Model
@JsonSerializable()
class ChangePasswordRequestModel {
  @JsonKey(name: 'old_password')
  final String oldPassword;

  @JsonKey(name: 'new_password')
  final String newPassword;

  ChangePasswordRequestModel({
    required this.oldPassword,
    required this.newPassword,
  });

  factory ChangePasswordRequestModel.fromJson(Map<String, dynamic> json) => _$ChangePasswordRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$ChangePasswordRequestModelToJson(this);
}

/// Verify Email Request Model
@JsonSerializable()
class VerifyEmailRequestModel {
  final String token;

  VerifyEmailRequestModel({
    required this.token,
  });

  factory VerifyEmailRequestModel.fromJson(Map<String, dynamic> json) => _$VerifyEmailRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$VerifyEmailRequestModelToJson(this);
}

/// Generic API Response Model
@JsonSerializable()
class ApiResponseModel {
  final bool success;
  final String message;
  final dynamic data;

  ApiResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory ApiResponseModel.fromJson(Map<String, dynamic> json) => _$ApiResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$ApiResponseModelToJson(this);
}
