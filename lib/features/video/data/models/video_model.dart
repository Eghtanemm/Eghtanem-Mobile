import 'package:json_annotation/json_annotation.dart';

part 'video_model.g.dart';

@JsonSerializable()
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
  final String? comment;

  Video({
    this.id,
    this.title,
    this.description,
    this.videoUrl,
    this.thumbnailUrl,
    this.engagementOverview,
    this.comment,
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
    String? comment,
  }) {
    return Video(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      videoUrl: videoUrl ?? this.videoUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      comment: comment ?? this.comment,
      engagementOverview: engagementOverview?.copyWith(
        likes: likes ?? engagementOverview?.likes,
      ),
    );
  }
}
@JsonSerializable()
class EngagementOverview {
   int likes;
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
