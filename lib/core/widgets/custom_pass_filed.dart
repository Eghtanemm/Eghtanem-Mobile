import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomPassFiled extends StatefulWidget {
  const CustomPassFiled({
    super.key,
    required this.hint,
  });

  final String hint;

  @override
  State<CustomPassFiled> createState() => _CustomPassFiledState();
}

class _CustomPassFiledState extends State<CustomPassFiled> {
  late TextEditingController passwordController;
  bool obscurePassword = true;

  @override
  void initState() {
    super.initState();
    passwordController = TextEditingController();
  }

  @override
  void dispose() {
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: passwordController,
      obscureText: obscurePassword,
      obscuringCharacter: '#',
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      style: AppTextStyles.white14s400w(context).copyWith(color: Colors.white),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintTextDirection: TextDirection.rtl,
        hintStyle:
            AppTextStyles.white14s400w(context).copyWith(color: Colors.white54),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: const BorderSide(color: Colors.white),
        ),
        filled: true,
        fillColor: Colors.black.withValues(alpha: 0.3),
        suffixIcon: IconButton(
          icon: Icon(
            obscurePassword ? Icons.visibility_off : Icons.visibility,
            color: Colors.white70,
          ),
          onPressed: () {
            setState(() {
              obscurePassword = !obscurePassword;
            });
          },
        ),
      ),
      validator: (value) =>
          (value?.length ?? 0) < 8 ? '8 أحرف على الأقل' : null,
    );
  }
}
