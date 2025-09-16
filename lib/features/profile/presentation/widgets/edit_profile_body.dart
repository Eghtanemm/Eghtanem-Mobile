import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/edit_item.dart';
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
          ),
          Spacer(),
          EditItem(
            title: ':البريد الالكتروني',
            isPass: false,
            data: Constants.shardEmail,
          ),
          Spacer(),
          EditItem(title: ':الرقم السري', isPass: true),
          Spacer(
            flex: 3,
          ),
        ],
      ),
    );
  }
}
