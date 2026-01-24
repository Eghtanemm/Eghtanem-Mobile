import 'package:json_annotation/json_annotation.dart';
import 'video_model.dart';

part 'videos_response.g.dart';

@JsonSerializable()
class VideosResponse {
  final List<Video> data;

  VideosResponse({required this.data});

  factory VideosResponse.fromJson(Map<String, dynamic> json) =>
      _$VideosResponseFromJson(json);

  Map<String, dynamic> toJson() => _$VideosResponseToJson(this);
}
