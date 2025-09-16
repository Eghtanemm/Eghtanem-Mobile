import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/routing/extension.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/theme/app_images.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/utilities/shred_pref_helper.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/profile_page_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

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
        leading: GestureDetector(
          onTap: () => context.pushNamed(Routes.otpPage),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: SvgPicture.asset(
              AppImages.profileEditIcon,
            ),
          ),
        ),
        centerTitle: true,
        title: FutureBuilder(
          future: SharedPrefHelper.getString(Constants.shardName),
          builder: (context, snapshot) => Text(
            snapshot.data.toString(),
            style: AppTextStyles.white22sbold,
          ),
        ),
      ),
      body: ProfilePageBody(),
    );
  }
}
