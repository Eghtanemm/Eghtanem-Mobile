import 'package:egtanem_application/core/widgets/custom_back_button.dart';
import 'package:egtanem_application/core/utils/search_normalizer.dart';
import 'package:egtanem_application/core/widgets/search_input.dart';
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
  final TextEditingController _searchController = TextEditingController();
  int currentIndex = 0;
  String _searchQuery = '';
  List<int> _tapCounts = [];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _tapCounts = List<int>.filled(widget.category.array.length, 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _incrementCounter() {
    final items = _filterItems();
    if (items.isEmpty) {
      return;
    }

    final item = items[currentIndex];
    final required = item.azkar.count;
    setState(() => _tapCounts[item.originalIndex]++);
    if (_tapCounts[item.originalIndex] >= required && required > 1) {
      if (currentIndex + 1 < items.length) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      } else {
        Navigator.pop(context);
      }
    }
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
    final items = _filterItems();
    final total = items.length;

    if (currentIndex >= total && total > 0) {
      currentIndex = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pageController.hasClients) {
          _pageController.jumpToPage(0);
        }
      });
    }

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
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: SearchInput(
              controller: _searchController,
              hintText: 'ابحث في الاذكار',
              onChanged: _handleSearchChanged,
            ),
          ),
          Expanded(
            child: total == 0
                ? _buildEmptySearchResult()
                : _buildAzkarPager(items, total),
          ),
        ],
      ),
    );
  }

  Widget _buildAzkarPager(List<_IndexedAzkar> items, int total) {
    final currentItem = items[currentIndex];
    final currentCount = currentItem.azkar.count;
    final tapCount = _tapCounts[currentItem.originalIndex];

    return Stack(
      children: [
        PageView.builder(
          controller: _pageController,
          itemCount: total,
          reverse: true,
          onPageChanged: (i) => setState(() => currentIndex = i),
          itemBuilder: (context, index) {
            final item = items[index].azkar;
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
                if (currentCount > 1)
                  CircleAvatar(
                    backgroundColor: Colors.grey[800],
                    child: IconButton(
                      icon: const Icon(Icons.restart_alt, color: Colors.white),
                      onPressed: () {
                        setState(() {
                          _tapCounts[currentItem.originalIndex] = 0;
                        });
                      },
                    ),
                  )
                else
                  SizedBox(width: 48.w),
                if (currentCount > 1)
                  CircleAvatar(
                    radius: 17.r,
                    backgroundColor: tapCount >= currentCount
                        ? Colors.green.shade900
                        : Colors.grey[800],
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          height: 40.h,
                          width: 40.h,
                          child: CircularProgressIndicator(
                            value: tapCount / currentCount,
                            backgroundColor: Colors.grey[700],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              tapCount >= currentCount
                                  ? Colors.green.shade700
                                  : Colors.lightBlue,
                            ),
                            strokeWidth: 3,
                          ),
                        ),
                        IconButton(
                          icon: Text(
                            '$tapCount',
                            style:
                                TextStyle(color: Colors.white, fontSize: 14.sp),
                          ),
                          onPressed: tapCount >= currentCount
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
                    onPressed: () {
                      SharePlus.instance.share(
                        ShareParams(text: currentItem.azkar.text),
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

  List<_IndexedAzkar> _filterItems() {
    final query = normalizeSearchText(_searchQuery);

    return widget.category.array.asMap().entries.where((entry) {
      if (query.isEmpty) {
        return true;
      }

      final text = normalizeSearchText(entry.value.text);
      final count = entry.value.count.toString();
      return text.contains(query) || count.contains(query);
    }).map((entry) {
      return _IndexedAzkar(originalIndex: entry.key, azkar: entry.value);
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

class _IndexedAzkar {
  const _IndexedAzkar({
    required this.originalIndex,
    required this.azkar,
  });

  final int originalIndex;
  final AzkarModel azkar;
}
