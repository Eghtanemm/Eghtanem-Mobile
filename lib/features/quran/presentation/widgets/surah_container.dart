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
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.05),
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
              style: AppTextStyles.white22sbold(context),
            ),
            subtitle: Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Text(
                '${surah.ayahCount} آية - ${surah.revelationType}',
                style: AppTextStyles.white14s400w(context).copyWith(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white60
                      : Colors.black54,
                ),
              ),
            ),
            trailing: Icon(
              Icons.arrow_forward_ios,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white.withValues(alpha: 0.55)
                  : Colors.black.withValues(alpha: 0.3),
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
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.18),
        shape: BoxShape.circle,
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.45),
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        number.toString(),
        style: AppTextStyles.white16s4w(context).copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
