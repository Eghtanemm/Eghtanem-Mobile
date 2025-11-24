import 'package:egtanem_application/features/auth/data/models/user_model.dart';
import 'package:json_annotation/json_annotation.dart';

part 'auth_response.g.dart';

@JsonSerializable()
class AuthResponse {
  @JsonKey(name: 'access_token')
  final String token;
  @JsonKey(name: 'refresh_token')
  final String refreshToken;
  @JsonKey(name: 'access_token_expires_at')
  final String tokenExpireAt;
  @JsonKey(name: 'refresh_token_expires_at')
  final String refreshTokenExpireAt;
  final UserModel user;

  AuthResponse( {
    required this.tokenExpireAt,
    required this.refreshTokenExpireAt,
    required this.token,
    required this.user,
    required this.refreshToken,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AuthResponseToJson(this);
}
