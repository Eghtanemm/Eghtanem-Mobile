import 'package:egtanem_application/core/routing/exstintion.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/profile_page_body.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
              onPressed: () {
                context.pushNamed(Routes.otpPage);
              },
              icon: Icon(
                Icons.settings,
                color: AppColors.primary0,
              )),
        ],
        title: Text(
          'Profile Name',
          style: AppTextStyles.white24sbold,
        ),
      ),
      body: ProfilePageBody(),
    );
  }
}
