import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/auth/presentation/manager/reset_pasword_cubit/reset_pasword_cubit.dart';
import 'package:egtanem_application/features/auth/presentation/widgets/reset_pass_button.dart';
import 'package:egtanem_application/features/auth/presentation/widgets/reset_pass_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({super.key, required this.email, required this.resetToken});
final String email;
final String resetToken;
  @override
  Widget build(BuildContext context) {
    context.read<ResetPaswordCubit>().email=email;
    context.read<ResetPaswordCubit>().resetToken=resetToken;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: Scaffold(
          backgroundColor: Theme.of(context).colorScheme.surface,
          appBar: _buildAppBar(context),
          body: Form(
            key: context.read<ResetPaswordCubit>().formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Padding(
                  padding: EdgeInsets.only(right: 28.w, bottom: 12.h, top: 40.h),
                  child: Text(
                    'كلمة المرور الجديدة',
                    style: AppTextStyles.white18sbold(context),
                  ),
                ),
                ResetPassTextField(
                  hintText: 'ادخل كلمة المرور الجديدة',
                  controller:context.read<ResetPaswordCubit>().passwordController ,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'الرجاء ادخال كلمة المرور الجديدة';
                    }
                    return null;
                  },
                ), Padding(
                  padding: EdgeInsets.only(right: 28.w, bottom: 12.h, top: 20.h),
                  child: Text(
                    'تاكيد كلمة المرور',
                    style: AppTextStyles.white18sbold(context),
                  ),
                ),
                ResetPassTextField(
                  hintText: 'تاكيد كلمة المرور الجديدة',
                  controller:context.read<ResetPaswordCubit>().confirmPasswordController ,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'الرجاء ادخال كلمة المرور الجديدة';
                    }else if (value != context.read<ResetPaswordCubit>().passwordController.text) {
                      return 'كلمة المرور غير متطابقة';
                    }
                    return null;
                  },
                ),
               const Spacer(),
               ResetPassButton(),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
    PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'اعادة تعيين كلمة المرور',
        style: AppTextStyles.white18sbold(context).copyWith(color: Colors.white),
      ),
    );
  }

}
