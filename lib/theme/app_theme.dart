import 'package:flutter/material.dart';

import '../providers/editor_provider.dart';

/// 应用主题配置
class AppTheme {
  // 颜色定义
  static const Color primaryColor = Color(0xFF007ACC);
  static const Color backgroundColor = Color(0xFF1E1E1E);
  static const Color surfaceColor = Color(0xFF252526);
  static const Color sidebarColor = Color(0xFF252526);
  static const Color borderColor = Color(0xFF3C3C3C);
  static const Color textPrimary = Color(0xFFCCCCCC);
  static const Color textSecondary = Color(0xFF858585);
  static const Color accentColor = Color(0xFF007ACC);

  // 编辑器颜色
  static const Color editorBackground = Color(0xFF1E1E1E);
  static const Color lineNumberColor = Color(0xFF858585);
  static const Color selectionColor = Color(0xFF264F78);
  static const Color cursorColor = Color(0xFFAEAFAD);

  // 文件树颜色
  static const Color folderColor = Color(0xFFDCDCAA);
  static const Color fileColor = Color(0xFFCCCCCC);

  // 状态栏颜色
  static const Color statusBarBg = Color(0xFF007ACC);
  static const Color statusBarFg = Colors.white;

  /// 深色主题
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      primary: primaryColor,
      surface: surfaceColor,
      onSurface: textPrimary,
    ),
    scaffoldBackgroundColor: backgroundColor,
    dividerColor: borderColor,
    iconTheme: const IconThemeData(color: textPrimary),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: textPrimary, fontSize: 14),
      bodySmall: TextStyle(color: textSecondary, fontSize: 12),
    ),
  );

  /// 语法高亮颜色
  static const Map<String, Color> syntaxColors = {
    'keyword': Color(0xFF569CD6),
    'string': Color(0xFFCE9178),
    'number': Color(0xFFB5CEA8),
    'comment': Color(0xFF6A9955),
    'function': Color(0xFFDCDCAA),
    'variable': Color(0xFF9CDCFE),
    'operator': Color(0xFFD4D4D4),
    'class': Color(0xFF4EC9B0),
    'type': Color(0xFF4EC9B0),
  };
}