import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: Text(
          'profile',
          style: AppTextStyles.headingsH3,
        ),
      ),
    );
  }
}
