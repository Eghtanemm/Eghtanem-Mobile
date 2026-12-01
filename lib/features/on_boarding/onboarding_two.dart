import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/routing/extension.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/utilities/analytics_service.dart';
import 'package:egtanem_application/core/utilities/injection.dart';
import 'package:egtanem_application/core/utilities/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_text_styles.dart';

class SecondPage extends StatelessWidget {
  const SecondPage({super.key});

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(context, designSize: const Size(360, 690));

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/onboarding/onboarding_two.webp"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.fromARGB(120, 0, 0, 0),
                    Colors.black,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('زكاة الوقت تأديته في مرضاة الله',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.white24sbold(context)),
                  SizedBox(height: 25.h),
                  Text(
                    'استمتع بمشاهدة و سماع ما ينفعك في دنياك وآخرتك',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.white22sbold(context),
                  ),
                  SizedBox(height: 120.h),
                  // Button
                  SizedBox(
                    width: double.infinity,
                    height: 50.h,
                    child: ElevatedButton(
                      onPressed: () async {
                        await getIt<AnalyticsService>().logOnboardingComplete();
                        await SharedPrefHelper.setData(
                            Constants.onboarding, true);
                        if (!context.mounted) return;
                        context.pushNamedAndRemoveUntil(
                          Routes.signIn,
                          predicate: (route) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                      ),
                      child: Text(
                        'ابدأ المشاهدة',
                        style: AppTextStyles.white22sbold(context),
                      ),
                    ),
                  ),
                  SizedBox(height: 38.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
