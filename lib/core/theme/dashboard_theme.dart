import 'package:flutter/material.dart';

class DashboardTheme {
  static const Color background = Color(0xFF080A0B);
  static const Color panel = Color(0xFF111416);
  static const Color panelLight = Color(0xFF171C1F);
  static const Color panelDark = Color(0xFF0D1012);

  static const Color border = Color(0xFF252C30);
  static const Color borderLight = Color(0xFF30393E);

  static const Color text = Color(0xFFE8ECEE);
  static const Color textSecondary = Color(0xFFA0A9AE);
  static const List<Color> processorColors = [
    Color(0xFF00D5C0),
    Color(0xFFA69BFF),
    Color(0xFFFFB95E),
    Color(0xFF70D6A5),
    Color(0xFFFF7777),
    Color(0xFF62A8FF),
    Color(0xFFE58BC7),
    Color(0xFFB5C77A),
  ];
  static const Color muted = Color(0xFF707B81);

  static const Color cyan = Color(0xFF00D5C0);
  static const Color purple = Color(0xFFA69BFF);
  static const Color orange = Color(0xFFFFB95E);
  static const Color green = Color(0xFF70D6A5);
  static const Color red = Color(0xFFFF7777);

  static const Color progress = Color(0xFF00D5C0);
  static const Color indicatorText = Color(0xFFA0A9AE);
  static const Color ranges = Color(0xFF707B81);

  static const Color progressBackground = Color(0xFF252C30);
  static const Color indicatorBackground = Color(0xFF171C1F);
  static const Color rangeBackground = Color(0xFF111416);

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: cyan,
      colorScheme: const ColorScheme.dark(
        primary: cyan,
        secondary: purple,
        surface: panel,
        error: red,
        onPrimary: background,
        onSecondary: background,
        onSurface: text,
        onError: background,
      ),
      fontFamily: 'Arial',
      dividerColor: border,
      cardColor: panel,
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: text,
          fontSize: 30,
          fontWeight: FontWeight.w700,
        ),
        headlineMedium: TextStyle(
          color: text,
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: TextStyle(
          color: text,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: text,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(color: text, fontSize: 14),
        bodyMedium: TextStyle(color: textSecondary, fontSize: 13),
        bodySmall: TextStyle(color: muted, fontSize: 11),
        labelLarge: TextStyle(
          color: text,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(borderLight),
        trackColor: WidgetStateProperty.all(Colors.transparent),
        radius: const Radius.circular(20),
        thickness: WidgetStateProperty.all(5),
      ),
    );
  }

  static BoxDecoration get panelDecoration {
    return BoxDecoration(
      color: panel,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: border),
    );
  }

  static BoxDecoration get secondaryPanelDecoration {
    return BoxDecoration(
      color: panelLight,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: border),
    );
  }

  static BoxDecoration get insetDecoration {
    return BoxDecoration(
      color: panelDark,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: border),
    );
  }

  static BoxDecoration accentDecoration(Color color) {
    return BoxDecoration(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withValues(alpha: 0.25)),
    );
  }

  static BoxDecoration progressDecoration(Color color) {
    return BoxDecoration(
      color: progressBackground,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: border),
    );
  }

  static TextStyle get sectionTitle {
    return const TextStyle(
      color: text,
      fontSize: 16,
      fontWeight: FontWeight.w700,
    );
  }

  static TextStyle get sectionSubtitle {
    return const TextStyle(
      color: muted,
      fontSize: 12,
      fontWeight: FontWeight.w400,
    );
  }

  static TextStyle get metricValue {
    return const TextStyle(
      color: text,
      fontSize: 26,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.8,
    );
  }

  static TextStyle get metricLabel {
    return const TextStyle(
      color: textSecondary,
      fontSize: 12,
      fontWeight: FontWeight.w500,
    );
  }

  static TextStyle get smallLabel {
    return const TextStyle(
      color: muted,
      fontSize: 10,
      fontWeight: FontWeight.w500,
    );
  }

  static TextStyle get indicatorTextStyle {
    return const TextStyle(
      color: indicatorText,
      fontSize: 11,
      fontWeight: FontWeight.w600,
    );
  }

  static TextStyle get rangeTextStyle {
    return const TextStyle(
      color: ranges,
      fontSize: 11,
      fontWeight: FontWeight.w500,
    );
  }
}
