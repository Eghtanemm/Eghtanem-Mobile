part of 'add_video_cubit.dart';

sealed class AddVideoState extends Equatable {
  const AddVideoState();

  @override
  List<Object> get props => [];
}

final class AddVideoInitial extends AddVideoState {}

final class AddVideoLoading extends AddVideoState {}

final class AddVideoUploading extends AddVideoState {
  final double progress;
  const AddVideoUploading({required this.progress});

  @override
  List<Object> get props => [progress];
}

final class AddVideoSuccess extends AddVideoState {
  final String succMess;
  const AddVideoSuccess({required this.succMess});

  @override
  List<Object> get props => [succMess];
}

final class AddVideoFailure extends AddVideoState {
  final String errMess;
  const AddVideoFailure({required this.errMess});

  @override
  List<Object> get props => [errMess];
}
