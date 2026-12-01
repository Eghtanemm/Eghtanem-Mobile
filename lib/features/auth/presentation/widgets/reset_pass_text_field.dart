import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ResetPassTextField extends StatefulWidget {
  const ResetPassTextField({
    super.key,
    this.controller,
    required this.hintText,
    this.validator,
  });
  final TextEditingController? controller;
  final String hintText;
  final String? Function(String?)? validator;
  @override
  State<ResetPassTextField> createState() => _ResetPassTextFieldState();
}

class _ResetPassTextFieldState extends State<ResetPassTextField> {
  bool isObscure = true;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 28.w),
      child: TextFormField(
          validator: widget.validator,
          controller: widget.controller,
          obscureText: isObscure,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: AppTextStyles.white14s400w(context),
            suffixIcon: IconButton(
              icon: Icon(
                isObscure ? Icons.visibility_off : Icons.visibility,
                color: Colors.white,
              ),
              onPressed: () {
                setState(() {
                  isObscure = !isObscure;
                });
              },
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: const BorderSide(color: Colors.white),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: const BorderSide(color: Colors.white),
            ),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.3),
          )),
    );
  }
}
