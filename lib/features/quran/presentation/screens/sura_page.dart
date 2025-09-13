import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/utilities/shred_pref_helper.dart';
import 'package:egtanem_application/core/utilities/string_utils.dart';
import 'package:egtanem_application/features/quran/data/models/surah_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SurahPage extends StatefulWidget {
  final Surah surah;
  final int Page;
  const SurahPage({super.key, required this.surah, this.Page = 0});

  @override
  SurahPageState createState() => SurahPageState();
}

class SurahPageState extends State<SurahPage> {
  bool _showPageStyle = true;
  final Map<int, List<Verse>> _pages = {};

  @override
  void initState() {
    super.initState();
    _groupVersesByPage();
  }

  void _groupVersesByPage() {
    for (var verse in widget.surah.verses) {
      final page = verse.page;
      if (!_pages.containsKey(page)) {
        _pages[page] = [];
      }
      _pages[page]!.add(verse);
    }
  }

  @override
  Widget build(BuildContext context) {
    SharedPrefHelper.setData(
      Constants.sura,
      widget.surah.name.ar,
    );
    return Scaffold(
      backgroundColor: const Color(0xFFF6F0DD),
      appBar: AppBar(
        scrolledUnderElevation: 0.0,
        toolbarHeight: 55.h,
        centerTitle: true,
        backgroundColor: const Color(0xFFF6F0DD),
        shadowColor: AppColors.primary1,
        foregroundColor: AppColors.primary1,
        leading: IconButton(
          icon: Icon(
            _showPageStyle ? Icons.list : Icons.book,
            color: Colors.black,
          ),
          onPressed: () {
            setState(() {
              _showPageStyle = !_showPageStyle;
            });
          },
        ),
        title: Text(
          widget.surah.name.ar,
          style: TextStyle(
            fontSize: 30.sp,
            fontFamily: 'Uthmanic',
            color: AppColors.primary0,
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 20.w),
            child: Container(
              width: 30.w,
              height: 30.w,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10.w),
              ),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child:
                    Icon(Icons.chevron_right, color: Colors.black, size: 21.sp),
              ),
            ),
          ),
        ],
      ),
      body: _buildContentWithBackground(),
    );
  }

  Widget _buildContentWithBackground() {
    if (!_showPageStyle) {
      // List style without background
      return Padding(
        padding: EdgeInsets.only(left: 20.w, right: 20.w, top: 0.h),
        child: _buildVerseList(),
      );
    }

    // Page style with background
    return PageView.builder(
      controller: PageController(initialPage: widget.Page),
      reverse: true,
      itemCount: _pages.length,
      itemBuilder: (context, pageIndex) {
        if (pageIndex == 0) {
          return Column(
            children: [
              _suraFirstPage(),
            ],
          );
        }
        return _buildPageForIndex(pageIndex);
      },
    );
  }

  Widget _buildPageForIndex(int pageIndex) {
    final pageNumber = _pages.keys.elementAt(pageIndex);
    final verses = _pages[pageNumber]!;
    SharedPrefHelper.setData(Constants.page, pageIndex);
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
            ),
            child: Column(
              children: [
                Padding(
                  padding:
                      EdgeInsets.only(bottom: 14.h, right: 24.w, left: 24.w),
                  child: RichText(
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.justify,
                    text: TextSpan(
                      children: _buildPageTextSpans(verses),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<TextSpan> _buildPageTextSpans(List<Verse> verses) {
    List<TextSpan> spans = [];
    for (var verse in verses) {
      spans.addAll([
        TextSpan(
          text: '${verse.text.ar} ',
          style: TextStyle(
            fontSize: 21.sp,
            fontFamily: 'Uthmanic',
            fontWeight: FontWeight.w400,
            color: Colors.black,
            height: 1.5,
          ),
        ),
        TextSpan(
          text: ' ﴿${convertToArabicNumeral(verse.number)}﴾ ',
          style: TextStyle(
            fontSize: 8.sp,
            color: AppColors.primary0,
          ),
        ),
      ]);
    }
    return spans;
  }

  Widget _suraFirstPage() {
    final pageNumber = _pages.keys.elementAt(0);
    final verses = _pages[pageNumber]!;
    return Container(
      decoration: BoxDecoration(),
      child: Padding(
        padding: EdgeInsets.only(bottom: 14.h, top: 6.h),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  'assets/images/sura_bar.png',
                  height: 50.h,
                  width: double.infinity,
                  fit: BoxFit.fitWidth,
                ),
                Text(
                  'سورة ${widget.surah.name.ar}',
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontFamily: 'thuluth',
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            if (widget.surah.name.ar != 'الفاتحة' &&
                widget.surah.name.ar != 'التوبة')
              Image.asset(
                'assets/images/basmallah.png',
                height: 25.h,
                fit: BoxFit.contain,
              ),
            Padding(
              padding: EdgeInsets.only(
                  top: 0.h, bottom: 10.h, right: 14.w, left: 14.w),
              child: RichText(
                textDirection: TextDirection.rtl,
                textAlign: widget.surah.name.ar == 'الفاتحة' ||
                        widget.surah.name.ar == 'البقرة'
                    ? TextAlign.center
                    : TextAlign.justify,
                text: TextSpan(
                  children: _buildPageTextSpans(verses),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerseList() {
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      itemCount: widget.surah.verses.length,
      separatorBuilder: (context, index) => SizedBox(height: 24.h),
      itemBuilder: (context, index) {
        final verse = widget.surah.verses[index];
        return Stack(
          children: [
            Positioned(
              right: 0,
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: AppColors.primary0.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  convertToArabicNumeral(verse.number),
                  style: TextStyle(
                    fontSize: 22.sp,
                    color: AppColors.primary0,
                  ),
                ),
              ),
            ),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: EdgeInsets.only(top: 8.h, right: 50.w),
                child: Align(
                  alignment: Alignment.topRight,
                  child: Text(
                    verse.text.ar,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontFamily: 'hafs',
                      color: Colors.black,
                      height: 1.8,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
