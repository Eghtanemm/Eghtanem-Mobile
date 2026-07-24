import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.actions,
    this.leading,
    this.backgroundColor,
    this.isTransparent = false,
  });

  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget? leading;
  final Color? backgroundColor;
  final bool isTransparent;

  @override
  Widget build(BuildContext context) {
    final fgColor = Theme.of(context).colorScheme.primary;
    
    return AppBar(
      scrolledUnderElevation: 0,
      toolbarHeight: 62.h,
      centerTitle: true,
      elevation: 0,
      backgroundColor: isTransparent 
          ? Colors.transparent 
          : (backgroundColor ?? Theme.of(context).colorScheme.surface),
      foregroundColor: fgColor,
      title: titleWidget ?? (title != null 
          ? Text(
              title!,
              style: AppTextStyles.white24sbold(context).copyWith(
                color: fgColor,
              ),
            ) 
          : const SizedBox.shrink()),
      leading: leading,
      actions: actions,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(62.h);
}
