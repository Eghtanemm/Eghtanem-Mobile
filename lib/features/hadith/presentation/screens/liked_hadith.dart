import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_images.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/utils/search_normalizer.dart';
import 'package:egtanem_application/core/widgets/search_input.dart';
import 'package:egtanem_application/features/hadith/data/models/hadith_model.dart';
import 'package:egtanem_application/features/hadith/presentation/manager/hadith_cubit.dart/hadith_cubit.dart';
import 'package:egtanem_application/features/hadith/presentation/manager/hadith_cubit.dart/hadith_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

class LikedHadiths extends StatefulWidget {
  const LikedHadiths({super.key});

  @override
  State<LikedHadiths> createState() => _LikedHadithsState();
}

class _LikedHadithsState extends State<LikedHadiths> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<HadithCubit>().loadAllHadithsForLikedScreen();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
        title: Text("الأحاديث المفضلة", style: AppTextStyles.white24sbold),
        leading: const SizedBox(width: 0.0),
        actions: [
          Row(
            children: [
              IconButton(
                icon: SvgPicture.asset(AppImages.backIcon),
                onPressed: () {
                  context.read<HadithCubit>().showChapters();
                  Navigator.pop(context);
                },
              ),
              SizedBox(width: 35.w),
            ],
          )
        ],
      ),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    return BlocBuilder<HadithCubit, HadithState>(
      builder: (context, state) {
        if (state is HadithLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (state is HadithError) {
          return Center(
            child: Text(
              state.message,
              style: AppTextStyles.white22sbold,
            ),
          );
        }

        if (state is HadithLoaded) {
          final likedHadiths = state.hadithList
              .where((h) => state.likedHadithList.contains(h.id))
              .toList();
          final filteredHadiths = _filterHadiths(likedHadiths);

          if (likedHadiths.isEmpty) {
            return Center(
              child: Text(
                'لا يوجد أحاديث مفضلة',
                style: AppTextStyles.white22sbold,
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 130.h),
            itemCount: filteredHadiths.isEmpty ? 2 : filteredHadiths.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: SearchInput(
                    controller: _searchController,
                    hintText: 'ابحث في المفضلة',
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                  ),
                );
              }

              if (filteredHadiths.isEmpty) {
                return _buildEmptySearchResult();
              }

              final hadith = filteredHadiths[index - 1];
              return _buildHadithCard(
                hadith,
                state.likedHadithList.contains(hadith.id),
              );
            },
          );
        }

        return const Center(
          child: CircularProgressIndicator(),
        );
      },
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

  Widget _buildHadithCard(HadithModel hadith, bool isLiked) {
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
            SizedBox(height: 10.h),
            Text(
              hadith.english.text,
              textDirection: TextDirection.rtl,
              style: AppTextStyles.white16s4w.copyWith(height: 1.8),
            ),
          ],
        ),
      ),
    );
  }
}
