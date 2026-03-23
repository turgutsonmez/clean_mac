import 'package:flutter/material.dart';
import 'package:macos_ui/macos_ui.dart';

class AppTheme {
  static MacosThemeData get lightTheme => MacosThemeData.light().copyWith(
    pushButtonTheme: const PushButtonThemeData(),
  );

  static MacosThemeData get darkTheme => MacosThemeData.dark().copyWith(
    pushButtonTheme: const PushButtonThemeData(),
  );

  // Risk level colors
  static Color safeColor(BuildContext context) => const Color(0xFF30D158);
  static Color moderateColor(BuildContext context) => const Color(0xFFFF9F0A);
  static Color cautionColor(BuildContext context) => const Color(0xFFFF453A);

  static Color getRiskColor(BuildContext context, String riskLevel) {
    switch (riskLevel) {
      case 'safe':
        return safeColor(context);
      case 'moderate':
        return moderateColor(context);
      case 'caution':
        return cautionColor(context);
      default:
        return safeColor(context);
    }
  }

  // Disk usage colors
  static Color diskUsedColor = const Color(0xFF0A84FF);
  static Color diskFreeColor = const Color(0xFFE5E5EA);
  static Color diskWarningColor = const Color(0xFFFF9F0A);
  static Color diskCriticalColor = const Color(0xFFFF453A);

  static Color getDiskUsageColor(double percentage) {
    if (percentage >= 0.9) return diskCriticalColor;
    if (percentage >= 0.75) return diskWarningColor;
    return diskUsedColor;
  }

  // Category colors for charts
  static List<Color> categoryColors = const [
    Color(0xFF0A84FF), // Blue
    Color(0xFF30D158), // Green
    Color(0xFFFF9F0A), // Orange
    Color(0xFFFF453A), // Red
    Color(0xFF5E5CE6), // Purple
    Color(0xFFBF5AF2), // Magenta
    Color(0xFF64D2FF), // Cyan
    Color(0xFFFF375F), // Pink
    Color(0xFFAC8E68), // Brown
    Color(0xFF8E8E93), // Gray
  ];
}
