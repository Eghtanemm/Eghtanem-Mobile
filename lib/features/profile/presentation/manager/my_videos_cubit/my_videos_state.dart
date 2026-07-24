part of 'my_videos_cubit.dart';

sealed class MyVideosState extends Equatable {
  const MyVideosState();

  @override
  List<Object> get props => [];
}

final class MyVideosInitial extends MyVideosState {}

final class MyVideosLoading extends MyVideosState {}

final class MyVideosSuccess extends MyVideosState {
  final List<VideoModel> videos;
  const MyVideosSuccess({required this.videos});

  @override
  List<Object> get props => [videos];
}

final class MyVideosFailure extends MyVideosState {
  final String errMess;
  const MyVideosFailure({required this.errMess});

  @override
  List<Object> get props => [errMess];
}
