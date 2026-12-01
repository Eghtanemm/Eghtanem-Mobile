import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/routing/extension.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/theme/app_images.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/utilities/analytics_service.dart';
import 'package:egtanem_application/core/utilities/injection.dart';
import 'package:egtanem_application/core/utilities/shared_pref.dart';
import 'package:egtanem_application/features/auth/data/repositories/auth_repository.dart';
import 'package:egtanem_application/features/profile/data/repos/profile_repo.dart';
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

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: Theme.of(dialogContext).colorScheme.surface,
            title: Text(
              'تأكيد تسجيل الخروج',
              style: AppTextStyles.white20sbold(dialogContext),
            ),
            content: Text(
              'هل أنت متأكد أنك تريد تسجيل الخروج؟',
              style: AppTextStyles.white14s400w(dialogContext),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(
                  'إلغاء',
                  style: AppTextStyles.white14s400w(dialogContext),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(
                  'تسجيل الخروج',
                  style: AppTextStyles.white14s400w(dialogContext).copyWith(
                    color: Theme.of(dialogContext).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (confirmed == true && context.mounted) {
      await _logout(context);
    }
  }

  Future<void> _logout(BuildContext context) async {
    await getIt<AnalyticsService>().logLogout();
    await getIt<AuthRepository>().logout();
    if (!context.mounted) return;
    context.pushNamedAndRemoveUntil(
      Routes.signIn,
      predicate: (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AddVideoCubit(
            getIt<ProfileRepo>(),
            getIt<AnalyticsService>(),
          ),
        ),
        BlocProvider(
          create: (context) => MyVideosCubit(getIt<ProfileRepo>()),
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
              onPressed: () => _confirmLogout(context),
              tooltip: 'تسجيل الخروج',
              icon: Icon(
                Icons.logout,
                size: 22.h,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        body: ProfilePageBody(),
      ),
    );
  }
}
