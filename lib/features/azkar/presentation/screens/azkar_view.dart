import 'package:egtanem_application/core/widgets/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/azkar/data/models/azkar_json.dart';

class AzkarView extends StatefulWidget {
  final Category category;
  const AzkarView({super.key, required this.category});

  @override
  State<AzkarView> createState() => _AzkarViewState();
}

class _AzkarViewState extends State<AzkarView> {
  late PageController _pageController;
  int currentIndex = 0;
  List<int> _tapCounts = [];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _tapCounts = List<int>.filled(widget.category.array.length, 0);
  }

  void _incrementCounter() {
    final required = widget.category.array[currentIndex].count;
    setState(() => _tapCounts[currentIndex]++);
    if (_tapCounts[currentIndex] >= required && required > 1) {
      if (currentIndex + 1 < widget.category.array.length) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      } else {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.category.array.length;
    final currentCount = widget.category.array[currentIndex].count;

    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.primary1,
      appBar: AppBar(
        scrolledUnderElevation: 0.0,
        toolbarHeight: 100.h,
        centerTitle: true,
        backgroundColor: AppColors.primary1,
        title:
            Text(widget.category.category, style: AppTextStyles.white22sbold),
        actions: [
          CustomBackButton(),
        ],
      ),
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: total,
            reverse: true,
            onPageChanged: (i) => setState(() => currentIndex = i),
            itemBuilder: (context, index) {
              final item = widget.category.array[index];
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
                      item.text,
                      textDirection: TextDirection.rtl,
                      style: AppTextStyles.white18sbold
                          .copyWith(height: 1.8, color: Colors.white),
                    ),
                  ),
                ),
              );
            },
          ),
          Positioned(
            bottom: 90.h,
            left: 30.h,
            child: Text(
              '${currentIndex + 1} / $total',
              style: AppTextStyles.white18sbold
                  .copyWith(fontSize: 13.sp, color: Colors.white70),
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
                  // Reset button (only if count > 1)
                  if (currentCount > 1)
                    CircleAvatar(
                      backgroundColor: Colors.grey[800],
                      child: IconButton(
                        icon:
                            const Icon(Icons.restart_alt, color: Colors.white),
                        onPressed: () {
                          setState(() {
                            _tapCounts[currentIndex] = 0;
                          });
                        },
                      ),
                    )
                  else
                    SizedBox(width: 48.w),
                  if (currentCount > 1)
                    CircleAvatar(
                      radius: 17.r,
                      backgroundColor: _tapCounts[currentIndex] >= currentCount
                          ? Colors.green.shade900
                          : Colors.grey[800],
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            height: 40.h,
                            width: 40.h,
                            child: CircularProgressIndicator(
                              value: _tapCounts[currentIndex] / currentCount,
                              backgroundColor: Colors.grey[700],
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _tapCounts[currentIndex] >= currentCount
                                    ? Colors.green.shade700
                                    : Colors.lightBlue,
                              ),
                              strokeWidth: 3,
                            ),
                          ),
                          IconButton(
                            icon: Text(
                              '${_tapCounts[currentIndex]}',
                              style: TextStyle(
                                  color: Colors.white, fontSize: 14.sp),
                            ),
                            onPressed: _tapCounts[currentIndex] >= currentCount
                                ? null
                                : _incrementCounter,
                          ),
                        ],
                      ),
                    )
                  else
                    SizedBox(width: 48.w),

                  CircleAvatar(
                    backgroundColor: Colors.grey[800],
                    child: IconButton(
                      icon: const Icon(Icons.share, color: Colors.white),
                      onPressed: () =>
                          Share.share(widget.category.array[currentIndex].text),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
