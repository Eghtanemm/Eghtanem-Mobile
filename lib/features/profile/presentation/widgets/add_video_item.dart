import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/profile/presentation/manager/add_video_cubit/add_video_cubit.dart';
import 'package:egtanem_application/features/profile/presentation/manager/my_videos_cubit/my_videos_cubit.dart';
import 'package:egtanem_application/features/profile/presentation/screens/video_preview_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddVideoItem extends StatelessWidget {
  const AddVideoItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.grey,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () async {
          final cubit = context.read<AddVideoCubit>();
          final myVideosCubit = context.read<MyVideosCubit>();
          await cubit.pickVideo();
          if (cubit.videoPath == null || !context.mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              settings: const RouteSettings(name: 'video_preview'),
              builder: (_) => MultiBlocProvider(
                providers: [
                  BlocProvider.value(value: cubit),
                  BlocProvider.value(value: myVideosCubit),
                ],
                child: VideoPreviewPage(),
              ),
            ),
          );
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.video_call_sharp,
              color: Colors.white,
              size: 30,
            ),
            Text(
              'اضافة مقطع',
              style: AppTextStyles.white12s400w(context),
            ),
          ],
        ),
      ),
    );
  }
}
