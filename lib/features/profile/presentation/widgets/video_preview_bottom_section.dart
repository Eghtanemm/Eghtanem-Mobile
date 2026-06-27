import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class VideoPreviewBottomSection extends StatelessWidget {
  const VideoPreviewBottomSection(
      {super.key,
      this.sendFn,
      required this.titleController,
      required this.discretionController});
  final TextEditingController titleController;
  final TextEditingController discretionController;
  final void Function()? sendFn;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        left: 8,
        right: 12,
      ),
      child: Row(
        children: [
          Transform.flip(
            flipX: true,
            child: ElevatedButton(
              onPressed: sendFn,
              style: ElevatedButton.styleFrom(
                shape: CircleBorder(),
                padding: EdgeInsets.only(left: 12, right: 8, top: 8, bottom: 8),
                backgroundColor: Theme.of(context).colorScheme.primary,
                disabledBackgroundColor: Theme.of(context).colorScheme.primary,
              ),
              child: Icon(Icons.send_rounded, color: Colors.white, size: 35),
            ),
          ),
          SizedBox(width: 5),
          Flexible(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              height: 150,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: titleController,
                    style: AppTextStyles.white14s400w(context),
                    cursorColor: Theme.of(context).colorScheme.surfaceContainer,
                    textDirection: TextDirection.rtl,
                    decoration: InputDecoration(
                        hint: Text(
                          'ضع عنوان للمقطع',
                          textDirection: TextDirection.rtl,
                          style: AppTextStyles.white14s400w(context),
                        ),
                        border: InputBorder.none),
                  ),
                  Divider(
                    color: Theme.of(context).colorScheme.surfaceContainer,
                    thickness: 1.5,
                    indent: 20,
                    endIndent: 20,
                  ),
                  TextField(
                    controller: discretionController,
                    style: AppTextStyles.white14s400w(context),
                    maxLines: 2,
                    cursorColor: Theme.of(context).colorScheme.surfaceContainer,
                    textDirection: TextDirection.rtl,
                    decoration: InputDecoration(
                        hint: Text(
                          'الوصف',
                          textDirection: TextDirection.rtl,
                          style: AppTextStyles.white14s400w(context),
                        ),
                        border: InputBorder.none),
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
