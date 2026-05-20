import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/utils/search_normalizer.dart';
import 'package:egtanem_application/core/widgets/custom_back_button.dart';
import 'package:egtanem_application/core/widgets/search_input.dart';
import 'package:egtanem_application/features/hadith/data/models/chapter_model.dart';
import 'package:egtanem_application/features/hadith/presentation/manager/hadith_cubit.dart/hadith_cubit.dart';
import 'package:egtanem_application/features/hadith/presentation/manager/hadith_cubit.dart/hadith_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

import 'hadith_list_screen.dart';
import 'liked_hadith.dart';

class HadithPage extends StatelessWidget {
  const HadithPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HadithCubit()..loadChaptersAndHadiths(),
      child: const _HadithView(),
    );
  }
}

class _HadithView extends StatefulWidget {
  const _HadithView();

  @override
  State<_HadithView> createState() => _HadithViewState();
}

class _HadithViewState extends State<_HadithView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToLikedHadiths(BuildContext context) {
    final cubit = context.read<HadithCubit>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BlocProvider.value(
          value: cubit,
          child: const LikedHadiths(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColors.primary1,
      appBar: AppBar(
        scrolledUnderElevation: 0.0,
        toolbarHeight: 100.h,
        centerTitle: true,
        backgroundColor: AppColors.primary1,
        shadowColor: AppColors.primary1,
        foregroundColor: AppColors.primary1,
        title: Text("الاحاديث", style: AppTextStyles.white24sbold),
        leading: IconButton(
          icon: const Icon(Icons.favorite, color: Colors.red),
          onPressed: () => _navigateToLikedHadiths(context),
        ),
        actions: [
          CustomBackButton(),
        ],
      ),
      body: BlocConsumer<HadithCubit, HadithState>(
        listener: (context, state) {
          if (state is HadithError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is HadithLoading) {
            return _buildShimmerLoading();
          }
          if (state is ChaptersLoaded) {
            return _buildChaptersList(context, state.chapters);
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildChaptersList(BuildContext context, List<Chapter> chapters) {
    final filteredChapters = _filterChapters(chapters);

    return Column(
      children: [
        SizedBox(height: 120.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: SearchInput(
            controller: _searchController,
            hintText: 'ابحث في كتب الاحاديث',
            onChanged: (value) {
              setState(() => _searchQuery = value);
            },
          ),
        ),
        SizedBox(height: 12.h),
        Expanded(
          child: filteredChapters.isEmpty
              ? _buildEmptySearchResult()
              : ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: filteredChapters.length,
                  itemBuilder: (context, index) {
                    final chapter = filteredChapters[index];
                    return Card(
                      color: AppColors.primary2,
                      margin: EdgeInsets.symmetric(vertical: 8.h),
                      child: ListTile(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 8.h,
                        ),
                        title: Text(
                          textDirection: TextDirection.rtl,
                          chapter.arabic,
                          style: AppTextStyles.white20sbold.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        leading: Transform.flip(
                          flipX: true,
                          child: Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.white.withValues(alpha: 0.5),
                            size: 16.w,
                          ),
                        ),
                        onTap: () => _navigateToHadithList(context, chapter),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  List<Chapter> _filterChapters(List<Chapter> chapters) {
    final query = normalizeSearchText(_searchQuery);
    if (query.isEmpty) {
      return chapters;
    }

    return chapters.where((chapter) {
      final arabic = normalizeSearchText(chapter.arabic);
      final english = normalizeSearchText(chapter.english);
      return arabic.contains(query) || english.contains(query);
    }).toList();
  }

  Widget _buildEmptySearchResult() {
    return Padding(
      padding: EdgeInsets.only(top: 80.h),
      child: Center(
        child: Text(
          'لا توجد نتائج مطابقة',
          style: AppTextStyles.white16s4w.copyWith(color: Colors.white70),
        ),
      ),
    );
  }

  void _navigateToHadithList(BuildContext context, Chapter chapter) {
    final cubit = context.read<HadithCubit>();
    cubit.loadHadithsForChapter(chapter.id);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BlocProvider.value(
          value: cubit,
          child: HadithListScreen(chapter: chapter),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 120.h),
      itemCount: 10,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: Colors.grey[800]!,
        highlightColor: Colors.grey[700]!,
        child: Card(
          color: AppColors.primary2,
          margin: EdgeInsets.symmetric(vertical: 8.h),
          child: Container(
            height: 80.h,
            padding: EdgeInsets.all(16.h),
          ),
        ),
      ),
    );
  }
}
