import 'dart:ui';
import 'package:egtanem_application/core/theme/app_fonts.dart';
import 'package:egtanem_application/core/utilities/analytics_service.dart';
import 'package:egtanem_application/core/utilities/injection.dart';
import 'package:egtanem_application/features/home/data/models/comment_model.dart';
import 'package:egtanem_application/features/video/presentation/cubit/video_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_text_styles.dart';

/// Temporary id for optimistic comments before the server responds.
const int _kOptimisticCommentId = -1;

String _avatarInitial(String? userName) {
  if (userName == null || userName.isEmpty) return '?';
  return String.fromCharCode(userName.runes.first);
}

/// Short relative time in Arabic (no intl dependency).
String? _formatCommentTime(DateTime? at) {
  if (at == null) return null;
  final d = DateTime.now().difference(at);
  if (d.isNegative) return 'الآن';
  if (d.inSeconds < 60) return 'الآن';
  if (d.inMinutes < 60) return 'منذ ${d.inMinutes} د';
  if (d.inHours < 24) return 'منذ ${d.inHours} س';
  if (d.inDays < 7) return 'منذ ${d.inDays} ي';
  return 'منذ ${(d.inDays / 7).floor()} أ';
}

class CommentsScreen extends StatefulWidget {
  final int videoId;
  final List<Comment> initialComments;

  const CommentsScreen({
    super.key,
    required this.videoId,
    this.initialComments = const [],
  });

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  late final ScrollController _scrollController;
  late List<Comment> _comments;
  // If we already have a comment to show (e.g. the feed's last_comment),
  // show it immediately instead of hiding it behind a spinner while the
  // full list loads in the background.
  late bool _isLoadingComments;
  bool _isSubmitting = false;
  String? _loadError;

  bool get _canSend => _controller.text.trim().isNotEmpty && !_isSubmitting;

  @override
  void initState() {
    super.initState();
    _comments = List<Comment>.from(widget.initialComments);
    _isLoadingComments = _comments.isEmpty;
    _controller = TextEditingController();
    _focusNode = FocusNode();
    _scrollController = ScrollController();
    _controller.addListener(() => setState(() {}));
    _loadComments(showLoading: _comments.isEmpty);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _loadComments({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoadingComments = true;
        _loadError = null;
      });
    }

