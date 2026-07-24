import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

void customSnackBar(
    {required BuildContext context,
    required String message,
    required Color color}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: color,
      duration: Duration(seconds: 3),
      content: Text(
        message,
        style: AppTextStyles.white14s400w(context),
        textDirection: TextDirection.rtl,
      ),
    ),
  );
}
