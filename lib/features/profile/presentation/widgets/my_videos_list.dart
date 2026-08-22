import 'package:egtanem_application/core/constants/app_dimensions.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/profile/data/models/video_model.dart';
import 'package:egtanem_application/features/profile/presentation/manager/my_videos_cubit/my_videos_cubit.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/add_video_item.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/my_videos_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';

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

  EdgeInsets _gridPadding(BuildContext context) {
    final safeAreaBottom = MediaQuery.viewPaddingOf(context).bottom;
    return EdgeInsets.fromLTRB(
      12,
      0,
      12,
      AppDimensions.navBarTotalHeight + safeAreaBottom,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocBuilder<MyVideosCubit, MyVideosState>(
        builder: (context, state) {
          if (state is MyVideosSuccess) {
            final List<VideoModel> videos = state.videos;
            return GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                childAspectRatio: 3 / 4,
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: videos.length + 1,
              padding: _gridPadding(context),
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
            return _MyVideosSkeleton(padding: _gridPadding(context));
          }
        },
      ),
    );
  }
}

/// Shimmering 3-column grid shown while "my videos" loads, matching the
/// real grid's layout instead of a single centered spinner.
class _MyVideosSkeleton extends StatelessWidget {
  const _MyVideosSkeleton({required this.padding});

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final baseColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);
    final highlightColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.18)
        : Colors.black.withValues(alpha: 0.12);

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        childAspectRatio: 3 / 4,
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: 9,
      padding: padding,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: baseColor,
          highlightColor: highlightColor,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(color: baseColor),
          ),
        );
      },
    );
  }
}
