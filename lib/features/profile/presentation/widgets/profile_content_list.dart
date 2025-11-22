import 'package:egtanem_application/features/profile/presentation/widgets/add_video_item.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/profile_content_item.dart';
import 'package:flutter/material.dart';

class ProfileContentList extends StatelessWidget {
  const ProfileContentList({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          childAspectRatio: 3 / 4,
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: 13,
        padding: EdgeInsets.symmetric(horizontal: 12),
        itemBuilder: (context, index) {
          if (index == 0) {
            return AddVideoItem();
          }
          return ProfileContentItem();
        },
      ),
    );
  }
}
