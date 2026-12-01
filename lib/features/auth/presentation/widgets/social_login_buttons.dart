import 'package:egtanem_application/features/auth/presentation/manager/social_login_cubit/social_login_cubit.dart';
import 'package:egtanem_application/features/auth/presentation/manager/social_login_cubit/social_login_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_text_styles.dart';

class SocialLoginButtons extends StatelessWidget {
  const SocialLoginButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final loading =
        context.watch<SocialLoginCubit>().state is SocialLoginLoading;
    final showApple = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          _GoogleSignInButton(
            enabled: !loading,
            onPressed: () =>
                context.read<SocialLoginCubit>().signInWithGoogle(),
          ),
          if (showApple) ...[
            SizedBox(height: 12.h),
            _SocialButton(
              label: 'المتابعة باستخدام Apple',
              icon: Icons.apple,
              enabled: !loading,
              onPressed: () =>
                  context.read<SocialLoginCubit>().signInWithApple(),
            ),
          ],
        ],
      ),
    );
  }
}

class _GoogleSignInButton extends StatelessWidget {
  const _GoogleSignInButton({
    required this.onPressed,
    required this.enabled,
  });

  final VoidCallback onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.6,
      child: SizedBox(
        width: double.infinity,
        height: 40.h,
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4.r),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: BorderRadius.circular(4.r),
            child: Ink(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4.r),
                border: Border.all(color: const Color(0xFF747775)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/icons/google_logo.svg',
                    width: 18.w,
                    height: 18.w,
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    'Sign in with Google',
                    style: TextStyle(
                      color: const Color(0xFF1F1F1F),
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.onPressed,
    required this.enabled,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final bool enabled;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48.h,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        onPressed: enabled ? onPressed : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 20.sp),
              SizedBox(width: 8.w),
            ],
            Text(
              label,
              style: AppTextStyles.white14s400w(context)
                  .copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
