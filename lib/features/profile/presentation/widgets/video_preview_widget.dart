import 'dart:io';
import 'package:egtanem_application/core/widgets/custom_loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPreviewWidget extends StatefulWidget {
  const VideoPreviewWidget({super.key, required this.videoPath});
  final String videoPath;

  @override
  State<VideoPreviewWidget> createState() => _VideoPreviewWidgetState();
}

class _VideoPreviewWidgetState extends State<VideoPreviewWidget> {
  late VideoPlayerController _videoController;
  bool isPlay = true;

  @override
  void initState() {
    _videoController = VideoPlayerController.file(File(widget.videoPath))
      ..initialize().then((_) {
        setState(() {});
        _videoController.play();
        isPlay = true;

        _videoController.addListener(() {
          if (!_videoController.value.isInitialized) return;
          final pos = _videoController.value.position;
          final dur = _videoController.value.duration;
          if (dur.inMilliseconds > 0 && pos >= dur) {
            if (isPlay) {
              setState(() {
                isPlay = false;
              });
            }
          }
        });
      });
    super.initState();
  }

  @override
  void dispose() {
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: _videoController.value.isInitialized
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 300),
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _videoController.value.size.width,
                  height: _videoController.value.size.height,
                  child: Stack(
                    children: [
                      VideoPlayer(_videoController),
                      Center(
                        child: IconButton(
                          highlightColor: Colors.white10,
                          onPressed: () async {
                            final pos = _videoController.value.position;
                            final dur = _videoController.value.duration;
                            if (isPlay) {
                              _videoController.pause();
                              setState(() {
                                isPlay = false;
                              });
                              return;
                            }
                            if (pos >= dur) {
                              await _videoController.seekTo(Duration.zero);
                            }
                            await _videoController.play();
                            setState(() {
                              isPlay = true;
                            });
                          },
                          icon: Icon(
                            isPlay ? Icons.pause : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 150,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : const CustomLoadingIndicator(),
    );
  }
}
