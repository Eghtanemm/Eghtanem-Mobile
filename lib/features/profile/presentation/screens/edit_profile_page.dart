import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/widgets/custom_back_button.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/edit_profile_body.dart';
import 'package:egtanem_application/core/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';

class EditProfilePage extends StatelessWidget {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: const CustomAppBar(
        isTransparent: true,
        title: 'تعديل الملف الشخصي',
        actions: [CustomBackButton()],
      ),
      body: EditProfileBody(),
    );
  }
}
