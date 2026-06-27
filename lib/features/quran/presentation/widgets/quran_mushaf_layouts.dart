import 'dart:math' as math;

import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/quran/data/models/quran_ayah.dart';
import 'package:egtanem_application/features/quran/data/models/quran_page_map.dart';
import 'package:egtanem_application/features/quran/data/models/quran_surah.dart';
import 'package:egtanem_application/features/quran/presentation/widgets/sura_page_models.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MushafReadingLayout extends StatelessWidget {
  const MushafReadingLayout({
    super.key,
    required this.payload,
    required this.fontSize,
    required this.pageKeys,
    required this.onAyahTap,
  });

  final SurahPayload payload;
  final double fontSize;
  final Map<int, GlobalKey> pageKeys;
  final ValueChanged<QuranAyah> onAyahTap;

  @override
  Widget build(BuildContext context) {
    final groups = groupAyahsByPage(payload.ayahs);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MushafSurahIntro(surah: payload.surah),
        SizedBox(height: 18.h),
        for (var index = 0; index < groups.length; index++) ...[
          if (index > 0) PageDivider(page: groups[index].page),
          Container(
            key: pageKeys.putIfAbsent(groups[index].page, GlobalKey.new),
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: MushafPageText(
              ayahs: groups[index].ayahs,
              fontSize: fontSize,
              onAyahTap: onAyahTap,
              textColor: Theme.of(context).colorScheme.onSurface,
              showInlineNumberBadges: false,
              fontSizeOffset: 3,
              lineHeight: 1.95,
            ),
          ),
        ],
      ],
    );
  }
}

class DecoratedMushafLayout extends StatefulWidget {
  const DecoratedMushafLayout({
    super.key,
    required this.payload,
    required this.fontSize,
    required this.pageKeys,
    required this.onAyahTap,
    this.initialAyahNumber,
  });

  final SurahPayload payload;
  final double fontSize;
  final Map<int, GlobalKey> pageKeys;
  final ValueChanged<QuranAyah> onAyahTap;
  final int? initialAyahNumber;

  @override
  State<DecoratedMushafLayout> createState() => DecoratedMushafLayoutState();
}

class DecoratedMushafLayoutState extends State<DecoratedMushafLayout> {
  late final PageController _pageController;
  late final List<PageAyahGroup> _groups;

