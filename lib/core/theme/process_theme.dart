import 'package:flutter/material.dart';

class ProcessesTheme {
  static const Color background = Color(0xFF080909);
  static const Color surface = Color(0xFF101313);
  static const Color card = Color(0xFF171A19);
  static const Color elevated = Color(0xFF202422);
  static const Color border = Color(0xFF2A302D);

  static const Color accent = Color(0xFFB89A6A);
  static const Color accentDim = Color(0xFF806B4C);

  static const Color textColor = Color(0xFFECEAE5);
  static const Color muted = Color(0xFF999995);
  static const Color subtle = Color(0xFF656865);

  static const Color cpuColor = Color(0xFFB89A6A);
  static const Color memoryColor = Color(0xFF9A9D83);
  static const Color danger = Color(0xFFB87569);

  static const List<String> sortOptions = ['Memory', 'CPU', 'Name'];

  static BoxDecoration panelDecoration() {
    return BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: border, width: 0.8),
    );
  }

  static const TextStyle tableHeaderStyle = TextStyle(
    color: subtle,
    fontSize: 9,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.7,
  );
}
