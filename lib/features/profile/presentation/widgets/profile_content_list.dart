import 'package:egtanem_application/features/profile/presentation/widgets/profile_content_item.dart';
import 'package:flutter/material.dart';

class ProfileContentList extends StatelessWidget {
  const ProfileContentList({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        childAspectRatio: 3 / 4,
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: 13,
      padding: EdgeInsets.symmetric(horizontal: 12),
      itemBuilder: (context, index) => ProfileContentItem(),
    );
  }
}
