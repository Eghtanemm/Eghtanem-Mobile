import 'package:egtanem_application/core/routing/extension.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/auth/presentation/manager/verify_forget_otp_cubit/verify_forget_otp_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ForgotOtpPage extends StatelessWidget {
  const ForgotOtpPage({super.key, required this.email});
  final String email;
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          title: Text('التحقق من الرمز',
              style: AppTextStyles.white24sbold(context)),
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

class OTPInputFields extends StatefulWidget {
  const OTPInputFields({
    super.key,
  });

  @override
  State<OTPInputFields> createState() => _OTPInputFieldsState();
}

class _OTPInputFieldsState extends State<OTPInputFields> {
  final List<TextEditingController> _controllers =
      List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  String _otpCode = '';
  String? _errorMessage;

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _onDigitChanged(String value, int index) {
    setState(() {
      _errorMessage = null;
    });

    if (value.isNotEmpty && value.length == 1) {
      // Move to next field
      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    }

    _updateOTPCode();
  }

  void _onKeyPressed(RawKeyEvent event, int index) {
    if (event is RawKeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace) {
      if (_controllers[index].text.isEmpty && index > 0) {
        _focusNodes[index - 1].requestFocus();
      }
    }
  }

  void _updateOTPCode() {
    _otpCode = _controllers.map((controller) => controller.text).join();
    context.read<VerifyForgetOtpCubit>().otpCode = _otpCode;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(6, (index) {
          return SizedBox(
            width: 45.w,
            height: 60.h,
            child: RawKeyboardListener(
              focusNode: FocusNode(),
              onKey: (event) => _onKeyPressed(event, index),
              child: TextField(
                controller: _controllers[index],
                focusNode: _focusNodes[index],
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 1,
                style: AppTextStyles.white24sbold(context),
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: const Color(0xFF2C2C2E),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF48484A),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF48484A),
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFFFF3B30),
                    ),
                  ),
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                onChanged: (value) => _onDigitChanged(value, index),
              ),
            ),
          );
        }),
      ),
    );
  }
}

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
    return BlocListener<VerifyForgetOtpCubit, VerifyForgetOtpState>(
      listener: (context, state) {
        if (state is VerifyOtpSuccess) {
          setState(() {
            isLoading = false;
          });
          context.pushNamed(Routes.resetPassword, arguments: {
            'email': widget.email,
            'resetToken': state.resetToken
          });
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
            context.read<VerifyForgetOtpCubit>().verifyOtp(email: widget.email);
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
