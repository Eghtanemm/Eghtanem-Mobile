import 'package:egtanem_application/core/constants/app_dimensions.dart';
import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_images.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/theme/app_themes.dart';
import 'package:egtanem_application/features/profile/presentation/screens/profile_page.dart';
import 'package:egtanem_application/features/video/data/models/video_model.dart';
import 'package:egtanem_application/features/video/presentation/utils/video_preloader.dart';
import 'package:egtanem_application/features/home/presentation/navigation_cubit/navigation_cubit.dart';
import 'package:egtanem_application/features/video/presentation/cubit/video_cubit.dart';
import 'package:egtanem_application/features/video/presentation/utils/video_playback_prefs.dart';
import 'package:egtanem_application/features/video/presentation/widgets/video_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shimmer/shimmer.dart';

class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({super.key, this.initialVideoId});

  /// Video to jump to when opened from a shared deep link
  /// (e.g. `/watch/42`). Only consumed once, on the initial build.
  final int? initialVideoId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: BlocBuilder<NavigationCubit, AppTab>(
        builder: (context, activeTab) {
          return _getActiveScreen(activeTab);
        },
      ),
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

  Widget _getActiveScreen(AppTab tab) {
    return switch (tab) {
      AppTab.profile => const ProfilePage(),
      // AppTab.categories => const CategoriesPage(),
      AppTab.shorts => ShortsScreen(initialVideoId: initialVideoId),
    };
  }

  Widget _buildBottomNavBar(BuildContext context) {
    return BlocBuilder<NavigationCubit, AppTab>(
      builder: (context, activeTab) {
        final isHomeTab = activeTab == AppTab.shorts;
        // Make the nav bar distinct: very dark if home, pure white with strong shadow if light mode, dark if dark mode.
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final bgColor = isHomeTab
            ? AppColors.primary1
            : (isDark ? AppColors.primary2 : Colors.white);

        // System inset is applied once in MaterialApp.builder; only the
        // visual margin under the floating capsule is needed here.
        return Padding(
          padding: const EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: AppDimensions.navBarBottomMargin,
          ),
          child: Container(
            height: AppDimensions.navBarHeight,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(35),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
                  blurRadius: 20,
                  spreadRadius: 2,
                  offset: const Offset(0, 8),
                )
              ],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tabWidth = constraints.maxWidth / 2;

                return Stack(
                  children: [
                    // Sliding Pill Background
                    AnimatedPositionedDirectional(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.fastOutSlowIn,
                      top: 10,
                      bottom: 10,
                      start: activeTab.index * tabWidth,
                      width: tabWidth,
                      child: Center(
                        child: Container(
                          width: tabWidth *
                              0.8, // Slightly smaller than the full slot
                          decoration: BoxDecoration(
                            color: isHomeTab
                                ? AppColors.primary0.withValues(alpha: 0.2)
                                : Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                      ),
                    ),
                    // Icons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _NavBarIcon(
                          label: 'الملف الشخصي',
                          selectedIcon: AppImages.profileSelectedIcon,
                          unselectedIcon: AppImages.profileIcon,
                          isSelected: activeTab == AppTab.profile,
                          onTap: () => context
                              .read<NavigationCubit>()
                              .navigateTo(AppTab.profile),
                          isHomeTab: isHomeTab,
                        ),
                        // Categories tab is disabled temporarily.
                        // _NavBarIcon(
                        //   label: 'اغتنم وقتك',
                        //   selectedIcon: AppImages.categorySelectedIcon,
                        //   unselectedIcon: AppImages.categoryIcon,
                        //   isSelected: activeTab == AppTab.categories,
                        //   onTap: () => context
                        //       .read<NavigationCubit>()
                        //       .navigateTo(AppTab.categories),
                        //   isHomeTab: isHomeTab,
                        // ),
                        _NavBarIcon(
                          label: 'الرئيسية',
                          selectedIcon: AppImages.homeSelectedIcon,
                          unselectedIcon: AppImages.homeIcon,
                          isSelected: activeTab == AppTab.shorts,
                          onTap: () => context
                              .read<NavigationCubit>()
                              .navigateTo(AppTab.shorts),
                          isHomeTab: isHomeTab,
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _NavBarIcon extends StatelessWidget {
  final String label;
  final String selectedIcon;
  final String unselectedIcon;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isHomeTab;

  const _NavBarIcon({
    required this.label,
    required this.selectedIcon,
    required this.unselectedIcon,
    required this.isSelected,
    required this.onTap,
    required this.isHomeTab,
  });

  @override
  Widget build(BuildContext context) {
    final selectedColor =
        isHomeTab ? AppColors.primary0 : Theme.of(context).colorScheme.primary;
    final unselectedColor = Colors.grey.shade500;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return ScaleTransition(
                  scale: Tween<double>(begin: 0.8, end: 1.0)
                      .animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutBack,
                  )),
                  child: child,
                );
              },
              child: SvgPicture.asset(
                isSelected ? selectedIcon : unselectedIcon,
                key: ValueKey<bool>(isSelected),
                width: 24,
                height: 24,
                colorFilter: isSelected
                    ? null
                    : ColorFilter.mode(unselectedColor, BlendMode.srcIn),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: isSelected ? 4 : 0,
            ),
            if (isSelected)
              Text(
                label,
                style: AppTextStyles.white10s400w(context).copyWith(
                  color: selectedColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ShortsScreen extends StatelessWidget {
  const ShortsScreen({super.key, this.initialVideoId});

  final int? initialVideoId;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppThemes.darkTheme,
      child: Container(
        color: AppThemes.darkTheme.scaffoldBackgroundColor,
        child: BlocBuilder<VideoCubit, VideoState>(
          builder: (context, state) {
            return switch (state) {
              VideoInitial() => const _FeedSkeleton(),
              VideoLoading() => const _FeedSkeleton(),
              VideoError(message: final message) =>
                _ErrorDisplay(message: message),
              VideoLoaded(
                videos: final videos,
                isLoadingMore: final isLoadingMore,
                feedRevision: final feedRevision,
              ) =>
                _VideoContent(
                  videos: videos,
                  isLoadingMore: isLoadingMore,
                  feedRevision: feedRevision,
                  initialVideoId: initialVideoId,
                ),
              _ => const _FeedSkeleton(),
            };
          },
        ),
      ),
    );
  }
}

class _ErrorDisplay extends StatelessWidget {
  final String message;
  const _ErrorDisplay({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.white70, size: 44),
            const SizedBox(height: 12),
            Text(
              'خطأ في تحميل الفيديوهات: $message',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.read<VideoCubit>().loadVideos(),
              child: const Text(
                'إعادة المحاولة',
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmering placeholder shown while the feed's first page loads, echoing
/// the real card's layout (left action column + progress bar above the
/// floating nav) instead of a bare spinner on a black screen.
class _FeedSkeleton extends StatelessWidget {
  const _FeedSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.white.withValues(alpha: 0.08),
      highlightColor: Colors.white.withValues(alpha: 0.18),
      child: Stack(
        children: [
          Container(color: Colors.white.withValues(alpha: 0.08)),
          Positioned(
            left: 16.w,
            right: 16.w,
            bottom: AppDimensions.contentAboveNavBar(16.h),
            child: _skeletonBar(width: double.infinity, height: 4.h),
          ),
          Positioned(
            left: 16.w,
            bottom: AppDimensions.contentAboveNavBar(80.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _skeletonAction(withLabel: true),
                SizedBox(height: 16.h),
                _skeletonAction(withLabel: true),
                SizedBox(height: 16.h),
                _skeletonAction(withLabel: true),
                SizedBox(height: 16.h),
                _skeletonAction(withLabel: false),
                SizedBox(height: 4.h),
                _skeletonAction(withLabel: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _skeletonAction({required bool withLabel}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _skeletonCircle(28.w),
        if (withLabel) ...[
          SizedBox(height: 6.h),
          _skeletonBar(width: 32.w, height: 10.h),
        ],
      ],
    );
  }

  Widget _skeletonBar({required double width, required double height}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }

  Widget _skeletonCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration:
          const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
    );
  }
}

class _VideoContent extends StatefulWidget {
  final List<Video> videos;
  final bool isLoadingMore;
  final int feedRevision;
  final int? initialVideoId;

  const _VideoContent({
    required this.videos,
    required this.isLoadingMore,
    required this.feedRevision,
    this.initialVideoId,
  });

  @override
  State<_VideoContent> createState() => _VideoContentState();
}

class _VideoContentState extends State<_VideoContent> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: _resolveInitialPage());
    // onPageChanged only fires on a swipe — if the first page is short
    // enough that the user never reaches the "near end" threshold, still
    // kick off prefetch once we're on screen.
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeLoadMore());
  }

  /// A deep-linked [initialVideoId] wins. Otherwise resume from wherever the
  /// user last was in the feed (e.g. before switching to the profile tab)
  /// instead of always restarting at the top, and on a cold start resume the
  /// video they were watching last.
  int _resolveInitialPage() {
    if (widget.initialVideoId != null) {
      final index =
          widget.videos.indexWhere((v) => v.id == widget.initialVideoId);
      if (index >= 0) return index;
    }

    final remembered = context.read<VideoCubit>().currentPageIndex;
    if (remembered > 0 && remembered < widget.videos.length) {
      return remembered;
    }

    // Fresh launch: the video the viewer was last watching, if this page of
    // the feed still contains it.
    final lastVideoId = VideoPlaybackPrefs.lastVideoId;
    if (lastVideoId != null) {
      final index = widget.videos.indexWhere((v) => v.id == lastVideoId);
      if (index > 0) return index;
    }
    return 0;
  }

  @override
  void didUpdateWidget(covariant _VideoContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.feedRevision != oldWidget.feedRevision) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        VideoPreloader.instance.clear();
        if (mounted && _controller.hasClients) _controller.jumpToPage(0);
        _maybeLoadMore();
      });
    } else if (widget.videos.length != oldWidget.videos.length) {
      // After an append (or a short first page), re-check whether we're
      // still within the prefetch window without waiting for another swipe.
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeLoadMore());
    }
  }

  void _maybeLoadMore() {
    if (!mounted) return;
    final index = _controller.hasClients
        ? (_controller.page?.round() ?? _controller.initialPage)
        : _controller.initialPage;
    if (index >= widget.videos.length - 3) {
      context.read<VideoCubit>().loadMoreVideos();
    }
  }

  @override
  void dispose() {
    VideoPreloader.instance.clear();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final videos = widget.videos;
    if (videos.isEmpty) return const _EmptyContent();

    // Only reachable by overscrolling past the very first video, which is
    // exactly when a vertical PageView naturally allows it — pulling down
    // mid-feed just pages back instead, so this never fights normal
    // swiping.
    return RefreshIndicator(
      color: Theme.of(context).colorScheme.primary,
      backgroundColor: Colors.white,
      onRefresh: () => context.read<VideoCubit>().refreshVideos(),
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            scrollDirection: Axis.vertical,
            itemCount: videos.length,
            onPageChanged: (index) {
              context.read<VideoCubit>().updateCurrentPage(index);
              _preloadNextVideo(videos, index);
              if (index >= videos.length - 3) {
                context.read<VideoCubit>().loadMoreVideos();
              }
            },
            itemBuilder: (context, index) => VideoPlayerCard(
              video: videos[index],
              onPlaybackReady: () => _preloadNextVideo(widget.videos, index),
              onPlaybackFailed: () => _skipBrokenVideo(index),
            ),
          ),
          if (widget.isLoadingMore)
            const Positioned(
              left: 0,
              right: 0,
              bottom: 100,
              child: Center(
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white70,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Preloads only the single next video, not the next two. Preloading
  /// further ahead meant every page change kicked off downloads that then
  /// competed on bandwidth with whichever video the user actually landed on
  /// next, especially when skipping through the feed quickly.
  ///
  /// Also invoked when the visible card starts playing. [PageView.onPageChanged]
  /// does not run for the opening page, so without that the second video
  /// stayed cold until the user swiped onto it.
  /// Moves on to the next video when the one on screen cannot be loaded,
  /// instead of leaving the user on an error screen.
  void _skipBrokenVideo(int index) {
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (!mounted || !_controller.hasClients) return;
      final page = _controller.page?.round() ?? _controller.initialPage;
      if (page != index || index + 1 >= widget.videos.length) return;
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void _preloadNextVideo(List<Video> videos, int currentIndex) {
    // Data saver: do not spend the viewer's data on videos they may never reach.
    if (VideoPlaybackPrefs.dataSaver) return;
    VideoPreloader.instance.preload(videos, currentIndex);
  }
}

class _EmptyContent extends StatelessWidget {
  const _EmptyContent();

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('لا توجد فيديوهات متاحة.'));
  }
}
