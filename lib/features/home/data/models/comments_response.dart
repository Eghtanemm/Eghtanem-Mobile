import 'package:egtanem_application/features/home/data/models/comment_model.dart';
import 'package:json_annotation/json_annotation.dart';

part 'comments_response.g.dart';

@JsonSerializable(explicitToJson: true)
class CommentsResponse {
  final List<Comment> data;

  CommentsResponse({this.data = const []});

  factory CommentsResponse.fromJson(Map<String, dynamic> json) =>
      _$CommentsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CommentsResponseToJson(this);
}
