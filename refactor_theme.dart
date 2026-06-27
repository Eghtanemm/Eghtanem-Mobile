import 'dart:io';

void main() {
  final libDir = Directory('lib');
  if (!libDir.existsSync()) return;

  final files = libDir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));

  for (final file in files) {
    if (file.path.contains('app_colors.dart') || file.path.contains('app_themes.dart') || file.path.contains('app_text_styles.dart') || file.path.contains('theme_cubit.dart')) {
      continue;
    }

    String content = file.readAsStringSync();
    bool modified = false;

    // Replace AppColors
    if (content.contains('AppColors.primary1')) {
      content = content.replaceAll('AppColors.primary1', 'Theme.of(context).colorScheme.surface');
      modified = true;
    }
    if (content.contains('AppColors.primary0')) {
      content = content.replaceAll('AppColors.primary0', 'Theme.of(context).colorScheme.primary');
      modified = true;
    }
    if (content.contains('AppColors.primary2')) {
      content = content.replaceAll('AppColors.primary2', 'Theme.of(context).colorScheme.surfaceContainer');
      modified = true;
    }

    // Replace AppTextStyles
    final textStylePattern = RegExp(r'AppTextStyles\.([a-zA-Z0-9_]+)(?!\()');
    if (textStylePattern.hasMatch(content)) {
      content = content.replaceAllMapped(textStylePattern, (match) {
        return 'AppTextStyles.${match.group(1)}(context)';
      });
      modified = true;
    }
    
    // Add missing material import if we added Theme.of(context) and it's not imported
    if (modified && content.contains('Theme.of(context)') && !content.contains("import 'package:flutter/material.dart';")) {
      content = "import 'package:flutter/material.dart';\n" + content;
    }

    if (modified) {
      file.writeAsStringSync(content);
      print('Updated: \${file.path}');
    }
  }
}
