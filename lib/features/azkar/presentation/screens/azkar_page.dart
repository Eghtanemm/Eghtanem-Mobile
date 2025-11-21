import 'package:egtanem_application/core/widgets/custom_back_button.dart';
import 'package:egtanem_application/features/azkar/data/models/azkar_json.dart';
import 'package:egtanem_application/features/azkar/presentation/widgets/azkar_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../manager/azkar_cubit/azkar_cubit.dart';

class AzkarPage extends StatelessWidget {
  const AzkarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        create: (_) => AzkarCubit(AzkarService())..loadAzkar(),
        child: Scaffold(
            backgroundColor: AppColors.primary1,
            appBar: AppBar(
              scrolledUnderElevation: 0.0,
              toolbarHeight: 100.h,
              centerTitle: true,
              backgroundColor: AppColors.primary1,
              title:
                  Text('الادعية و الاذكار', style: AppTextStyles.white24sbold),
              actions: [
                Row(
                  children: [CustomBackButton()],
                ),
              ],
            ),
            body: AzkarList()));
  }
}
