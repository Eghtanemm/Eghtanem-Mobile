import 'package:equatable/equatable.dart';

class VideoModel extends Equatable {
  final int? id;
  final String? title;
  final String? description;
  final String? videoUrl;
  final String? thumbnailUrl;
  final int? viewsCount;
  final int? likesCount;
  final int? commentsCount;
  final String? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const VideoModel({
    this.id,
    this.title,
    this.description,
    this.videoUrl,
    this.thumbnailUrl,
    this.viewsCount,
    this.likesCount,
    this.commentsCount,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory VideoModel.fromJson(Map<String, dynamic> json) => VideoModel(
        id: json['id'] as int?,
        title: json['title'] as String?,
        description: json['description'] as String?,
        videoUrl: json['video_url'] as String?,
        thumbnailUrl: json['thumbnail_url'] as String?,
        viewsCount: json['views_count'] as int?,
        likesCount: _readLikesCount(json),
        commentsCount: json['comments_count'] as int?,
        status: json['status'] as String?,
        createdAt: json['created_at'] == null
            ? null
            : DateTime.parse(json['created_at'] as String),
        updatedAt: json['updated_at'] == null
            ? null
            : DateTime.parse(json['updated_at'] as String),
      );

  @override
  List<Object?> get props {
    return [
      id,
      title,
      description,
      videoUrl,
      thumbnailUrl,
      viewsCount,
      likesCount,
      commentsCount,
      status,
      createdAt,
      updatedAt,
    ];
  }
}

int? _readLikesCount(Map<String, dynamic> json) {
  final direct = _asInt(json['likes_count']);
  if (direct != null) return direct;

  final overview = json['engagement_overview'];
  if (overview is Map) {
    return _asInt(overview['likes']);
  }
  return null;
}

int? _asInt(Object? value) {
  if (value is num) return value.toInt();
  return null;
}
