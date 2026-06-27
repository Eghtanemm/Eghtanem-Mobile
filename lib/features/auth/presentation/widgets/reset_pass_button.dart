import 'package:egtanem_application/core/routing/extension.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/auth/presentation/manager/reset_pasword_cubit/reset_pasword_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ResetPassButton extends StatefulWidget {
  const ResetPassButton({super.key});

  @override
  State<ResetPassButton> createState() => _ResetPassButtonState();
}

class _ResetPassButtonState extends State<ResetPassButton> {
  bool _isLoading = false;
  @override
  Widget build(BuildContext context) {
    return BlocListener<ResetPaswordCubit, ResetPaswordState>(
      listener: (context, state)async {
        if (state is ResetPaswordSuccess) {
          setState(() {
            _isLoading = false;
          });
           final snackBar = SnackBar(
            content: Text('تم تغيير كلمة المرور بنجاح'),
            backgroundColor: Colors.green.shade400,
          );
          ScaffoldMessenger.of(context).showSnackBar(snackBar);
          await Future.delayed(const Duration(seconds: 2));
          if (mounted) {
            context.pushNamedAndRemoveUntil(Routes.signIn,
                predicate: (route) => false);
          }
        } else if (state is ResetPaswordError) {
          setState(() {
            _isLoading = false;
          });
          final snackBar = SnackBar(
            content: Text(state.message),
            backgroundColor: Colors.redAccent.shade400,
          );
          ScaffoldMessenger.of(context).showSnackBar(snackBar);
        } else if (state is ResetPaswordLoading) {
          setState(() {
            _isLoading = true;
          });
        }
      },
      child: Center(
        child: SizedBox(
          width: 0.85.sw,
          height: 50.h,
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white))
              : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  onPressed: _isLoading
                      ? null
                      : () {
                          if (context
                                      .read<ResetPaswordCubit>()
                                      .formKey
                                      .currentState !=
                                  null &&
                              context
                                  .read<ResetPaswordCubit>()
                                  .formKey
                                  .currentState!
                                  .validate()) {
                            context.read<ResetPaswordCubit>().resetPassword();
                          }
                        },
                  child: Text(
                    'تغيير كلمة المرور',
                    style: AppTextStyles.white20sbold(context)
                        .copyWith(color: Colors.white),
                  ),
                ),
        ),
      ),
    );
  }
}
