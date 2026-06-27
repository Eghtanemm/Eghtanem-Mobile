import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/routing/extension.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/theme/app_images.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/utilities/injection.dart';
import 'package:egtanem_application/core/utilities/shred_pref.dart';
import 'package:egtanem_application/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:egtanem_application/features/profile/data/repos/profile_repo_impl.dart';
import 'package:egtanem_application/features/profile/presentation/manager/add_video_cubit/add_video_cubit.dart';
import 'package:egtanem_application/features/profile/presentation/manager/my_videos_cubit/my_videos_cubit.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/profile_page_body.dart';
import 'package:egtanem_application/core/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AddVideoCubit(getIt<ProfileRepoImpl>()),
        ),
        BlocProvider(
          create: (context) => MyVideosCubit(getIt<ProfileRepoImpl>()),
        )
      ],
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: CustomAppBar(
          isTransparent: true,
          titleWidget: FutureBuilder(
            future: SharedPrefHelper.getString(Constants.shardName),
            builder: (context, snapshot) => Text(
              snapshot.data.toString(),
              style: AppTextStyles.white24sbold(context).copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          actions: [
            IconButton(
              onPressed: () => context.pushNamed(Routes.editProfilePage),
              icon: SvgPicture.asset(
                AppImages.profileEditIcon,
                height: 22.h,
                colorFilter: ColorFilter.mode(
                  Theme.of(context).colorScheme.primary,
                  BlendMode.srcIn,
                ),
              ),
            ),
            IconButton(
              tooltip: 'تسجيل الخروج',
              onPressed: () async {
                await AuthRepositoryImpl().logout();
                if (!context.mounted) return;
                context.pushNamedAndRemoveUntil(
                  Routes.signIn,
                  predicate: (route) => false,
                );
              },
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        body: ProfilePageBody(),
      ),
    );
  }
}
