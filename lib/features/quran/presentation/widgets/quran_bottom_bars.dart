import 'dart:ui';
import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AnimatedBottomBar extends StatelessWidget {
  const AnimatedBottomBar({
    super.key,
    required this.visible,
    required this.child,
  });

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        alignment: Alignment.topCenter,
        child: visible ? child : const SizedBox.shrink(),
      ),
    );
  }
}

class ReadingBottomBar extends StatelessWidget {
  const ReadingBottomBar({
    super.key,
    required this.onPlay,
    required this.onSearch,
    required this.onJump,
    required this.onFavorite,
    required this.onShare,
  });

  final VoidCallback onPlay;
  final VoidCallback onSearch;
  final VoidCallback onJump;
  final VoidCallback onFavorite;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.primary2 : Colors.white;

    return Padding(
      padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 24.h),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(35.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            decoration: BoxDecoration(
              color: bgColor.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(35.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
                  blurRadius: 20,
                  spreadRadius: 2,
                  offset: const Offset(0, 8),
                )
              ],
            ),
            child: Row(
              children: [
                NavAction(icon: Icons.play_arrow, label: 'تشغيل', onTap: onPlay),
                NavAction(icon: Icons.search, label: 'بحث', onTap: onSearch),
                NavAction(icon: Icons.low_priority, label: 'انتقال', onTap: onJump),
                NavAction(icon: Icons.favorite_border, label: 'مفضلة', onTap: onFavorite),
                NavAction(icon: Icons.ios_share, label: 'مشاركة', onTap: onShare),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NavAction extends StatelessWidget {
  const NavAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary, size: 24.w),
                SizedBox(height: 6.h),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.white10s400w(context).copyWith(
                    color: Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title, style: AppTextStyles.white16s4w(context)),
      onTap: onTap,
    );
  }
}
