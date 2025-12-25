import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/quran/data/models/sura_model.dart';
import 'package:egtanem_application/features/quran/presentation/screens/sura_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SurahContainer extends StatefulWidget {
  const SurahContainer({
    super.key,
    this.sura,
    this.page,
  });
  final String? sura;
  final int? page;

  @override
  State<SurahContainer> createState() => _SurahContainerState();
}

class _SurahContainerState extends State<SurahContainer> {
  final List<SuraModel> surahs = [
    SuraModel(name: 'الفاتحة', startNumber: 1),
    SuraModel(name: 'البقرة', startNumber: 2),
    SuraModel(name: 'آل عمران', startNumber: 50),
    SuraModel(name: 'النساء', startNumber: 77),
    SuraModel(name: 'المائدة', startNumber: 106),
    SuraModel(name: 'الأنعام', startNumber: 128),
    SuraModel(name: 'الأعراف', startNumber: 151),
    SuraModel(name: 'الأنفال', startNumber: 177),
    SuraModel(name: 'التوبة', startNumber: 187),
    SuraModel(name: 'يونس', startNumber: 208),
    SuraModel(name: 'هود', startNumber: 221),
    SuraModel(name: 'يوسف', startNumber: 235),
    SuraModel(name: 'الرعد', startNumber: 249),
    SuraModel(name: 'إبراهيم', startNumber: 255),
    SuraModel(name: 'الحجر', startNumber: 262),
    SuraModel(name: 'النحل', startNumber: 267),
    SuraModel(name: 'الإسراء', startNumber: 282),
    SuraModel(name: 'الكهف', startNumber: 293),
    SuraModel(name: 'مريم', startNumber: 305),
    SuraModel(name: 'طه', startNumber: 312),
    SuraModel(name: 'الأنبياء', startNumber: 322),
    SuraModel(name: 'الحج', startNumber: 332),
    SuraModel(name: 'المؤمنون', startNumber: 342),
    SuraModel(name: 'النور', startNumber: 350),
    SuraModel(name: 'الفرقان', startNumber: 359),
    SuraModel(name: 'الشعراء', startNumber: 367),
    SuraModel(name: 'النمل', startNumber: 377),
    SuraModel(name: 'القصص', startNumber: 385),
    SuraModel(name: 'العنكبوت', startNumber: 396),
    SuraModel(name: 'الروم', startNumber: 404),
    SuraModel(name: 'لقمان', startNumber: 411),
    SuraModel(name: 'السجدة', startNumber: 415),
    SuraModel(name: 'الأحزاب', startNumber: 418),
    SuraModel(name: 'سبأ', startNumber: 428),
    SuraModel(name: 'فاطر', startNumber: 434),
    SuraModel(name: 'يس', startNumber: 440),
    SuraModel(name: 'الصافات', startNumber: 446),
    SuraModel(name: 'ص', startNumber: 453),
    SuraModel(name: 'الزمر', startNumber: 458),
    SuraModel(name: 'غافر', startNumber: 467),
    SuraModel(name: 'فصلت', startNumber: 477),
    SuraModel(name: 'الشورى', startNumber: 483),
    SuraModel(name: 'الزخرف', startNumber: 489),
    SuraModel(name: 'الدخان', startNumber: 496),
    SuraModel(name: 'الجاثية', startNumber: 499),
    SuraModel(name: 'الأحقاف', startNumber: 502),
    SuraModel(name: 'محمد', startNumber: 507),
    SuraModel(name: 'الفتح', startNumber: 511),
    SuraModel(name: 'الحجرات', startNumber: 515),
    SuraModel(name: 'ق', startNumber: 518),
    SuraModel(name: 'الذاريات', startNumber: 520),
    SuraModel(name: 'الطور', startNumber: 523),
    SuraModel(name: 'النجم', startNumber: 526),
    SuraModel(name: 'القمر', startNumber: 528),
    SuraModel(name: 'الرحمن', startNumber: 531),
    SuraModel(name: 'الواقعة', startNumber: 534),
    SuraModel(name: 'الحديد', startNumber: 537),
    SuraModel(name: 'المجادلة', startNumber: 542),
    SuraModel(name: 'الحشر', startNumber: 546),
    SuraModel(name: 'الممتحنة', startNumber: 549),
    SuraModel(name: 'الصف', startNumber: 551),
    SuraModel(name: 'الجمعة', startNumber: 553),
    SuraModel(name: 'المنافقون', startNumber: 554),
    SuraModel(name: 'التغابن', startNumber: 556),
    SuraModel(name: 'الطلاق', startNumber: 558),
    SuraModel(name: 'التحريم', startNumber: 560),
    SuraModel(name: 'الملك', startNumber: 562),
    SuraModel(name: 'القلم', startNumber: 564),
    SuraModel(name: 'الحاقة', startNumber: 566),
    SuraModel(name: 'المعارج', startNumber: 568),
    SuraModel(name: 'نوح', startNumber: 570),
    SuraModel(name: 'الجن', startNumber: 572),
    SuraModel(name: 'المزمل', startNumber: 574),
    SuraModel(name: 'المدثر', startNumber: 575),
    SuraModel(name: 'القيامة', startNumber: 577),
    SuraModel(name: 'الإنسان', startNumber: 578),
    SuraModel(name: 'المرسلات', startNumber: 580),
    SuraModel(name: 'النبأ', startNumber: 582),
    SuraModel(name: 'النازعات', startNumber: 583),
    SuraModel(name: 'عبس', startNumber: 585),
    SuraModel(name: 'التكوير', startNumber: 586),
    SuraModel(name: 'الانفطار', startNumber: 587),
    SuraModel(name: 'المطففين', startNumber: 587),
    SuraModel(name: 'الانشقاق', startNumber: 589),
    SuraModel(name: 'البروج', startNumber: 590),
    SuraModel(name: 'الطارق', startNumber: 591),
    SuraModel(name: 'الأعلى', startNumber: 591),
    SuraModel(name: 'الغاشية', startNumber: 592),
    SuraModel(name: 'الفجر', startNumber: 593),
    SuraModel(name: 'البلد', startNumber: 594),
    SuraModel(name: 'الشمس', startNumber: 595),
    SuraModel(name: 'الليل', startNumber: 595),
    SuraModel(name: 'الضحى', startNumber: 596),
    SuraModel(name: 'الشرح', startNumber: 596),
    SuraModel(name: 'التين', startNumber: 597),
    SuraModel(name: 'العلق', startNumber: 597),
    SuraModel(name: 'القدر', startNumber: 598),
    SuraModel(name: 'البينة', startNumber: 598),
    SuraModel(name: 'الزلزلة', startNumber: 599),
    SuraModel(name: 'العاديات', startNumber: 599),
    SuraModel(name: 'القارعة', startNumber: 600),
    SuraModel(name: 'التكاثر', startNumber: 600),
    SuraModel(name: 'العصر', startNumber: 601),
    SuraModel(name: 'الهمزة', startNumber: 601),
    SuraModel(name: 'الفيل', startNumber: 601),
    SuraModel(name: 'قريش', startNumber: 602),
    SuraModel(name: 'الماعون', startNumber: 602),
    SuraModel(name: 'الكوثر', startNumber: 602),
    SuraModel(name: 'الكافرون', startNumber: 603),
    SuraModel(name: 'النصر', startNumber: 603),
    SuraModel(name: 'المسد', startNumber: 603),
    SuraModel(name: 'الإخلاص', startNumber: 604),
    SuraModel(name: 'الفلق', startNumber: 604),
    SuraModel(name: 'الناس', startNumber: 604),
  ];
  @override
  void initState() {
    // if (widget.sura != null && widget.sura!.isNotEmpty) {
    //   for (var v = 0; v < surahs.length; v++) {
    //     if (surahs[v].name == widget.sura) {
    //       WidgetsBinding.instance.addPostFrameCallback((_) {
    //         Navigator.push(
    //           context,
    //           MaterialPageRoute(
    //             builder: (context) => SuraPage(
    //               Page: widget.page ?? 0,
    //               surah: surahs[v].startNumber,
    //             ),
    //           ),
    //         );
    //       });
    //     }
    //   }
    // }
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
          itemCount: surahs.length,
          separatorBuilder: (context, index) => Divider(
            color: Colors.white.withValues(alpha: 0.1),
            height: 1.h,
          ),
          itemBuilder: (context, index) {
            final surah = surahs[index];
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
                  index.toString(),
                  style: AppTextStyles.white18sbold.copyWith(
                    color: AppColors.primary0,
                    fontFamily: 'hafs',
                  ),
                ),
              ),
              title: Text(
                surah.name,
                style: AppTextStyles.white22sbold.copyWith(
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
                    builder: (context) => SuraPage(
                      surah: surah.startNumber,
                      Page: widget.page ?? 0,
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
