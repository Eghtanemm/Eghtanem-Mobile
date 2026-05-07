import 'package:json_annotation/json_annotation.dart';

part 'like_response.g.dart';

@JsonSerializable()
class LikeResponse {

  // The JSON key "likes_count" is mapped to "likesCount"
  @JsonKey(name: 'liked')
  final bool liked;

  LikeResponse({
    required this.liked,
  });

  factory LikeResponse.fromJson(Map<String, dynamic> json) =>
      _$LikeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$LikeResponseToJson(this);
}
