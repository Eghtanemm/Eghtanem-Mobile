import 'package:egtanem_application/core/routing/extension.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class VerifyButton extends StatelessWidget {
  const VerifyButton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: ElevatedButton(
        onPressed: () {
          context.pushNamed(Routes.editProfilePage);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text('تأكيد الرمز', style: AppTextStyles.white16s4w),
      ),
    );
  }
}
