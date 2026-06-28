import 'package:egtanem_application/features/home/data/models/comment_model.dart';
import 'package:json_annotation/json_annotation.dart';

part 'video_model.g.dart';

@JsonSerializable(explicitToJson: true)
class Video {
  final int? id;
  final String? title;
  final String? description;

  @JsonKey(name: 'video_url')
  final String? videoUrl;

  @JsonKey(name: 'thumbnail_url')
  final String? thumbnailUrl;

  @JsonKey(name: 'engagement_overview')
  final EngagementOverview? engagementOverview;

  @JsonKey(name: 'last_comment')
  final Comment? lastComment;
  @JsonKey(name: 'is_liked_by_viewer')
  final bool? isLikedByViewer;

  Video({
    this.id,
    this.title,
    this.description,
    this.videoUrl,
    this.thumbnailUrl,
    this.engagementOverview,
    this.lastComment,
    this.isLikedByViewer,
  });

  factory Video.fromJson(Map<String, dynamic> json) => _$VideoFromJson(json);
  Map<String, dynamic> toJson() => _$VideoToJson(this);

  Video copyWith({
    int? id,
    String? title,
    String? description,
    String? videoUrl,
    String? thumbnailUrl,
    int? likes,
    int? comments,
    bool? isLikedByViewer,
    Comment? lastComment,
  }) {
    final eo = engagementOverview;
    final EngagementOverview? newEo;
    if (eo != null) {
      newEo = eo.copyWith(
        likes: likes ?? eo.likes,
        comments: comments ?? eo.comments,
      );
    } else if (likes != null || comments != null) {
      newEo = EngagementOverview(
        likes: likes ?? 0,
        comments: comments ?? 0,
      );
    } else {
      newEo = eo;
    }

    return Video(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      videoUrl: videoUrl ?? this.videoUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      lastComment: lastComment ?? this.lastComment,
      isLikedByViewer: isLikedByViewer ?? this.isLikedByViewer,
      engagementOverview: newEo,
    );
  }
}

@JsonSerializable()
class EngagementOverview {
  final int likes;
  final int comments;
  final int views;

  @JsonKey(name: 'ranking_score')
  final double rankingScore;

  EngagementOverview({
    this.likes = 0,
    this.comments = 0,
    this.views = 0,
    this.rankingScore = 0.0,
  });

  factory EngagementOverview.fromJson(Map<String, dynamic> json) =>
      _$EngagementOverviewFromJson(json);

  Map<String, dynamic> toJson() => _$EngagementOverviewToJson(this);

  EngagementOverview copyWith({
    int? likes,
    int? comments,
    int? views,
    double? rankingScore,
  }) {
    return EngagementOverview(
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      views: views ?? this.views,
      rankingScore: rankingScore ?? this.rankingScore,
    );
  }
}
