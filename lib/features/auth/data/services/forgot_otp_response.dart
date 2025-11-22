
import 'package:json_annotation/json_annotation.dart';
part 'forgot_otp_response.g.dart';
@JsonSerializable()
class ForgotOtpResponse {
  @JsonKey(name: 'message')
  final String message;
  @JsonKey(name: 'reset_token')
  final String resetToken ;

  ForgotOtpResponse({
    required this.message,
    required this.resetToken,
  });

  factory ForgotOtpResponse.fromJson(Map<String, dynamic> json) =>
      _$ForgotOtpResponseFromJson(json);
}
