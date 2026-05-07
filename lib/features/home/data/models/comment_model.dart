import 'package:json_annotation/json_annotation.dart';

part 'comment_model.g.dart';

@JsonSerializable(explicitToJson: true)
class CommentUser {
  final int? id;
  final String? name;

  CommentUser({this.id, this.name});

  factory CommentUser.fromJson(Map<String, dynamic> json) =>
      _$CommentUserFromJson(json);

  Map<String, dynamic> toJson() => _$CommentUserToJson(this);
}

@JsonSerializable(explicitToJson: true)
class Comment {
  final int? id;
  final String? content;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  final CommentUser? user;

  Comment({
    this.id,
    this.content,
    this.createdAt,
    this.user,
  });

  factory Comment.fromJson(Map<String, dynamic> json) =>
      _$CommentFromJson(json);

  Map<String, dynamic> toJson() => _$CommentToJson(this);
}
