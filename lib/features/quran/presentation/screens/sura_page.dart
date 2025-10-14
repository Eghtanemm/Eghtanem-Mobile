import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:qcf_quran/qcf_quran.dart';

class SuraPage extends StatelessWidget {
  const SuraPage({super.key, this.surah, this.Page});
  final int? surah;
  final int? Page;
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFFFFFFF),
        body: Padding(
          padding: EdgeInsets.only(top: 25.h),
          child: PageviewQuran(
            initialPageNumber: surah ?? 1,
            sp: 1.1.sp,
            h: 1.h,
            fontSize: 150.sp,
            textColor: Colors.black,
            onLongPress: (surah, verse) {
              print("Long Pressed on verse $surah:$verse");
            },
            onLongPressUp: (surah, verse) {
              print("Long Press Up on verse $surah:$verse");
            },
            onLongPressCancel: (surah, verse) {
              print("Long Press Cancel on verse $surah:$verse");
            },
            onLongPressDown: (surah, verse, details) {
              print(
                  "Long Press Down on verse $surah:$verse @ ${details.globalPosition}");
            },
          ),
        ),
      ),
    );
  }
}
