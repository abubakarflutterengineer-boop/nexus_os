import 'package:flutter/material.dart';

class InfoTheme {
  static const Color background = Color(0xFF0D1214);
  static const Color panel = Color(0xFF171F21);
  static const Color panelHover = Color(0xFF202B2D);
  static const Color border = Color(0xFF34403F);

  static const Color white = Color(0xFFF0F1ED);
  static const Color muted = Color(0xFF929D9B);

  static const Color primary = Color(0xFF91B5A3);
  static const Color bronze = Color(0xFFC2A17A);
  static const Color violet = Color(0xFFA69BB9);
  static const Color rose = Color(0xFFC58E91);
  static const Color blueGrey = Color(0xFF91A9B8);

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF11191B), background, Color(0xFF101718)],
  );

  static TextStyle heading({
    double size = 15,
    Color color = white,
    FontWeight weight = FontWeight.w600,
  }) {
    return TextStyle(
      fontSize: size,
      color: color,
      fontWeight: weight,
      letterSpacing: 0.2,
    );
  }

  static TextStyle caption({
    double size = 10,
    Color color = muted,
    FontWeight weight = FontWeight.w500,
  }) {
    return TextStyle(
      fontSize: size,
      color: color,
      fontWeight: weight,
      letterSpacing: 1.1,
    );
  }
}
