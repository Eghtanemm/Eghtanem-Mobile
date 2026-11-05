import 'package:json_annotation/json_annotation.dart';
part 'refresh_token_model.g.dart';

@JsonSerializable()
class RefreshTokenModel {
  @JsonKey(name: 'access_token')
  final String accessToken;
  @JsonKey(name: 'access_token_expires_at')
  final String accessTokenExpireAt;

  RefreshTokenModel(this.accessToken, this.accessTokenExpireAt);
  factory RefreshTokenModel.fromJson(Map<String, dynamic> json) =>
      _$RefreshTokenModelFromJson(json);
}
