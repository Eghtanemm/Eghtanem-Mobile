part of 'video_cubit.dart';

abstract class VideoState extends Equatable {
  const VideoState();

  @override
  List<Object?> get props => [];
}

class VideoInitial extends VideoState {}

class VideoLoading extends VideoState {}

class VideoLoaded extends VideoState {
  final List<Video> videos;
  final bool hasMore;
  final bool isLoadingMore;

  /// Bumped whenever the feed is *replaced* (initial load / refresh) rather
  /// than appended to. The feed screen watches this to know it must send the
  /// PageView back to the first video; append-only emits leave it alone so
  /// scroll position survives.
  final int feedRevision;

  const VideoLoaded(
    this.videos, {
    this.hasMore = false,
    this.isLoadingMore = false,
    this.feedRevision = 0,
  });

  VideoLoaded copyWith({
    List<Video>? videos,
    bool? hasMore,
    bool? isLoadingMore,
    int? feedRevision,
  }) {
    return VideoLoaded(
      videos ?? this.videos,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      feedRevision: feedRevision ?? this.feedRevision,
    );
  }

  @override
  List<Object?> get props => [videos, hasMore, isLoadingMore, feedRevision];
}

class VideoError extends VideoState {
  final String message;
  const VideoError(this.message);

  @override
  List<Object?> get props => [message];
}