    try {
      final cubit = context.read<VideoCubit>();
      final comments = await cubit.getComments(widget.videoId);
      if (!mounted) return;
      setState(() {
        _comments = comments;
        _isLoadingComments = false;
        _loadError = null;
      });
      // Keep the feed's comment badge in sync with the real total instead
      // of just the +1 from the viewer's own optimistic comment.
      cubit.setCommentCount(widget.videoId, comments.length);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingComments = false;
        _loadError = e.toString();
      });
    }
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isSubmitting) return;

    final optimistic = Comment(
      id: _kOptimisticCommentId,
      content: text,
      createdAt: DateTime.now(),
      user: CommentUser(name: 'أنت'),
    );

    setState(() {
      _comments = [..._comments, optimistic];
      _controller.clear();
      _isSubmitting = true;
    });
    _scrollToBottom();

    try {
      final created = await context.read<VideoCubit>().addComment(
            widget.videoId,
            text,
          );
      getIt<AnalyticsService>().logComment(widget.videoId);
      if (!mounted) return;
      setState(() {
        _comments = _comments
            .map((c) => c.id == _kOptimisticCommentId && c.content == text
                ? created
                : c)
            .toList();
      });
      await _loadComments(showLoading: false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _comments = _comments
            .where((c) => !(c.id == _kOptimisticCommentId && c.content == text))
            .toList();
        _controller.text = text;
        _controller.selection = TextSelection.collapsed(
          offset: _controller.text.length,
        );
        _isSubmitting = false;
      });
      _showErrorSnackBar(text);
      return;
    }

    if (mounted) {
      setState(() => _isSubmitting = false);
      _focusNode.requestFocus();
    }
  }

  void _showErrorSnackBar(String failedText) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Directionality(
          textDirection: TextDirection.rtl,
          child: Text(
            'تعذّر إرسال التعليق. تحقق من الاتصال وحاول مرة أخرى.',
            style: AppTextStyles.white14s400w(context),
          ),
        ),
        backgroundColor: Colors.red.shade800,
        action: SnackBarAction(
          label: 'إعادة المحاولة',
          textColor: Colors.white,
          onPressed: () {
            _controller.text = failedText;
            _controller.selection = TextSelection.collapsed(
              offset: _controller.text.length,
            );
            setState(() {});
            _submit();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: AnimatedPadding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        duration: const Duration(milliseconds: 100),
        child: FractionallySizedBox(
          heightFactor: 0.65,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surface
                      .withValues(alpha: 0.75),
                  border: Border(
                    top: BorderSide(
                      color: Colors.white.withValues(alpha: 0.1),
                      width: 1,
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 48.w,
                      height: 5.h,
                      margin: EdgeInsets.only(bottom: 16.h),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Row(
                        children: [
                          Text('التعليقات',
                              style: AppTextStyles.white16s4w(context)
                                  .copyWith(fontWeight: FontWeight.bold)),
                          SizedBox(width: 8.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${_comments.length}',
                              style: AppTextStyles.white12s400w(context)
                                  .copyWith(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                      fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Expanded(
                      child: Directionality(
                        textDirection: TextDirection.rtl,
                        child: _buildCommentsContent(),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    _buildCommentInputField(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCommentsContent() {
    if (_isLoadingComments) {
      return const Center(
        child: CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: 2,
        ),
      );
    }

    if (_loadError != null && _comments.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'تعذّر تحميل التعليقات',
                textAlign: TextAlign.center,
                style: AppTextStyles.white14s400w(context).copyWith(
                  color: Colors.white70,
                ),
              ),
              SizedBox(height: 12.h),
              TextButton(
                onPressed: _loadComments,
                child: Text(
                  'إعادة المحاولة',
                  style: AppTextStyles.white14s400w(context),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_comments.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Text(
            'لا توجد تعليقات بعد.\nكن أول من يعلّق',
            textAlign: TextAlign.center,
            style: AppTextStyles.white14s400w(context).copyWith(
              color: Colors.white70,
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      itemCount: _comments.length,
      itemBuilder: (context, index) {
        final c = _comments[index];
        final timeLabel = _formatCommentTime(c.createdAt);
        return ListTile(
          contentPadding: EdgeInsets.symmetric(
            horizontal: 4.w,
            vertical: 6.h,
          ),
          leading: CircleAvatar(
            radius: 20.r,
            backgroundColor:
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
            child: Text(
              _avatarInitial(c.user?.name),
              style: AppTextStyles.white14s400w(context).copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold),
            ),
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                c.user?.name ?? 'مستخدم',
                style: AppTextStyles.white12s400w(context).copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white70,
                ),
              ),
              if (timeLabel != null)
                Text(
                  timeLabel,
                  style: AppTextStyles.white10s400w(context).copyWith(
                    color: Colors.white54,
                  ),
                ),
            ],
          ),
          subtitle: Padding(
            padding: EdgeInsets.only(top: 6.h),
            child: Text(
              c.content ?? '',
              style: AppTextStyles.white14s400w(context).copyWith(height: 1.4),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCommentInputField() {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: TextFormField(
          controller: _controller,
          focusNode: _focusNode,
          // Keep the field enabled while submitting — disabling it here
          // used to close the keyboard and drop focus mid-send. The send
          // button (below) is what actually guards against double-submits.
          textDirection: TextDirection.rtl,
          minLines: 1,
          maxLines: 4,
          textInputAction: TextInputAction.send,
          style: AppTextStyles.white14s400w(context).copyWith(
            fontFamily: AppFonts.almarai,
          ),
          onFieldSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            hintText: 'أضف تعليق ... ',
            hintStyle: TextStyle(
              color: Colors.white54,
              fontFamily: AppFonts.almarai,
              fontSize: 14.sp,
            ),
            filled: false,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24.r),
              borderSide: BorderSide.none,
            ),
            contentPadding: EdgeInsets.symmetric(
              vertical: 12.h,
              horizontal: 16.w,
            ),
            suffixIcon: Padding(
              padding: EdgeInsetsDirectional.only(end: 6.w),
              child: _isSubmitting
                  ? Center(
                      child: SizedBox(
                        width: 22.w,
                        height: 22.h,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                    )
                  : AnimatedScale(
                      scale: _canSend ? 1.0 : 0.8,
                      duration: const Duration(milliseconds: 200),
                      child: AnimatedOpacity(
                        opacity: _canSend ? 1.0 : 0.5,
                        duration: const Duration(milliseconds: 200),
                        child: IconButton(
                          onPressed: _canSend ? _submit : null,
                          style: IconButton.styleFrom(
                            backgroundColor: _canSend
                                ? Theme.of(context).colorScheme.primary
                                : Colors.transparent,
                            foregroundColor:
                                _canSend ? Colors.white : Colors.white54,
                            padding: EdgeInsets.all(8.r),
                          ),
                          icon: Icon(Icons.send_rounded, size: 20.sp),
                        ),
                      ),
                    ),
            ),
            suffixIconConstraints: BoxConstraints(
              minWidth: 44.w,
              minHeight: 44.h,
            ),
          ),
        ),
      ),
    );
  }
}
