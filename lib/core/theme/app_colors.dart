import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color background = Color(0xFF080909);
  static const Color appBar = Color(0xFF0B0C0C);
  static const Color panel = Color(0xFF121413);
  static const Color panelLight = Color(0xFF191C1A);
  static const Color panelDark = Color(0xFF0D0F0E);
  static const Color elevated = Color(0xFF222522);

  static const Color border = Color(0xFF2B302C);
  static const Color borderLight = Color(0xFF3A403B);
  static const Color divider = Color(0xFF252925);

  static const Color text = Color(0xFFF0F0EA);
  static const Color textSecondary = Color(0xFFB2B4AC);
  static const Color muted = Color(0xFF858980);
  static const Color subtle = Color(0xFF62665F);

  static const Color primary = Color(0xFF91B5A0);
  static const Color primaryLight = Color(0xFFB9D1C0);
  static const Color primaryDark = Color(0xFF66836F);

  static const Color bronze = Color(0xFFC2A17A);
  static const Color lavender = Color(0xFFA69BB0);
  static const Color rose = Color(0xFFC58E91);
  static const Color warmStone = Color(0xFFA9A394);

  static const Color success = Color(0xFF91B5A0);
  static const Color warning = Color(0xFFC2A17A);
  static const Color danger = Color(0xFFC58E91);
  static const Color information = Color(0xFFA9A394);

  static const Color cpu = Color(0xFF91B5A0);
  static const Color memory = Color(0xFFC2A17A);
  static const Color gpu = Color(0xFFA69BB0);
  static const Color storage = Color(0xFFA9A394);
  static const Color network = Color(0xFFB8A58A);

  static const List<Color> processorColors = [
    Color(0xFF91B5A0),
    Color(0xFFC2A17A),
    Color(0xFFA69BB0),
    Color(0xFFC58E91),
    Color(0xFFB8A58A),
    Color(0xFF9EAF9A),
    Color(0xFFA9A394),
    Color(0xFFB5A8A0),
  ];

  static const List<Color> chartColors = [
    primary,
    bronze,
    lavender,
    rose,
    warmStone,
    Color(0xFF9EAF9A),
  ];

  static const Color progress = primary;
  static const Color progressBackground = Color(0xFF292D29);

  static const Color primaryOverlay = Color(0x1491B5A0);
  static const Color bronzeOverlay = Color(0x14C2A17A);
  static const Color dangerOverlay = Color(0x14C58E91);

  static const double radiusSmall = 8;
  static const double radiusMedium = 12;
  static const double radiusLarge = 16;
  static const double radiusExtraLarge = 20;

  static BoxDecoration panelDecoration({double radius = radiusLarge}) {
    return BoxDecoration(
      color: panel,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border),
    );
  }

  static BoxDecoration secondaryPanelDecoration({
    double radius = radiusMedium,
  }) {
    return BoxDecoration(
      color: panelLight,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border),
    );
  }

  static BoxDecoration insetDecoration({double radius = radiusMedium}) {
    return BoxDecoration(
      color: panelDark,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border),
    );
  }

  static BoxDecoration accentDecoration(
    Color color, {
    double radius = radiusMedium,
  }) {
    return BoxDecoration(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: color.withValues(alpha: 0.25)),
    );
  }

  static BoxDecoration progressDecoration() {
    return BoxDecoration(
      color: progressBackground,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: border),
    );
  }
}
