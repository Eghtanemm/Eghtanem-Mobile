import 'package:egtanem_application/core/routing/extension.dart';
import 'package:egtanem_application/features/profile/presentation/manager/add_video_cubit/add_video_cubit.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/video_preview_bottom_section.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/video_preview_widget.dart';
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
      body: Stack(
        children: [
          VideoPreviewWidget(videoPath: _cubit.videoPath!),
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
                padding:
                    const EdgeInsets.symmetric(vertical: 30, horizontal: 12),
                onPressed: () {
                  context.pop();
                },
                icon: const Icon(
                  Icons.close,
                  size: 35,
                  color: Colors.white,
                )),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: VideoPreviewBottomSection(
              titleController: _tittleController,
              discretionController: _descriptionController,
              sendFn: () async {
                _cubit.addVideo(
                  title: _tittleController.text,
                  description: _descriptionController.text,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
