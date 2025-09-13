import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/quran/data/models/surah_model.dart'
    as surah_data;
import 'package:egtanem_application/features/quran/presentation/screens/sura_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SurahContainer extends StatefulWidget {
  const SurahContainer({
    super.key,
    required this.surahs,
    this.sura,
    this.page,
  });
  final String? sura;
  final int? page;
  final List<surah_data.Surah> surahs;

  @override
  State<SurahContainer> createState() => _SurahContainerState();
}

class _SurahContainerState extends State<SurahContainer> {
  @override
  void initState() {
    if (widget.sura != null && widget.sura!.isNotEmpty) {
      final surah = widget.surahs;
      for (var v = 0; v < surah.length; v++) {
        if (surah[v].name.ar == widget.sura) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SurahPage(
                  Page: widget.page ?? 0,
                  surah: surah[v],
                ),
              ),
            );
          });
        }
      }
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 20.h, bottom: 30.h),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView.separated(
          physics: BouncingScrollPhysics(),
          itemCount: widget.surahs.length,
          separatorBuilder: (context, index) => Divider(
            color: Colors.white.withValues(alpha: 0.1),
            height: 1.h,
          ),
          itemBuilder: (context, index) {
            final surah = widget.surahs[index];
            return ListTile(
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
              leading: Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: AppColors.primary0.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  surah.number.toString(),
                  style: AppTextStyles.headingsH4.copyWith(
                    color: AppColors.primary0,
                    fontFamily: 'hafs',
                  ),
                ),
              ),
              title: Text(
                surah.name.ar,
                style: AppTextStyles.headingsH2.copyWith(
                  color: Colors.white,
                  fontFamily: 'hafs',
                ),
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                color: Colors.white.withValues(alpha: 0.5),
                size: 16.w,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SurahPage(
                      surah: surah,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
