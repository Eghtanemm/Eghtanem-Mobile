import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/routing/extension.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/theme/app_images.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/utilities/shred_pref_helper.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/profile_page_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
        centerTitle: true,
        title: FutureBuilder(
          future: SharedPrefHelper.getString(Constants.shardName),
          builder: (context, snapshot) => Text(
            snapshot.data.toString(),
            style: AppTextStyles.white22sbold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => context.pushNamed(Routes.otpPage),
            icon: SvgPicture.asset(
              AppImages.profileEditIcon,
              height: 22.h,
            ),
          ),
        ],
      ),
      body: ProfilePageBody(),
    );
  }
}
