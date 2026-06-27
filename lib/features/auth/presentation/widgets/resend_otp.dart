import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class ResendOTP extends StatelessWidget {
  const ResendOTP({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton(
          onPressed: () {},
          child: Text(
            'إرسال مرة أخرى',
            style:
                AppTextStyles.white10s400w(context).copyWith(color: Theme.of(context).colorScheme.primary),
          ),
        ),
        Text(
          "لم تستلم الرمز؟ ",
          style: AppTextStyles.white10s400w(context),
        ),
      ],
    );
  }
}
