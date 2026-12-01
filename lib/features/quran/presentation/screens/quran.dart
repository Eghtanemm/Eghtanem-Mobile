import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/utilities/analytics_service.dart';
import 'package:egtanem_application/core/utilities/injection.dart';
import 'package:egtanem_application/core/widgets/custom_app_bar.dart';
import 'package:egtanem_application/core/utilities/search_normalizer.dart';
import 'package:egtanem_application/core/widgets/custom_back_button.dart';
import 'package:egtanem_application/core/widgets/custom_loading_indicator.dart';
import 'package:egtanem_application/core/widgets/search_input.dart';
import 'package:egtanem_application/features/quran/data/models/quran_ayah.dart';
import 'package:egtanem_application/features/quran/data/models/quran_settings.dart';
import 'package:egtanem_application/features/quran/data/models/quran_surah.dart';
import 'package:egtanem_application/features/quran/data/repositories/quran_repo.dart';
import 'package:egtanem_application/features/quran/presentation/screens/sura_page.dart';
import 'package:egtanem_application/features/quran/presentation/widgets/surah_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QuranSubCat extends StatefulWidget {
  final String title;
  final String? sura;
  final int? page;

  const QuranSubCat({
    super.key,
    required this.title,
    this.sura,
    this.page,
  });

  @override
  State<QuranSubCat> createState() => _QuranSubCatState();
}

class _QuranSubCatState extends State<QuranSubCat> {
  final QuranRepository _repository = QuranRepository();
  final TextEditingController _searchController = TextEditingController();

