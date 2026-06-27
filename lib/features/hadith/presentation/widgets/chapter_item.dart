import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChapterItem extends StatelessWidget {
  const ChapterItem({super.key, required this.onTap, required this.name});
  final void Function() onTap;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.surfaceContainer,
      margin: EdgeInsets.symmetric(vertical: 8.h),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        title: Text(
          textDirection: TextDirection.rtl,
          name,
          style: AppTextStyles.white20sbold(context).copyWith(color: Colors.white),
        ),
        leading: Transform.flip(
          flipX: true,
          child: Icon(
            Icons.arrow_forward_ios,
            color: Colors.white.withValues(alpha: 0.5),
            size: 16.w,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
