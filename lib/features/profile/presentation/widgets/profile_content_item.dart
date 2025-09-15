import 'package:egtanem_application/core/theme/app_images.dart';
import 'package:flutter/material.dart';

class ProfileContentItem extends StatelessWidget {
  const ProfileContentItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.asset(
        AppImages.islamicBg,
        fit: BoxFit.fill,
      ),
    );
  }
}
