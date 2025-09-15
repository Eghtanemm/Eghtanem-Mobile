import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/profile_content_list.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/profile_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProfilePageBody extends StatelessWidget {
  const ProfilePageBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ProfileDetails(),
        Divider(
          color: AppColors.primary0,
          thickness: 0.5,
          indent: 20.h,
          endIndent: 20.h,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.video_collection,
              color: AppColors.primary0,
            ),
            SizedBox(width: 10),
            Text(
              'My Videos',
              style: AppTextStyles.white16s4w,
            ),
          ],
        ),
        SizedBox(height: 10),
        Expanded(
          child: ProfileContentList(),
        )
      ],
    );
  }
}
