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
      comment: json['last_comment'] as String?,
    );

Map<String, dynamic> _$VideoToJson(Video instance) => <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'video_url': instance.videoUrl,
      'thumbnail_url': instance.thumbnailUrl,
      'engagement_overview': instance.engagementOverview,
      'last_comment': instance.comment,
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
