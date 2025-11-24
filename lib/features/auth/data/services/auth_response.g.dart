// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthResponse _$AuthResponseFromJson(Map<String, dynamic> json) => AuthResponse(
      tokenExpireAt: json['access_token_expires_at'] as String,
      refreshTokenExpireAt: json['refresh_token_expires_at'] as String,
      token: json['access_token'] as String,
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      refreshToken: json['refresh_token'] as String,
    );

Map<String, dynamic> _$AuthResponseToJson(AuthResponse instance) =>
    <String, dynamic>{
      'access_token': instance.token,
      'refresh_token': instance.refreshToken,
      'access_token_expires_at': instance.tokenExpireAt,
      'refresh_token_expires_at': instance.refreshTokenExpireAt,
      'user': instance.user,
    };
