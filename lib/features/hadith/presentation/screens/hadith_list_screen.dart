import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/utils/search_normalizer.dart';
import 'package:egtanem_application/core/widgets/search_input.dart';
import 'package:egtanem_application/features/hadith/data/models/chapter_model.dart';
import 'package:egtanem_application/features/hadith/data/models/hadith_model.dart';
import 'package:egtanem_application/features/hadith/presentation/manager/hadith_cubit.dart/hadith_cubit.dart';
import 'package:egtanem_application/features/hadith/presentation/manager/hadith_cubit.dart/hadith_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';

class HadithListScreen extends StatefulWidget {
  final Chapter chapter;

  const HadithListScreen({super.key, required this.chapter});

  @override
  State<HadithListScreen> createState() => _HadithListScreenState();
}

class _HadithListScreenState extends State<HadithListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final PageController _pageController = PageController();
  int currentIndex = 0;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<HadithCubit>().loadHadithsForChapter(widget.chapter.id);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _handleSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
      currentIndex = 0;
    });

    if (_pageController.hasClients) {
      _pageController.jumpToPage(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }

        context.read<HadithCubit>().showChapters();
        Navigator.pop(context);
      },
      child: Scaffold(
        extendBody: true,
        backgroundColor: AppColors.primary1,
        appBar: AppBar(
          scrolledUnderElevation: 0.0,
          toolbarHeight: 100.h,
          centerTitle: true,
          backgroundColor: AppColors.primary1,
          shadowColor: AppColors.primary1,
          foregroundColor: AppColors.primary1,
          title: Text(widget.chapter.arabic, style: AppTextStyles.white24sbold),
          leading: const SizedBox(width: 0.0),
          actions: [
            Row(
              children: [
                IconButton(
                  icon: SvgPicture.asset("assets/icons/back_button.svg"),
                  onPressed: () {
                    context.read<HadithCubit>().showChapters();
                    Navigator.pop(context);
                  },
                ),
                SizedBox(width: 35.w),
              ],
            ),
          ],
        ),
        body: BlocBuilder<HadithCubit, HadithState>(
          builder: (context, state) {
            if (state is HadithLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is HadithError) {
              return Center(
                child: Text(
                  'حدث خطأ: ${state.message}',
                  style: AppTextStyles.errorStyle,
                ),
              );
            }
            if (state is HadithLoaded) {
              final chapterHadiths = state.hadithList
                  .where((h) => h.chapterId == widget.chapter.id)
                  .toList();
              final hadiths = _filterHadiths(chapterHadiths);

              if (currentIndex >= hadiths.length && hadiths.isNotEmpty) {
                currentIndex = 0;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_pageController.hasClients) {
                    _pageController.jumpToPage(0);
                  }
                });
              }

              return Column(
                children: [
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    child: SearchInput(
                      controller: _searchController,
                      hintText: 'ابحث في الاحاديث',
                      onChanged: _handleSearchChanged,
                    ),
                  ),
                  Expanded(
                    child: hadiths.isEmpty
                        ? _buildEmptySearchResult()
                        : _hasSearchQuery
                            ? _buildHadithList(
                                hadiths,
                                state.likedHadithList,
                              )
                            : _buildHadithPager(
                                hadiths,
                                state.likedHadithList,
                              ),
                  ),
                ],
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }

  bool get _hasSearchQuery => normalizeSearchText(_searchQuery).isNotEmpty;

  Widget _buildHadithList(List<HadithModel> hadiths, Set<int> likedHadiths) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      itemCount: hadiths.length,
      itemBuilder: (context, index) {
        final hadith = hadiths[index];
        final isLiked = likedHadiths.contains(hadith.id);

        return Card(
          color: const Color(0XFF171715),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: EdgeInsets.symmetric(vertical: 8.h),
          child: Padding(
            padding: EdgeInsets.all(16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(
                        isLiked ? Icons.favorite : Icons.favorite_border,
                        color: isLiked ? Colors.red : Colors.grey,
                      ),
                      onPressed: () {
                        context.read<HadithCubit>().toggleLike(hadith.id);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.share, color: Colors.white70),
                      onPressed: () {
                        SharePlus.instance.share(
                          ShareParams(text: hadith.arabic),
                        );
                      },
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Text(
                  hadith.arabic,
                  textDirection: TextDirection.rtl,
                  style: AppTextStyles.white18sbold.copyWith(height: 1.8),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHadithPager(List<HadithModel> hadiths, Set<int> likedHadiths) {
    return Stack(
      children: [
        PageView.builder(
          controller: _pageController,
          itemCount: hadiths.length,
          onPageChanged: (index) {
            setState(() => currentIndex = index);
          },
          itemBuilder: (context, index) {
            final hadith = hadiths[index];
            return Padding(
              padding: EdgeInsets.only(
                bottom: 130.h,
                top: 16.h,
                left: 16.w,
                right: 16.w,
              ),
              child: SingleChildScrollView(
                child: Container(
                  padding: EdgeInsets.all(20.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFF171715),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    hadith.arabic,
                    textDirection: TextDirection.rtl,
                    style: AppTextStyles.white18sbold.copyWith(height: 1.8),
                  ),
                ),
              ),
            );
          },
        ),
        Positioned(
          bottom: 90.h,
          left: 30.h,
          child: Center(
            child: Text(
              '${currentIndex + 1} / ${hadiths.length}',
              style: AppTextStyles.white18sbold.copyWith(
                fontSize: 13.sp,
                color: Colors.white70,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 24.h,
          left: 16.w,
          right: 16.w,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: const Color(0xFF2C2C2C),
              borderRadius: BorderRadius.circular(40),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.grey[800],
                  child: IconButton(
                    icon: Icon(
                      likedHadiths.contains(hadiths[currentIndex].id)
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: likedHadiths.contains(hadiths[currentIndex].id)
                          ? Colors.red
                          : Colors.grey,
                    ),
                    onPressed: () {
                      context
                          .read<HadithCubit>()
                          .toggleLike(hadiths[currentIndex].id);
                    },
                  ),
                ),
                CircleAvatar(
                  backgroundColor: Colors.grey[800],
                  child: IconButton(
                    icon: const Icon(Icons.share, color: Colors.white),
                    onPressed: () {
                      SharePlus.instance.share(
                        ShareParams(text: hadiths[currentIndex].arabic),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<HadithModel> _filterHadiths(List<HadithModel> hadiths) {
    final query = normalizeSearchText(_searchQuery);
    if (query.isEmpty) {
      return hadiths;
    }

    return hadiths.where((hadith) {
      final arabic = normalizeSearchText(hadith.arabic);
      final english = normalizeSearchText(hadith.english.text);
      final narrator = normalizeSearchText(hadith.english.narrator);
      final idInBook = hadith.idInBook.toString();
      return arabic.contains(query) ||
          english.contains(query) ||
          narrator.contains(query) ||
          idInBook.contains(query);
    }).toList();
  }

  Widget _buildEmptySearchResult() {
    return Center(
      child: Text(
        'لا توجد نتائج مطابقة',
        style: AppTextStyles.white16s4w.copyWith(color: Colors.white70),
      ),
    );
  }
}
