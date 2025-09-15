import 'package:egtanem_application/core/widgets/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';
import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/hadith/data/models/chapter_model.dart';
import 'package:egtanem_application/features/hadith/presentation/manager/hadith_cubit.dart/hadith_cubit.dart';
import 'package:egtanem_application/features/hadith/presentation/manager/hadith_cubit.dart/hadith_state.dart';
import 'liked_hadith.dart';
import 'hadith_list_screen.dart';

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

class _HadithView extends StatelessWidget {
  const _HadithView();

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
          if (state is HadithLoaded) {
            return Column(
              children: [
                _buildBackButton(context),
                Expanded(child: _buildHadithList(state)),
              ],
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Align(
        alignment: Alignment.centerLeft,
        child: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.read<HadithCubit>().showChapters(),
        ),
      ),
    );
  }

  Widget _buildChaptersList(BuildContext context, List<Chapter> chapters) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 47.h),
      itemCount: chapters.length,
      itemBuilder: (context, index) {
        final chapter = chapters[index];
        return Card(
          color: AppColors.primary2,
          margin: EdgeInsets.symmetric(vertical: 8.h),
          child: ListTile(
            contentPadding:
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            title: Text(
              textDirection: TextDirection.rtl,
              chapter.arabic,
              style: AppTextStyles.white20sbold.copyWith(color: Colors.white),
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
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 47.h),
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

  Widget _buildHadithList(HadithLoaded state) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      itemCount: state.hadithList.length,
      itemBuilder: (context, index) {
        final hadith = state.hadithList[index];
        final isLiked = state.likedHadithList.contains(hadith.id);
        return Card(
          color: const Color(0XFF171715),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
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
                      onPressed: () =>
                          context.read<HadithCubit>().toggleLike(hadith.id),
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
}
