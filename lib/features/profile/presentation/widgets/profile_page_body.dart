import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/profile_content_list.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/profile_details.dart';
import 'package:flutter/material.dart';

class ProfilePageBody extends StatelessWidget {
  const ProfilePageBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ProfileDetails(),
        SizedBox(height: 10),
        Container(
          margin: EdgeInsets.symmetric(horizontal: 12),
          padding: EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: AppColors.primary0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.video_collection,
                color: AppColors.primary1,
              ),
              SizedBox(width: 10),
              Text(
                'My Videos',
                style: AppTextStyles.white16s4w,
              ),
            ],
          ),
        ),
        SizedBox(height: 10),
        Expanded(
          child: ProfileContentList(),
        )
      ],
    );
  }
}