  @override
  void initState() {
    super.initState();
    _groups = groupAyahsByPage(widget.payload.ayahs);
    int initialPage = 0;
    if (widget.initialAyahNumber != null) {
      final page = QuranPageMap.pageOf(widget.payload.surah.id, widget.initialAyahNumber!) ?? 0;
      initialPage = _groups.indexWhere((g) => g.page == page);
      if (initialPage == -1) initialPage = 0;
    }
    _pageController = PageController(initialPage: initialPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void scrollToAyah(int ayahNumber) {
    final page = QuranPageMap.pageOf(widget.payload.surah.id, ayahNumber) ?? 0;
    final index = _groups.indexWhere((g) => g.page == page);
    if (index != -1 && _pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: _pageController,
      scrollDirection: Axis.vertical,
      physics: const BouncingScrollPhysics(),
      itemCount: _groups.length,
      itemBuilder: (context, index) {
        final group = _groups[index];
        return DecoratedMushafPage(
          key: widget.pageKeys.putIfAbsent(group.page, GlobalKey.new),
          surah: widget.payload.surah,
          group: group,
          fontSize: widget.fontSize,
          onAyahTap: widget.onAyahTap,
        );
      },
    );
  }
}

class DecoratedMushafPage extends StatelessWidget {
  const DecoratedMushafPage({
    super.key,
    required this.surah,
    required this.group,
    required this.fontSize,
    required this.onAyahTap,
  });

  final QuranSurah surah;
  final PageAyahGroup group;
  final double fontSize;
  final ValueChanged<QuranAyah> onAyahTap;

  @override
  Widget build(BuildContext context) {
    final isFirstPageOfSurah = group.ayahs.any((ayah) => ayah.ayahNumber == 1);
    final showBismillah = isFirstPageOfSurah && surah.id != 1 && surah.id != 9;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? Theme.of(context).colorScheme.surface : const Color(0xFFF6F2E8),
        borderRadius: BorderRadius.circular(4.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: CustomPaint(
        painter: const ClassicMushafFramePainter(),
        child: Padding(
          padding: EdgeInsets.fromLTRB(26.w, 34.h, 26.w, 22.h),
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isFirstPageOfSurah)
                  ClassicMushafHeader(
                    title: 'سورة ${surah.nameAr}',
                    subtitle: '${surah.revelationType} - ${surah.ayahCount} آية',
                  ),
                if (showBismillah) ...[
                  SizedBox(height: 14.h),
                  Text(
                    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFF17221B),
                      fontFamily: 'Uthmanic',
                      fontSize: math.max(fontSize + 2, 25),
                      height: 1.65,
                      letterSpacing: 0,
                    ),
                  ),
                ],
                SizedBox(height: 14.h),
                MushafPageText(
                  ayahs: group.ayahs,
                  fontSize: fontSize,
                  onAyahTap: onAyahTap,
                  textColor: const Color(0xFF17221B),
                  numberBackgroundColor: const Color(0xFFE0EBD4),
                  numberTextColor: const Color(0xFF147A48),
                  showInlineNumberBadges: false,
                  fontSizeOffset: 1,
                  lineHeight: 1.85,
                ),
                SizedBox(height: 18.h),
                ClassicPageNumber(page: group.page),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ClassicMushafHeader extends StatelessWidget {
  const ClassicMushafHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: Theme.of(context).colorScheme.primary, width: 1.4),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: AppTextStyles.white14s400w(context).copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              subtitle,
              style: AppTextStyles.white10s400w(context).copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ClassicPageNumber extends StatelessWidget {
  const ClassicPageNumber({super.key, required this.page});

  final int page;

  @override
  Widget build(BuildContext context) {
    if (page <= 0) return const SizedBox.shrink();

    return Align(
      alignment: Alignment.center,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 3.h),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: Theme.of(context).colorScheme.primary, width: 1.3),
        ),
        child: Text(
          page.toString(),
          style: AppTextStyles.white14s400w(context).copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class ClassicMushafFramePainter extends CustomPainter {
  const ClassicMushafFramePainter();

  static const _green = Color(0xFF13905A);
  static const _softGreen = Color(0xFFB7DAB8);

  @override
  void paint(Canvas canvas, Size size) {
    final outer = Rect.fromLTWH(12, 12, size.width - 24, size.height - 24);
    final middle = outer.deflate(8);
    final inner = outer.deflate(14);

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = _green;
    final thinStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = _green.withValues(alpha: 0.75);
    final fill = Paint()
      ..style = PaintingStyle.fill
      ..color = _green;
    final paleFill = Paint()
      ..style = PaintingStyle.fill
      ..color = _softGreen;

    canvas.drawRect(middle, stroke);
    canvas.drawRect(inner, thinStroke);
    _drawEdgeMotifs(canvas, outer, fill, paleFill);
    _drawCornerMedallions(canvas, middle, fill, paleFill);
  }

  void _drawEdgeMotifs(
    Canvas canvas,
    Rect rect,
    Paint fill,
    Paint paleFill,
  ) {
    const step = 8.0;
    const size = 4.0;

    for (var x = rect.left + 10; x <= rect.right - 10; x += step) {
      _drawDiamond(canvas, Offset(x, rect.top), size, fill);
      _drawDiamond(canvas, Offset(x, rect.bottom), size, fill);
      _drawTriangle(
        canvas,
        Offset(x, rect.top + 8),
        size,
        math.pi,
        paleFill,
      );
      _drawTriangle(
        canvas,
        Offset(x, rect.bottom - 8),
        size,
        0,
        paleFill,
      );
    }

    for (var y = rect.top + 10; y <= rect.bottom - 10; y += step) {
      _drawDiamond(canvas, Offset(rect.left, y), size, fill);
      _drawDiamond(canvas, Offset(rect.right, y), size, fill);
      _drawTriangle(
        canvas,
        Offset(rect.left + 8, y),
        size,
        math.pi / 2,
        paleFill,
      );
      _drawTriangle(
        canvas,
        Offset(rect.right - 8, y),
        size,
        -math.pi / 2,
        paleFill,
      );
    }
  }

  void _drawCornerMedallions(
    Canvas canvas,
    Rect rect,
    Paint fill,
    Paint paleFill,
  ) {
    final corners = [
      rect.topLeft,
      rect.topRight,
      rect.bottomRight,
      rect.bottomLeft,
    ];

    for (final corner in corners) {
      canvas.drawCircle(corner, 5.5, paleFill);
      canvas.drawCircle(corner, 3.0, fill);
    }
  }

  void _drawDiamond(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..lineTo(center.dx + radius, center.dy)
      ..lineTo(center.dx, center.dy + radius)
      ..lineTo(center.dx - radius, center.dy)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawTriangle(
    Canvas canvas,
    Offset center,
    double radius,
    double rotation,
    Paint paint,
  ) {
    final path = Path();
    for (var i = 0; i < 3; i++) {
      final angle = rotation + (math.pi * 2 * i / 3);
      final point = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant ClassicMushafFramePainter oldDelegate) {
    return false;
  }
}

class MushafSurahIntro extends StatelessWidget {
  const MushafSurahIntro({super.key, required this.surah});

  final QuranSurah surah;

  @override
  Widget build(BuildContext context) {
    final showBismillah = surah.id != 1 && surah.id != 9;

    return Column(
      children: [
        Container(
          width: 44.w,
          height: 44.w,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(color: Theme.of(context).colorScheme.primary, width: 1.5),
          ),
          child: Text(
            surah.id.toString(),
            style: AppTextStyles.white18sbold(context).copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          surah.nameEn,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontFamily: 'Almarai',
            fontSize: 26.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          surah.nameAr,
          textAlign: TextAlign.center,
          style: AppTextStyles.white22sbold(context).copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontFamily: 'thuluth',
          ),
        ),
        if (showBismillah) ...[
          SizedBox(height: 14.h),
          Text(
            'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontFamily: 'Uthmanic',
              fontSize: 28.sp,
              height: 1.45,
              letterSpacing: 0,
            ),
          ),
        ],
      ],
    );
  }
}

class MushafPageText extends StatefulWidget {
  const MushafPageText({
    super.key,
    required this.ayahs,
    required this.fontSize,
    required this.onAyahTap,
    this.textColor = Colors.white,
    this.numberBackgroundColor = Colors.brown,
    this.numberTextColor = Colors.white,
    this.fontSizeOffset = 6,
    this.lineHeight = 2.05,
    this.showInlineNumberBadges = true,
  });

  final List<QuranAyah> ayahs;
  final double fontSize;
  final ValueChanged<QuranAyah> onAyahTap;
  final Color textColor;
  final Color numberBackgroundColor;
  final Color numberTextColor;
  final double fontSizeOffset;
  final double lineHeight;
  final bool showInlineNumberBadges;

  @override
  State<MushafPageText> createState() => _MushafPageTextState();
}

class _MushafPageTextState extends State<MushafPageText> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void initState() {
    super.initState();
    _syncRecognizers();
  }

  @override
  void didUpdateWidget(covariant MushafPageText oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncRecognizers();
  }

  @override
  void dispose() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    super.dispose();
  }

  void _syncRecognizers() {
    while (_recognizers.length < widget.ayahs.length) {
      _recognizers.add(TapGestureRecognizer());
    }
    while (_recognizers.length > widget.ayahs.length) {
      _recognizers.removeLast().dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];

    for (var index = 0; index < widget.ayahs.length; index++) {
      final ayah = widget.ayahs[index];
      final recognizer = _recognizers[index]
        ..onTap = () => widget.onAyahTap(ayah);

      spans.add(
        TextSpan(
          text: '${ayah.text} ',
          recognizer: recognizer,
        ),
      );
      if (widget.showInlineNumberBadges) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: InlineAyahNumber(
              number: ayah.ayahNumber,
              backgroundColor: widget.numberBackgroundColor,
              textColor: widget.numberTextColor,
            ),
          ),
        );
        spans.add(const TextSpan(text: ' '));
      }
    }

    return RichText(
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.justify,
      text: TextSpan(
        style: TextStyle(
          color: widget.textColor,
          fontFamily: 'Uthmanic',
          fontSize: widget.fontSize + widget.fontSizeOffset,
          height: widget.lineHeight,
          letterSpacing: 0,
        ),
        children: spans,
      ),
    );
  }
}

class InlineAyahNumber extends StatelessWidget {
  const InlineAyahNumber({
    super.key,
    required this.number,
    required this.backgroundColor,
    required this.textColor,
  });

  final int number;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28.w,
      height: 28.w,
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
      ),
      child: Text(
        number.toString(),
        style: AppTextStyles.white12s400w(context).copyWith(
          color: textColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class PageDivider extends StatelessWidget {
  const PageDivider({super.key, required this.page});

  final int page;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
      padding: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20.r),
      ),
      alignment: Alignment.center,
      child: Text(
        'الصفحة $page',
        style: AppTextStyles.white18sbold(context).copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
