import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/quran/data/models/quran_ayah.dart';
import 'package:egtanem_application/features/quran/data/models/quran_surah.dart';
import 'package:egtanem_application/features/quran/presentation/widgets/sura_page_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AyahTafsirLayout extends StatelessWidget {
  const AyahTafsirLayout({
    super.key,
    required this.payload,
    required this.fontSize,
    required this.favoriteKeys,
    required this.ayahKeys,
    required this.onAyahTap,
  });

  final SurahPayload payload;
  final double fontSize;
  final Set<String> favoriteKeys;
  final Map<int, GlobalKey> ayahKeys;
  final ValueChanged<QuranAyah> onAyahTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SurahHeader(surah: payload.surah),
        SizedBox(height: 18.h),
        ...payload.ayahs.map(
          (ayah) {
            final key = ayahKeys.putIfAbsent(
              ayah.ayahNumber,
              GlobalKey.new,
            );
            return AyahTile(
              key: key,
              ayah: ayah,
              fontSize: fontSize,
              isFavorite: favoriteKeys.contains(ayah.verseKey),
              onTap: () => onAyahTap(ayah),
            );
          },
        ),
      ],
    );
  }
}

class SurahHeader extends StatelessWidget {
  const SurahHeader({super.key, required this.surah});

  final QuranSurah surah;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        children: [
          Text(
            'سورة ${surah.nameAr}',
            style: AppTextStyles.white24sbold(context).copyWith(
              fontFamily: 'thuluth',
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            '${surah.revelationType} - ${surah.ayahCount} آية',
            style: AppTextStyles.white14s400w(context)
                .copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class AyahTile extends StatelessWidget {
  const AyahTile({
    super.key,
    required this.ayah,
    required this.fontSize,
    required this.isFavorite,
    required this.onTap,
  });

  final QuranAyah ayah;
  final double fontSize;
  final bool isFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8.r),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: 10.h),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: const Color(0xFFE7DEC9)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AyahNumber(number: ayah.ayahNumber),
                  const Spacer(),
                  if (isFavorite)
                    Icon(
                      Icons.favorite,
                      color: Theme.of(context).colorScheme.primary,
                      size: 18,
                    ),
                ],
              ),
              SizedBox(height: 8.h),
              Text(
                ayah.text,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: const Color(0xFF151513),
                  fontFamily: 'Uthmanic',
                  fontSize: fontSize,
                  height: 2.05,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AyahNumber extends StatelessWidget {
  const AyahNumber({super.key, required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34.w,
      height: 34.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
        shape: BoxShape.circle,
        border: Border.all(color: Theme.of(context).colorScheme.primary),
      ),
      child: Text(
        number.toString(),
        style: AppTextStyles.white12s400w(context).copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
