import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class IconTextButton extends StatelessWidget {
  final String iconPath;
  final String label;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? labelColor;

  const IconTextButton({
    super.key,
    required this.iconPath,
    required this.label,
    this.onTap,
    this.iconColor,
    this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = labelColor ?? Colors.white;
    final tint = iconColor;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          SvgPicture.asset(
            iconPath,
            width: 24.w,
            height: 24.h,
            colorFilter: tint == null
                ? null
                : ColorFilter.mode(tint, BlendMode.srcIn),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: AppTextStyles.white12s400w.copyWith(color: textColor),
          ),
        ],
      ),
    );
  }
}
