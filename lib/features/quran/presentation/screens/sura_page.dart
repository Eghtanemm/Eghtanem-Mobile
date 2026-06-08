import 'dart:async';
import 'dart:math' as math;

import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/utils/search_normalizer.dart';
import 'package:egtanem_application/core/widgets/custom_loading_indicator.dart';
import 'package:egtanem_application/features/quran/data/models/quran_ayah.dart';
import 'package:egtanem_application/features/quran/data/models/quran_page_map.dart';
import 'package:egtanem_application/features/quran/data/models/quran_settings.dart';
import 'package:egtanem_application/features/quran/data/models/quran_surah.dart';
import 'package:egtanem_application/features/quran/data/repositories/quran_repo.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';

class SuraPage extends StatefulWidget {
  const SuraPage({
    super.key,
    required this.surahId,
    this.initialAyah,
  });

  final int surahId;
  final int? initialAyah;

  @override
  State<SuraPage> createState() => _SuraPageState();
}

class _SuraPageState extends State<SuraPage> {
  final QuranRepository _repository = QuranRepository();
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _ayahKeys = {};
  final Map<int, GlobalKey> _pageKeys = {};

  late Future<_SurahPayload> _payloadFuture;
  Timer? _scrollIdleTimer;
  double _fontSize = QuranSettings.defaults.fontSize;
  QuranReaderLayout _readerLayout = QuranReaderLayout.tafsir;
  Set<String> _favoriteKeys = {};
  bool _barsVisible = true;
  bool _didScrollToInitialAyah = false;
  String? _lastSavedVerseKey;

  @override
  void initState() {
    super.initState();
    _payloadFuture = _loadPayload();
  }

  @override
  void dispose() {
    _scrollIdleTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  Future<_SurahPayload> _loadPayload() async {
    final results = await Future.wait([
      _repository.getSurah(widget.surahId),
      _repository.getAyahs(widget.surahId),
      _repository.getSettings(),
      _repository.getFavoriteVerseKeys(),
    ]);

    final surah = results[0] as QuranSurah?;
    if (surah == null) {
      throw StateError('Surah ${widget.surahId} was not found');
    }

    final settings = results[2] as QuranSettings;
    _fontSize = settings.fontSize;
    _readerLayout = settings.readerLayout;
    _favoriteKeys = results[3] as Set<String>;

    return _SurahPayload(
      surah: surah,
      ayahs: results[1] as List<QuranAyah>,
    );
  }

  void _setBarsVisible(bool visible) {
    if (_barsVisible == visible || !mounted) return;
    setState(() => _barsVisible = visible);
  }

  bool _handleScrollNotification(
    ScrollNotification notification,
    _SurahPayload payload,
  ) {
    if (notification is UserScrollNotification) {
      switch (notification.direction) {
        case ScrollDirection.reverse:
          _setBarsVisible(false);
          break;
        case ScrollDirection.forward:
        case ScrollDirection.idle:
          _setBarsVisible(true);
          break;
      }
    }

    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta ?? 0;
      if (delta > 0) {
        _setBarsVisible(false);
      } else if (delta < 0) {
        _setBarsVisible(true);
      }
      _scheduleScrollSettled(payload);
    }

    if (notification is ScrollEndNotification) {
      _setBarsVisible(true);
      _rememberVisibleAyah(payload);
    }

    return false;
  }

