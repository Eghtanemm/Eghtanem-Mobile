import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/utilities/shred_pref_helper.dart';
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
          color: AppColors.primary0,
          borderRadius: BorderRadius.circular(12),
          border: BoxBorder.all(color: AppColors.primary2)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            title,
            style:
                AppTextStyles.white20sbold.copyWith(color: AppColors.primary1),
          ),
          Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                  onPressed: changeFn,
                  child: Text(
                    'تغير',
                    style: AppTextStyles.white18sbold
                        .copyWith(color: AppColors.primary2),
                  )),
              Spacer(),
              isPass
                  ? Text(
                      '##########',
                      style: AppTextStyles.white16s4w,
                    )
                  : FutureBuilder(
                      future: SharedPrefHelper.getString(data!),
                      builder: (context, snapshot) => Text(
                        snapshot.data.toString(),
                        style: AppTextStyles.white18sbold,
                      ),
                    ),
            ],
          )
        ],
      ),
    );
  }
}
