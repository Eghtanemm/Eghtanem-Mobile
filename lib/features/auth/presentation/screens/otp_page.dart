import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/auth/presentation/widgets/otp_input_fields.dart';
import 'package:egtanem_application/features/auth/presentation/widgets/resend_otp.dart';
import 'package:egtanem_application/features/auth/presentation/widgets/verify_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OTPScreen extends StatelessWidget {
  const OTPScreen({super.key, required this.email});
  final String email;
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          title: Text('التحقق من الرمز', style: AppTextStyles.white24sbold(context)),
          centerTitle: true,
          backgroundColor: Theme.of(context).colorScheme.surface,
          elevation: 0,
          foregroundColor: Colors.white,
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 30.h),

                // Header
                Icon(
                  Icons.security,
                  size: 80.h,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 24),

                Text(
                  'أدخل رمز التحقق',
                  style: AppTextStyles.white22sbold(context),
                ),
                SizedBox(height: 8.h),

                Text(
                  'لقد أرسلنا رمز التحقق إلى\n$email',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.white14s400w(context)
                      .copyWith(color: Colors.white54),
                ),
                SizedBox(height: 30.h),

                // OTP Input Fields
                OTPInputFields(),

                SizedBox(height: 20.h),

                // Verify Button
                VerifyButton(
                  email: email,
                ),
                SizedBox(height: 8.h),

                // Resend OTP
                ResendOTP(),

                const Spacer(),

                // Footer
                Text(
                  'من خلال التحقق، فإنك توافق على الشروط والأحكام',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.white10s400w(context)
                      .copyWith(color: Colors.white54),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
