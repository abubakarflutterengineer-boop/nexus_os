import 'package:flutter/material.dart';

class PerformanceTheme {
  static const Color background = Color(0xFF111821);
  static const Color surface = Color(0xFF1C2632);
  static const Color card = Color(0xFF222D39);
  static const Color primary = Color(0xFF78B8AA);
  static const Color muted = Color(0xFF8292A2);
  static const Color border = Color(0xFF354252);

  static const Color cpu = Color(0xFF73B8E8);
  static const Color memory = Color(0xFF69B7A2);
  static const Color gpu = Color(0xFFA78BD0);
  static const Color storage = Color(0xFFC49A65);
  static const Color error = Color(0xFFD77D78);

  static const Color heading = Color(0xFFF2F5F7);

  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(14));

  static BoxDecoration panelDecoration = BoxDecoration(
    color: surface,
    borderRadius: cardRadius,
    border: Border.all(color: border),
  );

  static BoxDecoration cardDecoration = BoxDecoration(
    color: card,
    borderRadius: BorderRadius.circular(13),
    border: Border.all(color: border),
  );

  static const TextStyle headingStyle = TextStyle(
    color: heading,
    fontSize: 16,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle mutedStyle = TextStyle(color: muted, fontSize: 11);
}
