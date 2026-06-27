import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/widgets/custom_loading_indicator.dart';
import 'package:egtanem_application/features/profile/data/models/video_model.dart';
import 'package:egtanem_application/features/profile/presentation/manager/my_videos_cubit/my_videos_cubit.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/add_video_item.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/my_videos_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyVideoList extends StatefulWidget {
  const MyVideoList({super.key});

  @override
  State<MyVideoList> createState() => _MyVideoListState();
}

class _MyVideoListState extends State<MyVideoList> {
  @override
  void initState() {
    BlocProvider.of<MyVideosCubit>(context).getMyVideos();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocBuilder<MyVideosCubit, MyVideosState>(
        builder: (context, state) {
          if (state is MyVideosSuccess) {
            final List<VideoModel> videos = []; //state.videos;
            return GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                childAspectRatio: 3 / 4,
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: videos.length + 1,
              padding: EdgeInsets.symmetric(horizontal: 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return AddVideoItem();
                }
                return MyVideosItem(
                  video: videos[index - 1],
                );
              },
            );
          } else if (state is MyVideosFailure) {
            return Center(
              child: Text(
                state.errMess,
                style: AppTextStyles.white14s400w(context),
              ),
            );
          } else {
            return CustomLoadingIndicator();
          }
        },
      ),
    );
  }
}
