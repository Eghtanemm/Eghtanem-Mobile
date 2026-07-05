import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/utilities/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EditItem extends StatelessWidget {
  const EditItem(
      {super.key,
      required this.title,
      this.data,
      required this.isPass,
      this.changeFn});
  final String title;
  final String? data;
  final bool isPass;
  final void Function()? changeFn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
      height: 120.h,
      width: double.infinity,
      decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(12),
          border: BoxBorder.all(color: Theme.of(context).colorScheme.surfaceContainer)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            title,
            style:
                AppTextStyles.white20sbold(context).copyWith(color: Theme.of(context).colorScheme.surface),
          ),
          Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                  onPressed: changeFn,
                  child: Text(
                    'تغير',
                    style: AppTextStyles.white18sbold(context)
                        .copyWith(color: Theme.of(context).colorScheme.surfaceContainer),
                  )),
              Spacer(),
              isPass
                  ? Text(
                      '##########',
                      style: AppTextStyles.white16s4w(context),
                    )
                  : FutureBuilder(
                      future: SharedPrefHelper.getString(data!),
                      builder: (context, snapshot) => Text(
                        snapshot.data.toString(),
                        style: AppTextStyles.white18sbold(context),
                      ),
                    ),
            ],
          )
        ],
      ),
    );
  }
}
