import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/azkar/data/models/azkar_json.dart';
import 'package:egtanem_application/features/azkar/presentation/manager/azkar_cubit/azkar_cubit.dart';
import 'package:egtanem_application/features/azkar/presentation/manager/azkar_cubit/azkar_state.dart';
import 'package:egtanem_application/features/azkar/presentation/screens/azkar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class AzkarList extends StatelessWidget {
  const AzkarList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AzkarCubit, AzkarState>(
      builder: (context, state) {
        if (state is AzkarLoading) {
          return _buildShimmerLoading();
        }
        if (state is AzkarError) {
          return Center(child: Text('Error: ${state.message}'));
        }
        if (state is AzkarLoaded) {
          return _buildCategoryList(state.categories);
        }
        return const Center(child: Text('جاري العمل علي بعض التحديثات'));
      },
    );
  }

  Widget _buildCategoryList(List<Category> categories) {
    return ListView.builder(
      padding: EdgeInsets.only(top: 8.h),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return Card(
          color: AppColors.primary2,
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: ListTile(
            contentPadding:
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            title: Text(
              textDirection: TextDirection.rtl,
              category.category,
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
            onTap: () => _navigateToAzkarCounter(context, category),
          ),
        );
      },
    );
  }

  Widget _buildShimmerLoading() {
    return ListView.builder(
      padding: EdgeInsets.only(top: 8.h),
      itemCount: 15,
      itemBuilder: (_, index) => Shimmer.fromColors(
        baseColor: Colors.grey[800]!,
        highlightColor: Colors.grey[700]!,
        child: Card(
          color: AppColors.primary2,
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: SizedBox(
            height: 60.h,
            width: double.infinity,
          ),
        ),
      ),
    );
  }

  void _navigateToAzkarCounter(BuildContext context, Category category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AzkarView(category: category),
      ),
    );
  }
}
