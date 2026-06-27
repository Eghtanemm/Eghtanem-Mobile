import 'package:egtanem_application/core/theme/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppTextStyles {
  const AppTextStyles._();

  static TextStyle white24sbold(BuildContext context) => TextStyle(
    fontSize: 24.sp,
    fontFamily: AppFonts.almarai,
    fontWeight: FontWeight.bold,
    letterSpacing: 0,
    height: 1.4,
    color: Theme.of(context).colorScheme.onSurface,
  );
  static TextStyle white22sbold(BuildContext context) => TextStyle(
    fontSize: 22.sp,
    fontFamily: AppFonts.almarai,
    fontWeight: FontWeight.bold,
    letterSpacing: 0,
    height: 1.4,
    color: Theme.of(context).colorScheme.onSurface,
  );
  static TextStyle white20sbold(BuildContext context) => TextStyle(
    fontSize: 20.sp,
    fontFamily: AppFonts.almarai,
    fontWeight: FontWeight.bold,
    letterSpacing: 0,
    height: 1.4,
    color: Theme.of(context).colorScheme.onSurface,
  );
  static TextStyle white18sbold(BuildContext context) => TextStyle(
    fontSize: 18.sp,
    fontFamily: AppFonts.almarai,
    fontWeight: FontWeight.bold,
    letterSpacing: 0,
    height: 1.4,
    color: Theme.of(context).colorScheme.onSurface,
  );
  static TextStyle white16s4w(BuildContext context) => TextStyle(
    fontSize: 16.sp,
    fontFamily: AppFonts.almarai,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.4,
    color: Theme.of(context).colorScheme.onSurface,
  );
  static TextStyle white14s400w(BuildContext context) => TextStyle(
    fontSize: 14.sp,
    fontFamily: AppFonts.almarai,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.4,
    color: Theme.of(context).colorScheme.onSurface,
  );
  static TextStyle white12s400w(BuildContext context) => TextStyle(
    fontSize: 12.sp,
    fontFamily: AppFonts.almarai,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.4,
    color: Theme.of(context).colorScheme.onSurface,
  );
  static TextStyle white10s400w(BuildContext context) => TextStyle(
    fontSize: 10.sp,
    fontFamily: AppFonts.almarai,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.4,
    color: Theme.of(context).colorScheme.onSurface,
  );
  static TextStyle errorStyle(BuildContext context) => TextStyle(
      fontSize: 18.sp,
      fontFamily: AppFonts.almarai,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.4,
      color: Colors.redAccent);
}
