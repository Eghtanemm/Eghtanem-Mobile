import 'package:egtanem_application/core/theme/app_images.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class ProfileDetails extends StatelessWidget {
  const ProfileDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SvgPicture.asset(
          AppImages.profileSelectedIcon,
          height: 80.h,
        ),
        SizedBox(height: 10),
        Text(
          'name123@gmail.com',
          style: AppTextStyles.white20sbold,
        ),
        SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: () {},
              child: Text(
                'Followers: 500',
                style: AppTextStyles.white16s4w,
              ),
            ),
            SizedBox(width: 20),
            TextButton(
              onPressed: () {},
              child: Text(
                'Following: 500',
                style: AppTextStyles.white16s4w,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
