import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomTextField extends StatefulWidget {
  const CustomTextField(
      {super.key,
      this.keyboardType,
      required this.hintText,
      this.autofillHints,
      this.validator,
      this.controller,
      this.onChanged});

  final TextInputType? keyboardType;
  final String hintText;
  final List<String>? autofillHints;
  final String? Function(String?)? validator;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      cursorColor: Theme.of(context).colorScheme.primary,
      controller: _controller,
      keyboardType: widget.keyboardType,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      autofillHints: widget.autofillHints,
      style: AppTextStyles.white14s400w(context).copyWith(color: Colors.white),
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintTextDirection: TextDirection.rtl,
        hintStyle:
            AppTextStyles.white14s400w(context).copyWith(color: Colors.white54),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: const BorderSide(color: Colors.white),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
        ),
        filled: true,
        fillColor: Colors.black.withValues(alpha: 0.3),
      ),
      validator: widget.validator,
      onChanged: widget.onChanged,
    );
  }
}
