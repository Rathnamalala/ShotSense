// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: unused_element

part of 'auth_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthResponseModel _$AuthResponseModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'AuthResponseModel',
      json,
      ($checkedConvert) {
        final val = AuthResponseModel(
          success: $checkedConvert('success', (v) => v as bool),
          message: $checkedConvert('message', (v) => v as String),
          accessToken: $checkedConvert('access_token', (v) => v as String?),
          refreshToken: $checkedConvert('refresh_token', (v) => v as String?),
          user: $checkedConvert(
              'user',
              (v) => v == null
                  ? null
                  : UserModel.fromJson(v as Map<String, dynamic>)),
        );
        return val;
      },
      fieldKeyMap: const {
        'accessToken': 'access_token',
        'refreshToken': 'refresh_token'
      },
    );

Map<String, dynamic> _$AuthResponseModelToJson(AuthResponseModel instance) {
  final val = <String, dynamic>{
    'success': instance.success,
    'message': instance.message,
  };

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('access_token', instance.accessToken);
  writeNotNull('refresh_token', instance.refreshToken);
  writeNotNull('user', instance.user?.toJson());
  return val;
}

LoginRequestModel _$LoginRequestModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'LoginRequestModel',
      json,
      ($checkedConvert) {
        final val = LoginRequestModel(
          email: $checkedConvert('email', (v) => v as String),
          password: $checkedConvert('password', (v) => v as String),
          rememberMe: $checkedConvert('remember_me', (v) => v as bool?),
        );
        return val;
      },
      fieldKeyMap: const {'rememberMe': 'remember_me'},
    );

Map<String, dynamic> _$LoginRequestModelToJson(LoginRequestModel instance) {
  final val = <String, dynamic>{
    'email': instance.email,
    'password': instance.password,
  };

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('remember_me', instance.rememberMe);
  return val;
}

RegisterRequestModel _$RegisterRequestModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'RegisterRequestModel',
      json,
      ($checkedConvert) {
        final val = RegisterRequestModel(
          email: $checkedConvert('email', (v) => v as String),
          username: $checkedConvert('username', (v) => v as String),
          password: $checkedConvert('password', (v) => v as String),
          firstName: $checkedConvert('first_name', (v) => v as String),
          lastName: $checkedConvert('last_name', (v) => v as String),
          phone: $checkedConvert('phone', (v) => v as String?),
          country: $checkedConvert('country', (v) => v as String?),
          battingStyle: $checkedConvert('batting_style', (v) => v as String?),
          playingLevel: $checkedConvert('playing_level', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {
        'firstName': 'first_name',
        'lastName': 'last_name',
        'battingStyle': 'batting_style',
        'playingLevel': 'playing_level'
      },
    );

Map<String, dynamic> _$RegisterRequestModelToJson(
    RegisterRequestModel instance) {
  final val = <String, dynamic>{
    'email': instance.email,
    'username': instance.username,
    'password': instance.password,
    'first_name': instance.firstName,
    'last_name': instance.lastName,
  };

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('phone', instance.phone);
  writeNotNull('country', instance.country);
  writeNotNull('batting_style', instance.battingStyle);
  writeNotNull('playing_level', instance.playingLevel);
  return val;
}

RefreshTokenRequestModel _$RefreshTokenRequestModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'RefreshTokenRequestModel',
      json,
      ($checkedConvert) {
        final val = RefreshTokenRequestModel(
          refreshToken: $checkedConvert('refresh_token', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {'refreshToken': 'refresh_token'},
    );

Map<String, dynamic> _$RefreshTokenRequestModelToJson(
        RefreshTokenRequestModel instance) =>
    <String, dynamic>{
      'refresh_token': instance.refreshToken,
    };

RefreshTokenResponseModel _$RefreshTokenResponseModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'RefreshTokenResponseModel',
      json,
      ($checkedConvert) {
        final val = RefreshTokenResponseModel(
          success: $checkedConvert('success', (v) => v as bool),
          message: $checkedConvert('message', (v) => v as String),
          accessToken: $checkedConvert('access_token', (v) => v as String?),
          refreshToken: $checkedConvert('refresh_token', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {
        'accessToken': 'access_token',
        'refreshToken': 'refresh_token'
      },
    );

Map<String, dynamic> _$RefreshTokenResponseModelToJson(
    RefreshTokenResponseModel instance) {
  final val = <String, dynamic>{
    'success': instance.success,
    'message': instance.message,
  };

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('access_token', instance.accessToken);
  writeNotNull('refresh_token', instance.refreshToken);
  return val;
}

ForgotPasswordRequestModel _$ForgotPasswordRequestModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'ForgotPasswordRequestModel',
      json,
      ($checkedConvert) {
        final val = ForgotPasswordRequestModel(
          email: $checkedConvert('email', (v) => v as String),
        );
        return val;
      },
    );

Map<String, dynamic> _$ForgotPasswordRequestModelToJson(
        ForgotPasswordRequestModel instance) =>
    <String, dynamic>{
      'email': instance.email,
    };

ResetPasswordRequestModel _$ResetPasswordRequestModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'ResetPasswordRequestModel',
      json,
      ($checkedConvert) {
        final val = ResetPasswordRequestModel(
          token: $checkedConvert('token', (v) => v as String),
          newPassword: $checkedConvert('new_password', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {'newPassword': 'new_password'},
    );

Map<String, dynamic> _$ResetPasswordRequestModelToJson(
        ResetPasswordRequestModel instance) =>
    <String, dynamic>{
      'token': instance.token,
      'new_password': instance.newPassword,
    };

ChangePasswordRequestModel _$ChangePasswordRequestModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'ChangePasswordRequestModel',
      json,
      ($checkedConvert) {
        final val = ChangePasswordRequestModel(
          oldPassword: $checkedConvert('old_password', (v) => v as String),
          newPassword: $checkedConvert('new_password', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {
        'oldPassword': 'old_password',
        'newPassword': 'new_password'
      },
    );

Map<String, dynamic> _$ChangePasswordRequestModelToJson(
        ChangePasswordRequestModel instance) =>
    <String, dynamic>{
      'old_password': instance.oldPassword,
      'new_password': instance.newPassword,
    };

VerifyEmailRequestModel _$VerifyEmailRequestModelFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'VerifyEmailRequestModel',
      json,
      ($checkedConvert) {
        final val = VerifyEmailRequestModel(
          token: $checkedConvert('token', (v) => v as String),
        );
        return val;
      },
    );

Map<String, dynamic> _$VerifyEmailRequestModelToJson(
        VerifyEmailRequestModel instance) =>
    <String, dynamic>{
      'token': instance.token,
    };

ApiResponseModel _$ApiResponseModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ApiResponseModel',
      json,
      ($checkedConvert) {
        final val = ApiResponseModel(
          success: $checkedConvert('success', (v) => v as bool),
          message: $checkedConvert('message', (v) => v as String),
          data: $checkedConvert('data', (v) => v),
        );
        return val;
      },
    );

Map<String, dynamic> _$ApiResponseModelToJson(ApiResponseModel instance) {
  final val = <String, dynamic>{
    'success': instance.success,
    'message': instance.message,
  };

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('data', instance.data);
  return val;
}
