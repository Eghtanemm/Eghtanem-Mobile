import 'dart:async';
import 'dart:ui';

import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/utilities/search_normalizer.dart';
import 'package:egtanem_application/core/widgets/custom_loading_indicator.dart';
import 'package:egtanem_application/features/quran/data/models/quran_ayah.dart';
import 'package:egtanem_application/features/quran/data/models/quran_page_map.dart';
import 'package:egtanem_application/features/quran/data/models/quran_settings.dart';
import 'package:egtanem_application/features/quran/data/models/quran_surah.dart';
import 'package:egtanem_application/features/quran/data/repositories/quran_repo.dart';
import 'package:egtanem_application/features/quran/presentation/widgets/quran_bottom_bars.dart';
import 'package:egtanem_application/features/quran/presentation/widgets/quran_mushaf_layouts.dart';
import 'package:egtanem_application/features/quran/presentation/widgets/quran_tafsir_layouts.dart';
import 'package:egtanem_application/features/quran/presentation/widgets/sura_page_models.dart';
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
  final _decoratedMushafKey = GlobalKey<DecoratedMushafLayoutState>();
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _ayahKeys = {};
  final Map<int, GlobalKey> _pageKeys = {};

  late Future<SurahPayload> _payloadFuture;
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

  Future<SurahPayload> _loadPayload() async {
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

    return SurahPayload(
      surah: surah,
      ayahs: results[1] as List<QuranAyah>,
    );
  }

  void _setBarsVisible(bool visible) {
    if (_barsVisible == visible || !mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _barsVisible = visible);
    });
  }

  bool _handleScrollNotification(
    ScrollNotification notification,
    SurahPayload payload,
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

  void _scheduleScrollSettled(SurahPayload payload) {
    _scrollIdleTimer?.cancel();
    _scrollIdleTimer = Timer(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      _setBarsVisible(true);
      _rememberVisibleAyah(payload);
    });
  }

  Future<void> _rememberVisibleAyah(SurahPayload payload) async {
    if (_readerLayout != QuranReaderLayout.tafsir) {
      await _rememberVisiblePage(payload);
      return;
    }

    final topLimit = MediaQuery.paddingOf(context).top + 12.h;
    QuranAyah? visibleAyah;
    double? closestDistance;

    for (final ayah in payload.ayahs) {
      final keyContext = _ayahKeys[ayah.ayahNumber]?.currentContext;
      final renderObject = keyContext?.findRenderObject();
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

  Future<void> _rememberVisiblePage(SurahPayload payload) async {
    final topLimit = MediaQuery.paddingOf(context).top + 12.h;
    PageAyahGroup? visibleGroup;
    double? closestDistance;

    for (final group in groupAyahsByPage(payload.ayahs)) {
      final keyContext = _pageKeys[group.page]?.currentContext;
      final renderObject = keyContext?.findRenderObject();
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

  void _scheduleInitialScroll(SurahPayload payload) {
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

  Future<void> _scrollToAyah(int ayahNumber, SurahPayload payload) async {
    if (_readerLayout == QuranReaderLayout.decoratedMushaf) {
      _decoratedMushafKey.currentState?.scrollToAyah(ayahNumber);
      return;
    }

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

  String _formatAyah(QuranAyah ayah, QuranSurah surah) {
    return '${ayah.text}\n[${surah.nameAr}: ${ayah.ayahNumber}]';
  }

  String _formatSurah(SurahPayload payload) {
    final buffer = StringBuffer('سورة ${payload.surah.nameAr}\n\n');
    for (final ayah in payload.ayahs) {
      buffer.write('${ayah.text} (${ayah.ayahNumber}) ');
    }
    return buffer.toString().trim();
  }

  Future<void> _showAyahActions(QuranAyah ayah, QuranSurah surah) async {
    final isFavorite = _favoriteKeys.contains(ayah.verseKey);

    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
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
                  ActionTile(
                    icon: Icons.copy,
                    title: 'نسخ',
                    onTap: () => Navigator.of(sheetContext).pop('copy'),
                  ),
                  ActionTile(
                    icon: Icons.ios_share,
                    title: 'مشاركة',
                    onTap: () => Navigator.of(sheetContext).pop('share'),
                  ),
                  ActionTile(
                    icon: isFavorite ? Icons.favorite : Icons.favorite_border,
                    title: isFavorite ? 'إزالة من المفضلة' : 'إضافة للمفضلة',
                    onTap: () => Navigator.of(sheetContext).pop('favorite'),
                  ),
                  ActionTile(
                    icon: Icons.play_arrow,
                    title: 'تشغيل من هنا',
                    onTap: () => Navigator.of(sheetContext).pop('play'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) return;

    switch (action) {
      case 'copy':
        await _copyAyah(ayah, surah);
        break;
      case 'share':
        await _shareText(_formatAyah(ayah, surah));
        break;
      case 'favorite':
        await _toggleFavorite(ayah);
        break;
      case 'play':
        _showAudioDisabledMessage();
        break;
    }
  }

  void _showFontSheet() {
    var draftSize = _fontSize;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18.r)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (builderContext, setSheetState) {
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
                      Text('حجم الخط',
                          style: AppTextStyles.white18sbold(context)),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'تصغير الخط',
                            color: Theme.of(context).colorScheme.primary,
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
                              activeColor:
                                  Theme.of(context).colorScheme.primary,
                              inactiveColor: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? Colors.white.withValues(alpha: 0.2)
                                  : Colors.black.withValues(alpha: 0.1),
                              value: draftSize.clamp(18, 36).toDouble(),
                              onChanged: (value) {
                                setSheetState(() => draftSize = value);
                                _changeFontSize(value);
                              },
                            ),
                          ),
                          IconButton(
                            tooltip: 'تكبير الخط',
                            color: Theme.of(context).colorScheme.primary,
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

  Future<void> _showInSurahSearch(SurahPayload payload) async {
    final controller = TextEditingController();
    var results = <QuranAyah>[];

    try {
      final selectedAyah = await showModalBottomSheet<int>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Theme.of(context).colorScheme.surface,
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
                            cursorColor: Theme.of(context).colorScheme.primary,
                            style: AppTextStyles.white14s400w(context),
                            decoration: InputDecoration(
                              hintText: 'ابحث داخل السورة',
                              hintStyle:
                                  AppTextStyles.white14s400w(context).copyWith(
                                color: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? Colors.white54
                                    : Colors.black45,
                              ),
                              prefixIcon: Icon(
                                Icons.search,
                                color: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? Colors.white70
                                    : Colors.black54,
                              ),
                              filled: true,
                              fillColor: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? Colors.black.withValues(alpha: 0.25)
                                  : Colors.black.withValues(alpha: 0.05),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: BorderSide(
                                  color: Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? Colors.white.withValues(alpha: 0.18)
                                      : Colors.black.withValues(alpha: 0.1),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: BorderSide(
                                    color:
                                        Theme.of(context).colorScheme.primary),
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
                                      style: AppTextStyles.white14s400w(context)
                                          .copyWith(
                                        color: Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? Colors.white60
                                            : Colors.black54,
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
                                          style: AppTextStyles.white14s400w(
                                                  context)
                                              .copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        subtitle: Text(
                                          ayah.text,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style:
                                              AppTextStyles.white16s4w(context)
                                                  .copyWith(
                                            fontFamily: 'Uthmanic',
                                            height: 1.7,
                                          ),
                                        ),
                                        onTap: () => Navigator.of(sheetContext)
                                            .pop(ayah.ayahNumber),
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

      if (!mounted || selectedAyah == null) return;
      await _scrollToAyah(selectedAyah, payload);
    } finally {
      // Defer disposal to the next frame so Flutter finishes
      // tearing down the sheet's widget tree (including the
      // TextField that still references this controller).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.dispose();
      });
    }
  }

  Future<void> _showJumpDialog(SurahPayload payload) async {
    final controller = TextEditingController();
    final ayahNumber = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: Theme.of(context).colorScheme.surface,
            title:
                Text('انتقال لآية', style: AppTextStyles.white18sbold(context)),
            content: TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              style: AppTextStyles.white16s4w(context),
              cursorColor: Theme.of(context).colorScheme.primary,
              decoration: InputDecoration(
                hintText: 'من 1 إلى ${payload.surah.ayahCount}',
                hintStyle: AppTextStyles.white14s400w(context).copyWith(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white54
                      : Colors.black45,
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide:
                      BorderSide(color: Theme.of(context).colorScheme.primary),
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

    // Defer disposal to the next frame so Flutter finishes
    // tearing down the dialog's widget tree first.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.dispose();
    });
    if (ayahNumber == null) return;
    if (!mounted) return;
    await _scrollToAyah(ayahNumber, payload);
  }

  void _showFavorites(SurahPayload payload) async {
    final favoriteAyahs = payload.ayahs
        .where((ayah) => _favoriteKeys.contains(ayah.verseKey))
        .toList();

    final selectedAyah = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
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
                        style: AppTextStyles.white14s400w(context).copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.black54,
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
                            style: AppTextStyles.white14s400w(context).copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            ayah.text,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.white16s4w(context).copyWith(
                              fontFamily: 'Uthmanic',
                              height: 1.7,
                            ),
                          ),
                          onTap: () =>
                              Navigator.of(sheetContext).pop(ayah.ayahNumber),
                        );
                      },
                    ),
            ),
          ),
        );
      },
    );

    if (!mounted || selectedAyah == null) return;
    await _scrollToAyah(selectedAyah, payload);
  }

  Color _getReaderLayoutBackground(BuildContext context) {
    if (Theme.of(context).brightness == Brightness.dark) {
      return Theme.of(context).colorScheme.surface;
    }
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
      backgroundColor: _getReaderLayoutBackground(context),
      extendBody: true,
      bottomNavigationBar: FutureBuilder<SurahPayload>(
        future: _payloadFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox.shrink();
          final payload = snapshot.data!;
          return AnimatedBottomBar(
            visible: _barsVisible,
            child: ReadingBottomBar(
              onPlay: _showAudioDisabledMessage,
              onSearch: () => _showInSurahSearch(payload),
              onJump: () => _showJumpDialog(payload),
              onFavorite: () => _showFavorites(payload),
              onShare: () => _shareText(_formatSurah(payload)),
            ),
          );
        },
      ),
      body: FutureBuilder<SurahPayload>(
        future: _payloadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Container(
              color: Theme.of(context).colorScheme.surface,
              child: const CustomLoadingIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Container(
              color: Theme.of(context).colorScheme.surface,
              alignment: Alignment.center,
              child: Text(
                'تعذر تحميل السورة',
                style: AppTextStyles.errorStyle(context),
              ),
            );
          }

          final payload = snapshot.data!;
          _scheduleInitialScroll(payload);

          return Directionality(
            textDirection: TextDirection.rtl,
            child: Stack(
              children: [
                NotificationListener<ScrollNotification>(
                  onNotification: (notification) =>
                      _handleScrollNotification(notification, payload),
                  child: _readerLayout == QuranReaderLayout.decoratedMushaf
                      ? DecoratedMushafLayout(
                          key: _decoratedMushafKey,
                          payload: payload,
                          fontSize: _fontSize,
                          pageKeys: _pageKeys,
                          onAyahTap: (ayah) =>
                              _showAyahActions(ayah, payload.surah),
                          initialAyahNumber: widget.initialAyah,
                        )
                      : CustomScrollView(
                          controller: _scrollController,
                          physics: const BouncingScrollPhysics(),
                          slivers: [
                            SliverToBoxAdapter(
                              child: Padding(
                                padding:
                                    EdgeInsets.fromLTRB(18.w, 90.h, 18.w, 92.h),
                                child: switch (_readerLayout) {
                                  QuranReaderLayout.mushaf =>
                                    MushafReadingLayout(
                                      payload: payload,
                                      fontSize: _fontSize,
                                      pageKeys: _pageKeys,
                                      onAyahTap: (ayah) =>
                                          _showAyahActions(ayah, payload.surah),
                                    ),
                                  QuranReaderLayout.tafsir => AyahTafsirLayout(
                                      payload: payload,
                                      fontSize: _fontSize,
                                      favoriteKeys: _favoriteKeys,
                                      ayahKeys: _ayahKeys,
                                      onAyahTap: (ayah) =>
                                          _showAyahActions(ayah, payload.surah),
                                    ),
                                  _ => const SizedBox.shrink(),
                                },
                              ),
                            ),
                          ],
                        ),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  top: _barsVisible ? 0 : -130.h,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(35.r),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            decoration: BoxDecoration(
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? AppColors.primary2.withValues(alpha: 0.85)
                                  : Colors.white.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(35.r),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.1),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(
                                      alpha: Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? 0.3
                                          : 0.08),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                  offset: const Offset(0, 8),
                                )
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  tooltip: 'رجوع',
                                  icon: Icon(Icons.arrow_back,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary),
                                  onPressed: () => Navigator.pop(context),
                                ),
                                Text(
                                  payload.surah.nameAr,
                                  style: AppTextStyles.white22sbold(context)
                                      .copyWith(
                                    color: Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? Colors.white
                                        : Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'حجم الخط',
                                      icon: Icon(Icons.format_size,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary),
                                      onPressed: _showFontSheet,
                                    ),
                                    PopupMenuButton<QuranReaderLayout>(
                                      tooltip: 'طريقة العرض',
                                      initialValue: _readerLayout,
                                      color:
                                          Theme.of(context).colorScheme.surface,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(20.r),
                                      ),
                                      elevation: 12,
                                      position: PopupMenuPosition.under,
                                      icon: Icon(_readerLayoutIcon,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary),
                                      onSelected: _changeReaderLayout,
                                      itemBuilder: (context) => [
                                        PopupMenuItem(
                                          value: QuranReaderLayout.tafsir,
                                          child: _LayoutMenuItem(
                                            icon: Icons.view_agenda_outlined,
                                            title: 'آية وتفسير',
                                            isSelected: _readerLayout ==
                                                QuranReaderLayout.tafsir,
                                          ),
                                        ),
                                        PopupMenuItem(
                                          value: QuranReaderLayout.mushaf,
                                          child: _LayoutMenuItem(
                                            icon: Icons.menu_book,
                                            title: 'قراءة صفحات',
                                            isSelected: _readerLayout ==
                                                QuranReaderLayout.mushaf,
                                          ),
                                        ),
                                        PopupMenuItem(
                                          value:
                                              QuranReaderLayout.decoratedMushaf,
                                          child: _LayoutMenuItem(
                                            icon: Icons.auto_stories,
                                            title: 'مصحف كلاسيكي',
                                            isSelected: _readerLayout ==
                                                QuranReaderLayout
                                                    .decoratedMushaf,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
      decoration: BoxDecoration(
        color: isSelected
            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : (isDark ? Colors.grey[800] : Colors.grey[100]),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isSelected
                    ? Colors.white
                    : (isDark ? Colors.white70 : Colors.black54),
                size: 20.w,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.white14s400w(context).copyWith(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : (isDark ? Colors.white : Colors.black87),
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 15.sp,
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle,
                  color: Theme.of(context).colorScheme.primary, size: 22.w),
          ],
        ),
      ),
    );
  }
}
