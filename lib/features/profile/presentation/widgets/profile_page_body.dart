import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/my_videos_list.dart';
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
            color: Theme.of(context).colorScheme.primary,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.video_collection,
                color: Theme.of(context).colorScheme.surface,
              ),
              SizedBox(width: 10),
              Text(
                'محتوياتي',
                style: AppTextStyles.white16s4w(context),
              ),
            ],
          ),
        ),
        SizedBox(height: 10),
        Expanded(
          child: MyVideoList(),
        )
      ],
    );
  }
}
