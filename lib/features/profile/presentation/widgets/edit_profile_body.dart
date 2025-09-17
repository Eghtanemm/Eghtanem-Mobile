import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/edit_item.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/edit_pass_sheet.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/edit_text_sheet.dart';
import 'package:flutter/material.dart';

class EditProfileBody extends StatelessWidget {
  const EditProfileBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Spacer(
            flex: 3,
          ),
          EditItem(
            title: ':الاسم',
            isPass: false,
            data: Constants.shardName,
            changeFn: () => editTextSheet(
                context: context,
                text: 'تعديل الاسم',
                hint: 'ادخل الاسم الجديد'),
          ),
          Spacer(),
          EditItem(
            title: ':البريد الالكتروني',
            isPass: false,
            data: Constants.shardEmail,
            changeFn: () => editTextSheet(
                context: context,
                text: 'تعديل البريد الالكتروني',
                hint: 'ادخل البريد الجديد'),
          ),
          Spacer(),
          EditItem(
            title: ':كلمة المرور',
            isPass: true,
            changeFn: () => editPassSheet(context: context),
          ),
          Spacer(
            flex: 5,
          ),
        ],
      ),
    );
  }
}
