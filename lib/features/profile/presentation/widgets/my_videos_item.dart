import 'package:egtanem_application/core/constants/api_endpoints.dart';
import 'package:egtanem_application/core/widgets/custom_loading_indicator.dart';
import 'package:egtanem_application/features/profile/data/models/video_model.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class MyVideosItem extends StatefulWidget {
  const MyVideosItem({
    super.key,
    required this.video,
  });
  final VideoModel video;

  @override
  State<MyVideosItem> createState() => _MyVideosItemState();
}

class _MyVideosItemState extends State<MyVideosItem> {
  late VideoPlayerController _videoController;

  @override
  void initState() {
    super.initState();

    _videoController = VideoPlayerController.networkUrl(
      Uri.parse('${ApiEndpoints.baseUrl}/${widget.video.videoUrl!}'),
    )..initialize().then((_) {
        setState(() {});
      });
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: _videoController.value.isInitialized
            ? VideoPlayer(_videoController)
            : Container(
                decoration: BoxDecoration(color: Colors.white),
                child: CustomLoadingIndicator(),
              ));
  }
}
