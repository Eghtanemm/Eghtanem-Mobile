// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'forgot_otp_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ForgotOtpResponse _$ForgotOtpResponseFromJson(Map<String, dynamic> json) =>
    ForgotOtpResponse(
      message: json['message'] as String,
      resetToken: json['reset_token'] as String,
    );

Map<String, dynamic> _$ForgotOtpResponseToJson(ForgotOtpResponse instance) =>
    <String, dynamic>{
      'message': instance.message,
      'reset_token': instance.resetToken,
    };
