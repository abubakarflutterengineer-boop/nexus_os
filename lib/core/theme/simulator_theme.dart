import 'package:flutter/material.dart';

class SimulatorTheme {
  static const Color background = Color(0xFF101518);
  static const Color panel = Color(0xFF1A2225);
  static const Color panelLight = Color(0xFF222C2F);
  static const Color sage = Color(0xFF91A99B);
  static const Color white = Color(0xFFF0F1ED);
  static const Color muted = Color(0xFF92999A);
  static const Color border = Color(0xFF303A37);
  static const Color orange = Color(0xFFB99A70);
  static const Color blueGrey = Color(0xFF8D9EB0);
  static const Color rose = Color(0xFFC58E91);

  static const List<Color> processColors = [
    sage,
    orange,
    blueGrey,
    rose,
    Color(0xFFB0A18A),
    Color(0xFF91A7A1),
  ];

  static Color processColor(String id) {
    final number = int.tryParse(id.replaceAll('P', '')) ?? 1;
    return processColors[(number - 1) % processColors.length];
  }

  static BoxDecoration panelDecoration({double radius = 16}) {
    return BoxDecoration(
      color: panel,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border),
    );
  }

  static BoxDecoration innerDecoration({double radius = 12}) {
    return BoxDecoration(
      color: panelLight,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border),
    );
  }

  static TextStyle headingStyle({double size = 14, Color color = white}) {
    return TextStyle(color: color, fontSize: size, fontWeight: FontWeight.w700);
  }

  static const TextStyle mutedStyle = TextStyle(color: muted, fontSize: 9);
}
