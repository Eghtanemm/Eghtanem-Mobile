import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';
import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/hadith/data/models/chapter_model.dart';
import 'package:egtanem_application/features/hadith/presentation/manager/hadith_cubit.dart/hadith_cubit.dart';
import 'package:egtanem_application/features/hadith/presentation/manager/hadith_cubit.dart/hadith_state.dart';

class HadithListScreen extends StatefulWidget {
  final Chapter chapter;

  const HadithListScreen({super.key, required this.chapter});

  @override
  State<HadithListScreen> createState() => _HadithListScreenState();
}

class _HadithListScreenState extends State<HadithListScreen> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    context.read<HadithCubit>().loadHadithsForChapter(widget.chapter.id);

    return WillPopScope(
      onWillPop: () async {
        context.read<HadithCubit>().showChapters();
        Navigator.pop(context);
        return false;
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
            )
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
              final hadiths = state.hadithList
                  .where((h) => h.chapterId == widget.chapter.id)
                  .toList();

              return Stack(
                children: [
                  PageView.builder(
                    itemCount: hadiths.length,
                    onPageChanged: (index) {
                      setState(() => currentIndex = index);
                    },
                    itemBuilder: (context, index) {
                      final hadith = hadiths[index];
                      state.likedHadithList.contains(hadith.id);
                      return Padding(
                        padding: EdgeInsets.only(
                            bottom: 130.h, top: 16.h, left: 16.w, right: 16.w),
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
                              style: AppTextStyles.white18sbold
                                  .copyWith(height: 1.8),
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
                      padding: EdgeInsets.symmetric(
                          horizontal: 16.w, vertical: 12.h),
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
                                state.likedHadithList
                                        .contains(hadiths[currentIndex].id)
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: state.likedHadithList
                                        .contains(hadiths[currentIndex].id)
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
                              icon:
                                  const Icon(Icons.share, color: Colors.white),
                              onPressed: () =>
                                  Share.share(hadiths[currentIndex].arabic),
                            ),
                          ),
                        ],
                      ),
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
}
