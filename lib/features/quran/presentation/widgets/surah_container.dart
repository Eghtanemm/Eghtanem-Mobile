import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/quran/data/models/quran_surah.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SurahContainer extends StatelessWidget {
  const SurahContainer({
    super.key,
    required this.surahs,
    required this.onSurahTap,
  });

  final List<QuranSurah> surahs;
  final ValueChanged<QuranSurah> onSurahTap;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.only(bottom: 28.h),
        itemCount: surahs.length,
        separatorBuilder: (context, index) => Divider(
          color: Colors.white.withValues(alpha: 0.08),
          height: 1.h,
        ),
        itemBuilder: (context, index) {
          final surah = surahs[index];
          return ListTile(
            contentPadding:
                EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
            leading: _SurahNumber(number: surah.id),
            title: Text(
              surah.nameAr,
              style: AppTextStyles.white22sbold.copyWith(
                color: Colors.white,
              ),
            ),
            subtitle: Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Text(
                '${surah.ayahCount} آية - ${surah.revelationType}',
                style: AppTextStyles.white14s400w.copyWith(
                  color: Colors.white60,
                ),
              ),
            ),
            trailing: Icon(
              Icons.arrow_forward_ios,
              color: Colors.white.withValues(alpha: 0.55),
              size: 16.w,
            ),
            onTap: () => onSurahTap(surah),
          );
        },
      ),
    );
  }
}

class _SurahNumber extends StatelessWidget {
  const _SurahNumber({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42.w,
      height: 42.w,
      decoration: BoxDecoration(
        color: AppColors.primary0.withValues(alpha: 0.18),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.primary0.withValues(alpha: 0.45),
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        number.toString(),
        style: AppTextStyles.white16s4w.copyWith(
          color: AppColors.primary0,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
