import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomTextField extends StatefulWidget {
  const CustomTextField(
      {super.key,
      this.keyboardType,
      required this.hintText,
      this.autofillHints,
      this.validator});

  final TextInputType? keyboardType;
  final String hintText;
  final List<String>? autofillHints;
  final String? Function(String?)? validator;

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late TextEditingController controller;

  @override
  void initState() {
    controller = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      cursorColor: AppColors.primary0,
      controller: controller,
      keyboardType: widget.keyboardType,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      autofillHints: widget.autofillHints,
      style: AppTextStyles.white14s400w.copyWith(color: Colors.white),
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintTextDirection: TextDirection.rtl,
        hintStyle: AppTextStyles.white14s400w.copyWith(color: Colors.white54),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: const BorderSide(color: Colors.white),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: const BorderSide(color: AppColors.primary0),
        ),
        filled: true,
        fillColor: Colors.black.withValues(alpha: 0.3),
      ),
      validator: widget.validator,
    );
  }
}
