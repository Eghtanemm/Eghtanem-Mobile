import 'package:egtanem_application/core/routing/extension.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/auth/presentation/manager/forget_password_cubit/forget_password_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final TextEditingController _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: _buildAppBar(),
      body: SizedBox(
        height: 690.h,
        child: SafeArea(
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const Spacer(),
            Padding(
              padding: EdgeInsets.only(right: 28.w, bottom: 12.h),
              child: Text(
                'ادخل البريد الألكتروني',
                style: AppTextStyles.white18sbold(context),
              ),
            ),
            BlocListener<ForgetPasswordCubit, ForgetPasswordState>(
              listener: (context, state) {
                if (state is ForgetPasswordSuccess) {
                  setState(() {
                    isLoading = false;
                  });
                  context.pushNamed(Routes.verifyForgetOtp,
                      arguments: _emailController.text);
                } else if (state is ForgetPasswordError) {
                  setState(() {
                    isLoading = false;
                  });
                  final snackBar = SnackBar(
                    content: Text('هناك خطأ ما'),
                    backgroundColor: Colors.redAccent.shade400,
                  );
                  ScaffoldMessenger.of(context).showSnackBar(snackBar);
                } else if (state is ForgetPasswordLoading) {
                  setState(() {
                    isLoading = true;
                  });
                }
              },
              child: Form(key: _formKey, child: _buildEmailField()),
            ),
            const Spacer(
              flex: 2,
            ),
            _buildLoginButton(),
            const Spacer(
              flex: 9,
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildLoginButton() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: SizedBox(
        width: double.infinity,
        height: 50.h,
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.white))
            : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    BlocProvider.of<ForgetPasswordCubit>(context)
                        .forgetPassword(_emailController.text);
                  }
                },
                child: Text(
                  "تسجيل الدخول",
                  style: AppTextStyles.white18sbold(context),
                ),
              ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'نسيت كلمة المرور؟',
        style: AppTextStyles.white24sbold(context),
      ),
    );
  }

  Widget _buildEmailField() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: TextFormField(
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        style:
            AppTextStyles.white14s400w(context).copyWith(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'أدخل بريدك الإلكتروني',
          hintTextDirection: TextDirection.rtl,
          hintStyle: AppTextStyles.white14s400w(context)
              .copyWith(color: Colors.white54),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide:
                BorderSide(color: Theme.of(context).colorScheme.primary),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: const BorderSide(color: Colors.white),
          ),
          filled: true,
          fillColor: Colors.black.withValues(alpha: 0.3),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) return 'البريد الإلكتروني مطلوب';
          final emailRegex = RegExp(
            r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
          );
          return emailRegex.hasMatch(value) ? null : 'بريد إلكتروني غير صالح';
        },
      ),
    );
  }
}