  void _scheduleScrollSettled(_SurahPayload payload) {
    _scrollIdleTimer?.cancel();
    _scrollIdleTimer = Timer(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      _setBarsVisible(true);
      _rememberVisibleAyah(payload);
    });
  }

  Future<void> _rememberVisibleAyah(_SurahPayload payload) async {
    if (_readerLayout != QuranReaderLayout.tafsir) {
      await _rememberVisiblePage(payload);
      return;
    }

    final topLimit = MediaQuery.paddingOf(context).top + 12.h;
    QuranAyah? visibleAyah;
    double? closestDistance;

    for (final ayah in payload.ayahs) {
      final context = _ayahKeys[ayah.ayahNumber]?.currentContext;
      final renderObject = context?.findRenderObject();
      if (renderObject is! RenderBox || !renderObject.hasSize) continue;

      final offset = renderObject.localToGlobal(Offset.zero);
      final distance = (offset.dy - topLimit).abs();
      if (offset.dy >= topLimit &&
          (closestDistance == null || distance < closestDistance)) {
        visibleAyah = ayah;
        closestDistance = distance;
      }
    }

    final ayah =
        visibleAyah ?? (payload.ayahs.isEmpty ? null : payload.ayahs.first);
    if (ayah == null || ayah.verseKey == _lastSavedVerseKey) return;

    _lastSavedVerseKey = ayah.verseKey;
    await _repository.saveLastRead(
      surah: ayah.surahNumber,
      ayah: ayah.ayahNumber,
    );
  }

  Future<void> _rememberVisiblePage(_SurahPayload payload) async {
    final topLimit = MediaQuery.paddingOf(context).top + 12.h;
    _PageAyahGroup? visibleGroup;
    double? closestDistance;

    for (final group in _groupAyahsByPage(payload.ayahs)) {
      final context = _pageKeys[group.page]?.currentContext;
      final renderObject = context?.findRenderObject();
      if (renderObject is! RenderBox || !renderObject.hasSize) continue;

      final offset = renderObject.localToGlobal(Offset.zero);
      final distance = (offset.dy - topLimit).abs();
      if (offset.dy >= topLimit &&
          (closestDistance == null || distance < closestDistance)) {
        visibleGroup = group;
        closestDistance = distance;
      }
    }

    final ayah = visibleGroup?.ayahs.first ??
        (payload.ayahs.isEmpty ? null : payload.ayahs.first);
    if (ayah == null || ayah.verseKey == _lastSavedVerseKey) return;

    _lastSavedVerseKey = ayah.verseKey;
    await _repository.saveLastRead(
      surah: ayah.surahNumber,
      ayah: ayah.ayahNumber,
    );
  }

  void _scheduleInitialScroll(_SurahPayload payload) {
    if (_didScrollToInitialAyah) return;
    final initialAyah = widget.initialAyah;
    if (initialAyah == null || initialAyah <= 1) {
      _didScrollToInitialAyah = true;
      _repository.saveLastRead(surah: payload.surah.id, ayah: 1);
      return;
    }

    _didScrollToInitialAyah = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToAyah(initialAyah, payload);
    });
  }

  Future<void> _scrollToAyah(int ayahNumber, _SurahPayload payload) async {
    final key = _ayahKeys[ayahNumber];
    var keyContext = key?.currentContext;
    if (keyContext == null) {
      final page = QuranPageMap.pageOf(payload.surah.id, ayahNumber);
      keyContext = page == null ? null : _pageKeys[page]?.currentContext;
    }
    if (keyContext == null) return;

    await Scrollable.ensureVisible(
      keyContext,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      alignment: 0.08,
    );

    await _repository.saveLastRead(
      surah: payload.surah.id,
      ayah: ayahNumber,
    );
  }

  Future<void> _changeFontSize(double value) async {
    final nextSize = value.clamp(18, 36).toDouble();
    if (!mounted) return;
    setState(() => _fontSize = nextSize);
    await _repository.saveFontSize(nextSize);
  }

  Future<void> _changeReaderLayout(QuranReaderLayout layout) async {
    if (_readerLayout == layout) return;
    setState(() {
      _readerLayout = layout;
      _barsVisible = true;
    });
    await _repository.saveReaderLayout(layout);
  }

  Future<void> _copyAyah(QuranAyah ayah, QuranSurah surah) async {
    await Clipboard.setData(ClipboardData(text: _formatAyah(ayah, surah)));
    if (!mounted) return;
    _showSnack('تم نسخ الآية');
  }

  Future<void> _shareText(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }

  Future<void> _toggleFavorite(QuranAyah ayah) async {
    final isFavorite = await _repository.toggleFavorite(ayah);
    if (!mounted) return;
    setState(() {
      if (isFavorite) {
        _favoriteKeys.add(ayah.verseKey);
      } else {
        _favoriteKeys.remove(ayah.verseKey);
      }
    });
    _showSnack(isFavorite ? 'تمت الإضافة للمفضلة' : 'تمت الإزالة من المفضلة');
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showAudioDisabledMessage() {
    _showSnack('القراءة نصية فقط في هذه المرحلة');
  }

  void _runAfterModalClosed(VoidCallback callback) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      callback();
    });
  }

  String _formatAyah(QuranAyah ayah, QuranSurah surah) {
    return '${ayah.text}\n[${surah.nameAr}: ${ayah.ayahNumber}]';
  }

  String _formatSurah(_SurahPayload payload) {
    final buffer = StringBuffer('سورة ${payload.surah.nameAr}\n\n');
    for (final ayah in payload.ayahs) {
      buffer.write('${ayah.text} (${ayah.ayahNumber}) ');
    }
    return buffer.toString().trim();
  }

  void _showAyahActions(QuranAyah ayah, QuranSurah surah) {
    final isFavorite = _favoriteKeys.contains(ayah.verseKey);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.primary1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ActionTile(
                    icon: Icons.copy,
                    title: 'نسخ',
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _runAfterModalClosed(() => _copyAyah(ayah, surah));
                    },
                  ),
                  _ActionTile(
                    icon: Icons.ios_share,
                    title: 'مشاركة',
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _runAfterModalClosed(
                        () => _shareText(_formatAyah(ayah, surah)),
                      );
                    },
                  ),
                  _ActionTile(
                    icon: isFavorite ? Icons.favorite : Icons.favorite_border,
                    title: isFavorite ? 'إزالة من المفضلة' : 'إضافة للمفضلة',
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _runAfterModalClosed(() => _toggleFavorite(ayah));
                    },
                  ),
                  _ActionTile(
                    icon: Icons.play_arrow,
                    title: 'تشغيل من هنا',
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _runAfterModalClosed(_showAudioDisabledMessage);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showFontSheet() {
    var draftSize = _fontSize;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.primary1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18.r)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('حجم الخط', style: AppTextStyles.white18sbold),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'تصغير الخط',
                            color: Colors.white,
                            onPressed: () {
                              final nextSize =
                                  (draftSize - 1).clamp(18, 36).toDouble();
                              setSheetState(() => draftSize = nextSize);
                              _changeFontSize(draftSize);
                            },
                            icon: const Icon(Icons.text_decrease),
                          ),
                          Expanded(
                            child: Slider(
                              min: 18,
                              max: 36,
                              divisions: 18,
                              activeColor: AppColors.primary0,
                              inactiveColor:
                                  Colors.white.withValues(alpha: 0.2),
                              value: draftSize.clamp(18, 36).toDouble(),
                              onChanged: (value) {
                                setSheetState(() => draftSize = value);
                                _changeFontSize(value);
                              },
                            ),
                          ),
                          IconButton(
                            tooltip: 'تكبير الخط',
                            color: Colors.white,
                            onPressed: () {
                              final nextSize =
                                  (draftSize + 1).clamp(18, 36).toDouble();
                              setSheetState(() => draftSize = nextSize);
                              _changeFontSize(draftSize);
                            },
                            icon: const Icon(Icons.text_increase),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showInSurahSearch(_SurahPayload payload) async {
    final controller = TextEditingController();
    var results = <QuranAyah>[];

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.primary1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18.r)),
        ),
        builder: (sheetContext) {
          return StatefulBuilder(
            builder: (contentContext, setSheetState) {
              return SafeArea(
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: 16.w,
                      right: 16.w,
                      top: 16.h,
                      bottom:
                          MediaQuery.viewInsetsOf(contentContext).bottom + 16.h,
                    ),
                    child: SizedBox(
                      height: 0.72.sh,
                      child: Column(
                        children: [
                          TextField(
                            controller: controller,
                            autofocus: true,
                            cursorColor: AppColors.primary0,
                            style: AppTextStyles.white14s400w,
                            decoration: InputDecoration(
                              hintText: 'ابحث داخل السورة',
                              hintStyle: AppTextStyles.white14s400w.copyWith(
                                color: Colors.white54,
                              ),
                              prefixIcon: const Icon(
                                Icons.search,
                                color: Colors.white70,
                              ),
                              filled: true,
                              fillColor: Colors.black.withValues(alpha: 0.25),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.18),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide:
                                    const BorderSide(color: AppColors.primary0),
                              ),
                            ),
                            onChanged: (value) {
                              final normalized = normalizeSearchText(value);
                              setSheetState(() {
                                results = normalized.isEmpty
                                    ? <QuranAyah>[]
                                    : payload.ayahs.where((ayah) {
                                        return normalizeSearchText(ayah.text)
                                            .contains(normalized);
                                      }).toList();
                              });
                            },
                          ),
                          SizedBox(height: 12.h),
                          Expanded(
                            child: results.isEmpty
                                ? Center(
                                    child: Text(
                                      'اكتب كلمة للبحث',
                                      style:
                                          AppTextStyles.white14s400w.copyWith(
                                        color: Colors.white60,
                                      ),
                                    ),
                                  )
                                : ListView.builder(
                                    itemCount: results.length,
                                    itemBuilder: (context, index) {
                                      final ayah = results[index];
                                      return ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        title: Text(
                                          'آية ${ayah.ayahNumber}',
                                          style: AppTextStyles.white14s400w
                                              .copyWith(
                                            color: AppColors.primary0,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        subtitle: Text(
                                          ayah.text,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style:
                                              AppTextStyles.white16s4w.copyWith(
                                            fontFamily: 'Uthmanic',
                                            height: 1.7,
                                          ),
                                        ),
                                        onTap: () {
                                          Navigator.of(sheetContext).pop();
                                          _runAfterModalClosed(
                                            () => _scrollToAyah(
                                              ayah.ayahNumber,
                                              payload,
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    } finally {
      controller.dispose();
    }
  }

  Future<void> _showJumpDialog(_SurahPayload payload) async {
    final controller = TextEditingController();
    final ayahNumber = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: AppColors.primary1,
            title: Text('انتقال لآية', style: AppTextStyles.white18sbold),
            content: TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              style: AppTextStyles.white16s4w,
              cursorColor: AppColors.primary0,
              decoration: InputDecoration(
                hintText: 'من 1 إلى ${payload.surah.ayahCount}',
                hintStyle: AppTextStyles.white14s400w.copyWith(
                  color: Colors.white54,
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: AppColors.primary0),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () {
                  final value = int.tryParse(controller.text.trim());
                  if (value == null ||
                      value < 1 ||
                      value > payload.surah.ayahCount) {
                    return;
                  }
                  Navigator.of(dialogContext).pop(value);
                },
                child: const Text('انتقال'),
              ),
            ],
          ),
        );
      },
    );

    controller.dispose();
    if (ayahNumber == null) return;
    if (!mounted) return;
    await _scrollToAyah(ayahNumber, payload);
  }

  void _showFavorites(_SurahPayload payload) {
    final favoriteAyahs = payload.ayahs
        .where((ayah) => _favoriteKeys.contains(ayah.verseKey))
        .toList();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.primary1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              height: 0.56.sh,
              child: favoriteAyahs.isEmpty
                  ? Center(
                      child: Text(
                        'لا توجد آيات مفضلة في هذه السورة',
                        style: AppTextStyles.white14s400w.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.all(16.w),
                      itemCount: favoriteAyahs.length,
                      itemBuilder: (context, index) {
                        final ayah = favoriteAyahs[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'آية ${ayah.ayahNumber}',
                            style: AppTextStyles.white14s400w.copyWith(
                              color: AppColors.primary0,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            ayah.text,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.white16s4w.copyWith(
                              fontFamily: 'Uthmanic',
                              height: 1.7,
                            ),
                          ),
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            _runAfterModalClosed(
                              () => _scrollToAyah(ayah.ayahNumber, payload),
                            );
                          },
                        );
                      },
                    ),
            ),
          ),
        );
      },
    );
  }

  Color get _readerLayoutBackground {
    return switch (_readerLayout) {
      QuranReaderLayout.tafsir => const Color(0xFFFAF7EF),
      QuranReaderLayout.mushaf => const Color(0xFFF5F1E8),
      QuranReaderLayout.decoratedMushaf => const Color(0xFFE8E0D3),
    };
  }

  IconData get _readerLayoutIcon {
    return switch (_readerLayout) {
      QuranReaderLayout.tafsir => Icons.view_agenda_outlined,
      QuranReaderLayout.mushaf => Icons.menu_book,
      QuranReaderLayout.decoratedMushaf => Icons.auto_stories,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _readerLayoutBackground,
      bottomNavigationBar: FutureBuilder<_SurahPayload>(
        future: _payloadFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox.shrink();
          final payload = snapshot.data!;
          return _AnimatedBottomBar(
            visible: _barsVisible,
            child: _ReadingBottomBar(
              onPlay: _showAudioDisabledMessage,
              onSearch: () => _showInSurahSearch(payload),
              onJump: () => _showJumpDialog(payload),
              onFavorite: () => _showFavorites(payload),
              onShare: () => _shareText(_formatSurah(payload)),
            ),
          );
        },
      ),
      body: FutureBuilder<_SurahPayload>(
        future: _payloadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Container(
              color: AppColors.primary1,
              child: const CustomLoadingIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Container(
              color: AppColors.primary1,
              alignment: Alignment.center,
              child: Text(
                'تعذر تحميل السورة',
                style: AppTextStyles.errorStyle,
              ),
            );
          }

          final payload = snapshot.data!;
          _scheduleInitialScroll(payload);

          return Directionality(
            textDirection: TextDirection.rtl,
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) =>
                  _handleScrollNotification(notification, payload),
              child: CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverAppBar(
                    floating: true,
                    snap: true,
                    scrolledUnderElevation: 0,
                    backgroundColor: AppColors.primary1,
                    foregroundColor: Colors.white,
                    centerTitle: true,
                    title: Text(
                      payload.surah.nameAr,
                      style: AppTextStyles.white22sbold,
                    ),
                    leading: IconButton(
                      tooltip: 'رجوع',
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context),
                    ),
                    actions: [
                      PopupMenuButton<QuranReaderLayout>(
                        tooltip: 'طريقة العرض',
                        initialValue: _readerLayout,
                        color: AppColors.primary1,
                        icon: Icon(_readerLayoutIcon),
                        onSelected: _changeReaderLayout,
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: QuranReaderLayout.tafsir,
                            child: _LayoutMenuItem(
                              icon: Icons.view_agenda_outlined,
                              title: 'آية وتفسير',
                              isSelected:
                                  _readerLayout == QuranReaderLayout.tafsir,
                            ),
                          ),
                          PopupMenuItem(
                            value: QuranReaderLayout.mushaf,
                            child: _LayoutMenuItem(
                              icon: Icons.menu_book,
                              title: 'قراءة صفحات',
                              isSelected:
                                  _readerLayout == QuranReaderLayout.mushaf,
                            ),
                          ),
                          PopupMenuItem(
                            value: QuranReaderLayout.decoratedMushaf,
                            child: _LayoutMenuItem(
                              icon: Icons.auto_stories,
                              title: 'مصحف مزخرف',
                              isSelected: _readerLayout ==
                                  QuranReaderLayout.decoratedMushaf,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        tooltip: 'حجم الخط',
                        icon: const Icon(Icons.format_size),
                        onPressed: _showFontSheet,
                      ),
                    ],
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 92.h),
                      child: switch (_readerLayout) {
                        QuranReaderLayout.mushaf => _MushafReadingLayout(
                            payload: payload,
                            fontSize: _fontSize,
                            pageKeys: _pageKeys,
                            onAyahTap: (ayah) =>
                                _showAyahActions(ayah, payload.surah),
                          ),
                        QuranReaderLayout.decoratedMushaf =>
                          _DecoratedMushafLayout(
                            payload: payload,
                            fontSize: _fontSize,
                            pageKeys: _pageKeys,
                            onAyahTap: (ayah) =>
                                _showAyahActions(ayah, payload.surah),
                          ),
                        QuranReaderLayout.tafsir => _AyahTafsirLayout(
                            payload: payload,
                            fontSize: _fontSize,
                            favoriteKeys: _favoriteKeys,
                            ayahKeys: _ayahKeys,
                            onAyahTap: (ayah) =>
                                _showAyahActions(ayah, payload.surah),
                          ),
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SurahHeader extends StatelessWidget {
  const _SurahHeader({required this.surah});

  final QuranSurah surah;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.primary1,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        children: [
          Text(
            'سورة ${surah.nameAr}',
            style: AppTextStyles.white24sbold.copyWith(
              fontFamily: 'thuluth',
              color: AppColors.primary0,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            '${surah.revelationType} - ${surah.ayahCount} آية',
            style: AppTextStyles.white14s400w.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _AyahTafsirLayout extends StatelessWidget {
  const _AyahTafsirLayout({
    required this.payload,
    required this.fontSize,
    required this.favoriteKeys,
    required this.ayahKeys,
    required this.onAyahTap,
  });

  final _SurahPayload payload;
  final double fontSize;
  final Set<String> favoriteKeys;
  final Map<int, GlobalKey> ayahKeys;
  final ValueChanged<QuranAyah> onAyahTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SurahHeader(surah: payload.surah),
        SizedBox(height: 18.h),
        ...payload.ayahs.map(
          (ayah) {
            final key = ayahKeys.putIfAbsent(
              ayah.ayahNumber,
              GlobalKey.new,
            );
            return _AyahTile(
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

class _MushafReadingLayout extends StatelessWidget {
  const _MushafReadingLayout({
    required this.payload,
    required this.fontSize,
    required this.pageKeys,
    required this.onAyahTap,
  });

  final _SurahPayload payload;
  final double fontSize;
  final Map<int, GlobalKey> pageKeys;
  final ValueChanged<QuranAyah> onAyahTap;

  @override
  Widget build(BuildContext context) {
    final groups = _groupAyahsByPage(payload.ayahs);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MushafSurahIntro(surah: payload.surah),
        SizedBox(height: 18.h),
        for (var index = 0; index < groups.length; index++) ...[
          if (index > 0) _PageDivider(page: groups[index].page),
          Container(
            key: pageKeys.putIfAbsent(groups[index].page, GlobalKey.new),
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: _MushafPageText(
              ayahs: groups[index].ayahs,
              fontSize: fontSize,
              onAyahTap: onAyahTap,
              textColor: const Color(0xFF17221B),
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

class _DecoratedMushafLayout extends StatelessWidget {
  const _DecoratedMushafLayout({
    required this.payload,
    required this.fontSize,
    required this.pageKeys,
    required this.onAyahTap,
  });

  final _SurahPayload payload;
  final double fontSize;
  final Map<int, GlobalKey> pageKeys;
  final ValueChanged<QuranAyah> onAyahTap;

  @override
  Widget build(BuildContext context) {
    final groups = _groupAyahsByPage(payload.ayahs);

    return Column(
      children: [
        for (final group in groups)
          _DecoratedMushafPage(
            key: pageKeys.putIfAbsent(group.page, GlobalKey.new),
            surah: payload.surah,
            group: group,
            fontSize: fontSize,
            onAyahTap: onAyahTap,
          ),
      ],
    );
  }
}

class _DecoratedMushafPage extends StatelessWidget {
  const _DecoratedMushafPage({
    super.key,
    required this.surah,
    required this.group,
    required this.fontSize,
    required this.onAyahTap,
  });

  final QuranSurah surah;
  final _PageAyahGroup group;
  final double fontSize;
  final ValueChanged<QuranAyah> onAyahTap;

  @override
  Widget build(BuildContext context) {
    final isFirstPageOfSurah = group.ayahs.any((ayah) => ayah.ayahNumber == 1);
    final showBismillah = isFirstPageOfSurah && surah.id != 1 && surah.id != 9;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 22.h),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F2E8),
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
        painter: const _ClassicMushafFramePainter(),
        child: Padding(
          padding: EdgeInsets.fromLTRB(26.w, 34.h, 26.w, 22.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ClassicMushafHeader(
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
              _MushafPageText(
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
              _ClassicPageNumber(page: group.page),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClassicMushafHeader extends StatelessWidget {
  const _ClassicMushafHeader({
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
          color: const Color(0xFFD9EBD5),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: const Color(0xFF13905A), width: 1.4),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: AppTextStyles.white14s400w.copyWith(
                color: const Color(0xFF124B32),
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              subtitle,
              style: AppTextStyles.white10s400w.copyWith(
                color: const Color(0xFF35644E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassicPageNumber extends StatelessWidget {
  const _ClassicPageNumber({required this.page});

  final int page;

  @override
  Widget build(BuildContext context) {
    if (page <= 0) return const SizedBox.shrink();

    return Align(
      alignment: Alignment.center,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 3.h),
        decoration: BoxDecoration(
          color: const Color(0xFFD9EBD5),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: const Color(0xFF13905A), width: 1.3),
        ),
        child: Text(
          page.toString(),
          style: AppTextStyles.white14s400w.copyWith(
            color: const Color(0xFF124B32),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _ClassicMushafFramePainter extends CustomPainter {
  const _ClassicMushafFramePainter();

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
  bool shouldRepaint(covariant _ClassicMushafFramePainter oldDelegate) {
    return false;
  }
}

class _MushafSurahIntro extends StatelessWidget {
  const _MushafSurahIntro({required this.surah});

  final QuranSurah surah;

  @override
  Widget build(BuildContext context) {
    final showBismillah = surah.id != 1 && surah.id != 9;

    return Column(
      children: [
        Container(
          width: 38.w,
          height: 38.w,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFF244F6D),
            shape: BoxShape.circle,
          ),
          child: Text(
            surah.id.toString(),
            style: AppTextStyles.white18sbold,
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          surah.nameEn,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFF2A5E84),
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
          style: AppTextStyles.white22sbold.copyWith(
            color: const Color(0xFF2A5E84),
            fontFamily: 'thuluth',
          ),
        ),
        if (showBismillah) ...[
          SizedBox(height: 14.h),
          Text(
            'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF17221B),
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

class _MushafPageText extends StatefulWidget {
  const _MushafPageText({
    required this.ayahs,
    required this.fontSize,
    required this.onAyahTap,
    this.textColor = Colors.white,
    this.numberBackgroundColor = const Color(0xFF244F6D),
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
  State<_MushafPageText> createState() => _MushafPageTextState();
}

class _MushafPageTextState extends State<_MushafPageText> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void initState() {
    super.initState();
    _syncRecognizers();
  }

  @override
  void didUpdateWidget(covariant _MushafPageText oldWidget) {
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
            child: _InlineAyahNumber(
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

class _InlineAyahNumber extends StatelessWidget {
  const _InlineAyahNumber({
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
        style: AppTextStyles.white12s400w.copyWith(
          color: textColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _PageDivider extends StatelessWidget {
  const _PageDivider({required this.page});

  final int page;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: 12.h),
      padding: EdgeInsets.symmetric(vertical: 12.h),
      decoration: const BoxDecoration(
        color: Color(0xFF244F6D),
      ),
      alignment: Alignment.center,
      child: Text(
        'الصفحة $page',
        style: AppTextStyles.white22sbold,
      ),
    );
  }
}

class _LayoutMenuItem extends StatelessWidget {
  const _LayoutMenuItem({
    required this.icon,
    required this.title,
    required this.isSelected,
  });

  final IconData icon;
  final String title;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary0),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(title, style: AppTextStyles.white14s400w),
          ),
          if (isSelected)
            const Icon(Icons.check, color: AppColors.primary0, size: 18),
        ],
      ),
    );
  }
}

class _AyahTile extends StatelessWidget {
  const _AyahTile({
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
                  _AyahNumber(number: ayah.ayahNumber),
                  const Spacer(),
                  if (isFavorite)
                    const Icon(
                      Icons.favorite,
                      color: AppColors.primary0,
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

class _AyahNumber extends StatelessWidget {
  const _AyahNumber({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34.w,
      height: 34.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primary0.withValues(alpha: 0.12),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary0),
      ),
      child: Text(
        number.toString(),
        style: AppTextStyles.white12s400w.copyWith(
          color: AppColors.primary0,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _AnimatedBottomBar extends StatelessWidget {
  const _AnimatedBottomBar({
    required this.visible,
    required this.child,
  });

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: ClipRect(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          height: visible ? 72.h : 0,
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: 1,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _ReadingBottomBar extends StatelessWidget {
  const _ReadingBottomBar({
    required this.onPlay,
    required this.onSearch,
    required this.onJump,
    required this.onFavorite,
    required this.onShare,
  });

  final VoidCallback onPlay;
  final VoidCallback onSearch;
  final VoidCallback onJump;
  final VoidCallback onFavorite;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72.h,
      decoration: BoxDecoration(
        color: AppColors.primary1,
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Row(
        children: [
          _NavAction(icon: Icons.play_arrow, label: 'تشغيل', onTap: onPlay),
          _NavAction(icon: Icons.search, label: 'بحث', onTap: onSearch),
          _NavAction(
            icon: Icons.low_priority,
            label: 'انتقال',
            onTap: onJump,
          ),
          _NavAction(
            icon: Icons.favorite_border,
            label: 'مفضلة',
            onTap: onFavorite,
          ),
          _NavAction(icon: Icons.ios_share, label: 'مشاركة', onTap: onShare),
        ],
      ),
    );
  }
}

class _NavAction extends StatelessWidget {
  const _NavAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 72.h,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.primary0, size: 22.w),
              SizedBox(height: 4.h),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.white10s400w.copyWith(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary0),
      title: Text(title, style: AppTextStyles.white16s4w),
      onTap: onTap,
    );
  }
}

class _SurahPayload {
  final QuranSurah surah;
  final List<QuranAyah> ayahs;

  const _SurahPayload({
    required this.surah,
    required this.ayahs,
  });
}

class _PageAyahGroup {
  final int page;
  final List<QuranAyah> ayahs;

  const _PageAyahGroup({
    required this.page,
    required this.ayahs,
  });
}

List<_PageAyahGroup> _groupAyahsByPage(List<QuranAyah> ayahs) {
  final groups = <_PageAyahGroup>[];

  for (final ayah in ayahs) {
    final page = QuranPageMap.pageOf(ayah.surahNumber, ayah.ayahNumber) ?? 0;
    if (groups.isEmpty || groups.last.page != page) {
      groups.add(_PageAyahGroup(page: page, ayahs: [ayah]));
    } else {
      groups.last.ayahs.add(ayah);
    }
  }

  return groups;
}
