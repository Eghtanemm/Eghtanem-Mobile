import 'package:egtanem_application/core/routing/extension.dart';
import 'package:egtanem_application/core/widgets/custom_loading_indicator.dart';
import 'package:egtanem_application/core/widgets/custom_snack_bar.dart';
import 'package:egtanem_application/features/profile/presentation/manager/add_video_cubit/add_video_cubit.dart';
import 'package:egtanem_application/features/profile/presentation/manager/my_videos_cubit/my_videos_cubit.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/video_preview_bottom_section.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/video_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class VideoPreviewPage extends StatefulWidget {
  const VideoPreviewPage({super.key});

  @override
  State<VideoPreviewPage> createState() => _VideoPreviewPageState();
}

class _VideoPreviewPageState extends State<VideoPreviewPage> {
  late TextEditingController _tittleController;
  late TextEditingController _descriptionController;
  late AddVideoCubit _cubit;

  @override
  void initState() {
    _cubit = context.read<AddVideoCubit>();
    _tittleController = TextEditingController();
    _descriptionController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _tittleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.black,
      body: BlocConsumer<AddVideoCubit, AddVideoState>(
        listener: (context, state) {
          if (state is AddVideoSuccess) {
            // Refresh the grid before popping so it reflects the new video
            // immediately instead of showing the stale list the user just
            // navigated away from.
            context.read<MyVideosCubit>().getMyVideos();
            context.pop();
            customSnackBar(
                context: context, message: state.succMess, color: Colors.green);
          } else if (state is AddVideoFailure) {
            customSnackBar(
                context: context, message: state.errMess, color: Colors.red);
          }
        },
        builder: (context, state) {
          final isBusy = state is AddVideoLoading || state is AddVideoUploading;

          return Stack(
            children: [
              VideoView(videoPath: _cubit.videoPath!),
              Align(
                alignment: Alignment.bottomCenter,
                child: VideoPreviewBottomSection(
                  titleController: _tittleController,
                  discretionController: _descriptionController,
                  sendFn: isBusy
                      ? null
                      : () async {
                          _cubit.addVideo(
                            title: _tittleController.text,
                            description: _descriptionController.text,
                          );
                        },
                ),
              ),
              if (isBusy)
                Container(
                  height: MediaQuery.of(context).size.height,
                  width: MediaQuery.of(context).size.width,
                  color: Colors.black54,
                  child: Center(
                    child: state is AddVideoUploading
                        ? _UploadProgress(progress: state.progress)
                        : const CustomLoadingIndicator(),
                  ),
                ),
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                    padding: const EdgeInsets.symmetric(
                        vertical: 30, horizontal: 12),
                    onPressed: isBusy
                        ? null
                        : () {
                            context.pop();
                          },
                    icon:
                        const Icon(Icons.close, size: 35, color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _UploadProgress extends StatelessWidget {
  const _UploadProgress({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final percent = (progress.clamp(0, 1) * 100).round();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 64,
          height: 64,
          child: CircularProgressIndicator(
            value: progress.clamp(0, 1),
            strokeWidth: 4,
            color: Theme.of(context).colorScheme.primary,
            backgroundColor: Colors.white24,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'جاري رفع الفيديو... $percent%',
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
      ],
    );
  }
}
