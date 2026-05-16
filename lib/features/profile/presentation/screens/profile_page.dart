import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/routing/extension.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/theme/app_images.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/utilities/injection.dart';
import 'package:egtanem_application/core/utilities/secure_storage.dart';
import 'package:egtanem_application/core/utilities/shred_pref.dart';
import 'package:egtanem_application/main.dart';
import 'package:egtanem_application/features/profile/data/repos/profile_repo_impl.dart';
import 'package:egtanem_application/features/profile/presentation/manager/add_video_cubit/add_video_cubit.dart';
import 'package:egtanem_application/features/profile/presentation/manager/my_videos_cubit/my_videos_cubit.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/profile_page_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _logout(BuildContext context) async {
    await SecureStorage.clear();
    await SharedPrefHelper.removeData(Constants.shardName);
    await SharedPrefHelper.removeData(Constants.shardEmail);
    isLoggedIn = false;
    if (context.mounted) {
      context.pushNamedAndRemoveUntil(
        Routes.signIn,
        predicate: (route) => false,
      );
    }
  }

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
        appBar: AppBar(
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          backgroundColor: Colors.transparent,
          centerTitle: true,
          title: FutureBuilder(
            future: SharedPrefHelper.getString(Constants.shardName),
            builder: (context, snapshot) => Text(
              snapshot.data.toString(),
              style: AppTextStyles.white24sbold,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () => _logout(context),
              tooltip: 'تسجيل الخروج',
              icon: Icon(
                Icons.logout,
                size: 22.h,
                color: Colors.white,
              ),
            ),
            IconButton(
              onPressed: () => context.pushNamed(Routes.editProfilePage),
              icon: SvgPicture.asset(
                AppImages.profileEditIcon,
                height: 22.h,
              ),
            ),
          ],
        ),
        body: ProfilePageBody(),
      ),
    );
  }
}