  late Future<_QuranHomeData> _homeFuture;
  Future<List<QuranAyah>>? _searchFuture;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _homeFuture = _loadHomeData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final name = ModalRoute.of(context)?.settings.name;
      if (name == null || name.isEmpty) {
        getIt<AnalyticsService>().logScreen('quran');
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<_QuranHomeData> _loadHomeData() async {
    final results = await Future.wait([
      _repository.getAllSurahs(),
      _repository.getSettings(),
    ]);

    return _QuranHomeData(
      surahs: results[0] as List<QuranSurah>,
      settings: results[1] as QuranSettings,
    );
  }

  void _onSearchChanged(String value) {
    final query = value.trim();
    setState(() {
      _query = query;
      _searchFuture = query.isEmpty ? null : _repository.search(query);
    });
  }

  void _openSurah(QuranSurah surah, {int? ayah}) {
    getIt<AnalyticsService>().logSurahOpen(surah.id);
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: 'sura'),
        builder: (context) => SuraPage(
          surahId: surah.id,
          initialAyah: ayah,
        ),
      ),
    ).then((_) {
      if (mounted) {
        setState(() {
          _homeFuture = _loadHomeData();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: CustomAppBar(
        title: widget.title,
        leading: const SizedBox.shrink(),
        actions: const [CustomBackButton()],
      ),
      body: SafeArea(
        top: false,
        child: FutureBuilder<_QuranHomeData>(
          future: _homeFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CustomLoadingIndicator();
            }

            if (snapshot.hasError) {
              return _ErrorState(
                message: 'تعذر تحميل بيانات القرآن',
                onRetry: () {
                  setState(() {
                    _homeFuture = _loadHomeData();
                  });
                },
              );
            }

            final data = snapshot.data!;
            final normalizedQuery = normalizeSearchText(_query);
            final matchingSurahs = normalizedQuery.isEmpty
                ? <QuranSurah>[]
                : data.surahs.where((surah) {
                    return normalizeSearchText(surah.nameAr)
                            .contains(normalizedQuery) ||
                        normalizeSearchText(surah.nameEn)
                            .contains(normalizedQuery);
                  }).toList();

            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                  child: SearchInput(
                    controller: _searchController,
                    hintText: 'ابحث في السور أو الآيات',
                    onChanged: _onSearchChanged,
                  ),
                ),
                Expanded(
                  child: _query.isEmpty
                      ? _SurahListView(
                          data: data,
                          onSurahTap: _openSurah,
                        )
                      : _SearchView(
                          surahs: matchingSurahs,
                          searchFuture: _searchFuture!,
                          allSurahs: data.surahs,
                          onSurahTap: _openSurah,
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SurahListView extends StatelessWidget {
  const _SurahListView({
    required this.data,
    required this.onSurahTap,
  });

  final _QuranHomeData data;
  final void Function(QuranSurah surah, {int? ayah}) onSurahTap;

  @override
  Widget build(BuildContext context) {
    final lastSurah = data.surahs[data.settings.lastSurah - 1];

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: InkWell(
              borderRadius: BorderRadius.circular(8.r),
              onTap: () => onSurahTap(
                lastSurah,
                ayah: data.settings.lastAyah,
              ),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.bookmark_added_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        'آخر قراءة: ${lastSurah.nameAr} - آية ${data.settings.lastAyah}',
                        style: AppTextStyles.white14s400w(context).copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white
                              : Colors.black87,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 15.w,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white70
                          : Colors.black54,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: SurahContainer(
            surahs: data.surahs,
            onSurahTap: (surah) => onSurahTap(surah),
          ),
        ),
      ],
    );
  }
}

class _SearchView extends StatelessWidget {
  const _SearchView({
    required this.surahs,
    required this.searchFuture,
    required this.allSurahs,
    required this.onSurahTap,
  });

  final List<QuranSurah> surahs;
  final Future<List<QuranAyah>> searchFuture;
  final List<QuranSurah> allSurahs;
  final void Function(QuranSurah surah, {int? ayah}) onSurahTap;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<QuranAyah>>(
      future: searchFuture,
      builder: (context, snapshot) {
        final ayahs = snapshot.data ?? const <QuranAyah>[];
        final isLoading = snapshot.connectionState == ConnectionState.waiting;

        if (isLoading && surahs.isEmpty) {
          return const CustomLoadingIndicator();
        }

        if (!isLoading && surahs.isEmpty && ayahs.isEmpty) {
          return const _EmptyState(message: 'لا توجد نتائج مطابقة');
        }

        return Directionality(
          textDirection: TextDirection.rtl,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 28.h),
            children: [
              if (surahs.isNotEmpty) ...[
                _SectionTitle(title: 'السور'),
                ...surahs.map(
                  (surah) => _SurahSearchTile(
                    surah: surah,
                    onTap: () => onSurahTap(surah),
                  ),
                ),
                SizedBox(height: 12.h),
              ],
              if (ayahs.isNotEmpty) _SectionTitle(title: 'الآيات'),
              ...ayahs.map(
                (ayah) {
                  final surah = allSurahs[ayah.surahNumber - 1];
                  return _AyahSearchTile(
                    ayah: ayah,
                    surah: surah,
                    onTap: () => onSurahTap(
                      surah,
                      ayah: ayah.ayahNumber,
                    ),
                  );
                },
              ),
              if (isLoading)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: const CustomLoadingIndicator(),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _SurahSearchTile extends StatelessWidget {
  const _SurahSearchTile({
    required this.surah,
    required this.onTap,
  });

  final QuranSurah surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(surah.nameAr, style: AppTextStyles.white18sbold(context)),
      subtitle: Text(
        '${surah.ayahCount} آية - ${surah.revelationType}',
        style: AppTextStyles.white12s400w(context).copyWith(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white60
                : Colors.black54),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white60
            : Colors.black38,
        size: 15.w,
      ),
      onTap: onTap,
    );
  }
}

class _AyahSearchTile extends StatelessWidget {
  const _AyahSearchTile({
    required this.ayah,
    required this.surah,
    required this.onTap,
  });

  final QuranAyah ayah;
  final QuranSurah surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8.r),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${surah.nameAr} - آية ${ayah.ayahNumber}',
              style: AppTextStyles.white14s400w(context).copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              ayah.text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.white18sbold(context).copyWith(
                fontFamily: 'Uthmanic',
                height: 1.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Text(
        title,
        style: AppTextStyles.white16s4w(context).copyWith(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white70
              : Colors.black54,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: AppTextStyles.errorStyle(context)),
          SizedBox(height: 12.h),
          TextButton(
            onPressed: onRetry,
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        message,
        style: AppTextStyles.white16s4w(context).copyWith(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white70
              : Colors.black54,
        ),
      ),
    );
  }
}

class _QuranHomeData {
  final List<QuranSurah> surahs;
  final QuranSettings settings;

  const _QuranHomeData({
    required this.surahs,
    required this.settings,
  });
}
