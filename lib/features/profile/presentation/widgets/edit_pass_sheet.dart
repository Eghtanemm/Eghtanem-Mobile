import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/widgets/custom_pass_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

editPassSheet({
  required BuildContext context,
}) {
  return showDialog(
    context: context,
    builder: (context) {
      return Dialog(
        child: Container(
            height: 300.h,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'تعديل كلمة المرور',
                  style: AppTextStyles.white20sbold(context),
                ),
                SizedBox(height: 30),
                CustomPassFiled(hint: 'ادخل كلمة المرور القديمة'),
                SizedBox(height: 15),
                CustomPassFiled(hint: 'ادخل كلمة المرور الجديدة'),
                SizedBox(height: 15),
                CustomPassFiled(hint: 'ادخل كلمة المرور الجديدة مرة اخرى'),
                SizedBox(height: 15),
                ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor:
                          WidgetStateProperty.all(Theme.of(context).colorScheme.primary),
                    ),
                    onPressed: () {},
                    child: Text(
                      'تاكيد',
                      style: AppTextStyles.white16s4w(context),
                    ))
              ],
            )),
      );
    },
  );
}
