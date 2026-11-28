import 'package:flutter/material.dart';

class GpuTheme {
  static const Color background = Color(0xFF101518);
  static const Color panel = Color(0xFF1A2225);
  static const Color panelLight = Color(0xFF222D2A);
  static const Color border = Color(0xFF303A37);

  static const Color primary = Color(0xFF91A99B);
  static const Color white = Color(0xFFF0F1ED);
  static const Color muted = Color(0xFF92999A);

  static const Color bronze = Color(0xFFB99A70);
  static const Color danger = Color(0xFFB87972);
  static const Color violet = Color(0xFF9C91A5);

  static const Color progressBackground = Color(0xFF303936);

  static BoxDecoration panelDecoration({double radius = 16}) {
    return BoxDecoration(
      color: panel,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border),
    );
  }

  static const TextStyle headingStyle = TextStyle(
    color: white,
    fontSize: 17,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle subtitleStyle = TextStyle(color: muted, fontSize: 11);
}
