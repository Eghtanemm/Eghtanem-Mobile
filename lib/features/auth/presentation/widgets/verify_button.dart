import 'package:egtanem_application/core/routing/extension.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/auth/presentation/manager/verify_otp_cubit/verify_otp_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class VerifyButton extends StatefulWidget {
  const VerifyButton({
    super.key,
    required this.email,
  });
  final String email;

  @override
  State<VerifyButton> createState() => _VerifyButtonState();
}

class _VerifyButtonState extends State<VerifyButton> {
  bool isLoading = false;
  @override
  Widget build(BuildContext context) {
    return BlocListener<VerifyOtpCubit, VerifyOtpState>(
      listener: (context, state) {
        if (state is VerifyOtpSuccess) {
          setState(() {
            isLoading = false;
          });
          context.pushNamed(Routes.navigationBarView);
        } else if (state is VerifyOtpError) {
          setState(() {
            isLoading = false;
          });
          final snackBar = SnackBar(
            content: Text(state.message),
            backgroundColor: Colors.redAccent.shade400,
          );
          ScaffoldMessenger.of(context).showSnackBar(snackBar);
        } else if (state is VerifyOtpLoading) {
          setState(() {
            isLoading = true;
          });
        }
      },
      child: SizedBox(
        width: double.infinity,
        height: 50.h,
        child: ElevatedButton(
          onPressed: () {
            context.read<VerifyOtpCubit>().verifyOtp(email: widget.email);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: isLoading
              ? const CircularProgressIndicator(color: Colors.white)
              : Text('تأكيد الرمز', style: AppTextStyles.white16s4w(context)),
        ),
      ),
    );
  }
}
