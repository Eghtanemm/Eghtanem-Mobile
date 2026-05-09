// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'video_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Video _$VideoFromJson(Map<String, dynamic> json) => Video(
      id: (json['id'] as num?)?.toInt(),
      title: json['title'] as String?,
      description: json['description'] as String?,
      videoUrl: json['video_url'] as String?,
      thumbnailUrl: json['thumbnail_url'] as String?,
      engagementOverview: json['engagement_overview'] == null
          ? null
          : EngagementOverview.fromJson(
              json['engagement_overview'] as Map<String, dynamic>),
      lastComment: json['last_comment'] == null
          ? null
          : Comment.fromJson(json['last_comment'] as Map<String, dynamic>),
      isLikedByViewer: json['is_liked_by_viewer'] as bool?,
    );

Map<String, dynamic> _$VideoToJson(Video instance) => <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'video_url': instance.videoUrl,
      'thumbnail_url': instance.thumbnailUrl,
      'engagement_overview': instance.engagementOverview?.toJson(),
      'last_comment': instance.lastComment?.toJson(),
      'is_liked_by_viewer': instance.isLikedByViewer,
    };

EngagementOverview _$EngagementOverviewFromJson(Map<String, dynamic> json) =>
    EngagementOverview(
      likes: (json['likes'] as num?)?.toInt() ?? 0,
      comments: (json['comments'] as num?)?.toInt() ?? 0,
      views: (json['views'] as num?)?.toInt() ?? 0,
      rankingScore: (json['ranking_score'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$EngagementOverviewToJson(EngagementOverview instance) =>
    <String, dynamic>{
      'likes': instance.likes,
      'comments': instance.comments,
      'views': instance.views,
      'ranking_score': instance.rankingScore,
    };
