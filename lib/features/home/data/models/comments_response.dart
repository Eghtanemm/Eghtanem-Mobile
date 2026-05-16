import 'package:egtanem_application/features/home/data/models/comment_model.dart';
import 'package:json_annotation/json_annotation.dart';

part 'comments_response.g.dart';

@JsonSerializable(explicitToJson: true, createFactory: false)
class CommentsResponse {
  final List<Comment> data;

  CommentsResponse({this.data = const []});

  /// API returns a raw array of comments, not `{ "data": [...] }`.
  factory CommentsResponse.fromJson(dynamic json) {
    if (json is List) {
      return CommentsResponse(
        data: json
            .map((e) => Comment.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    }
    if (json is Map<String, dynamic>) {
      final nested = json['data'];
      if (nested is List) {
        return CommentsResponse(
          data: nested
              .map((e) => Comment.fromJson(e as Map<String, dynamic>))
              .toList(),
        );
      }
    }
    return CommentsResponse();
  }

  Map<String, dynamic> toJson() => _$CommentsResponseToJson(this);
}
