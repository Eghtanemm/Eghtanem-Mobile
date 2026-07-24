import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/theme/app_images.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/utilities/shared_pref.dart';
import 'package:egtanem_application/core/theme/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class ProfileDetails extends StatelessWidget {
  const ProfileDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SvgPicture.asset(
          AppImages.profileSelectedIcon,
          height: 80.h,
        ),
        SizedBox(height: 10),
        FutureBuilder(
          future: SharedPrefHelper.getString(Constants.shardEmail),
          builder: (context, snapshot) => Text(
            snapshot.data.toString(),
            style: AppTextStyles.white18sbold(context),
          ),
        ),
        SizedBox(height: 10),
        BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'الوضع الليلي',
                  style: AppTextStyles.white14s400w(context),
                ),
                Switch(
                  value: themeMode == ThemeMode.dark,
                  activeColor: Theme.of(context).colorScheme.primary,
                  onChanged: (value) {
                    context.read<ThemeCubit>().toggleTheme();
                  },
                ),
              ],
            );
          },
        ),
        SizedBox(height: 10),
        // Row(
        //   mainAxisAlignment: MainAxisAlignment.center,
        //   children: [
        //     TextButton(
        //       onPressed: () {},
        //       child: Text(
        //         'تتابع : 300',
        //         style: AppTextStyles.white14s400w(context),
        //       ),
        //     ),
        //     SizedBox(width: 20),
        //     TextButton(
        //       onPressed: () {},
        //       child: Text(
        //         'المتابعين : 500',
        //         style: AppTextStyles.white14s400w(context),
        //       ),
        //     ),
        //   ],
        // ),
      ],
    );
  }
}
