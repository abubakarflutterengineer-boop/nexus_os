import 'package:flutter/material.dart';

class ReportViewStyles {
  static const Color background = Color(0xFF101518);
  static const Color card = Color(0xFF1A2225);
  static const Color cardLight = Color(0xFF222C2F);
  static const Color border = Color(0xFF303A37);
  static const Color text = Color(0xFFF0F1ED);
  static const Color muted = Color(0xFF92999A);
  static const Color green = Color(0xFF91A99B);
  static const Color orange = Color(0xFFB99A70);
  static const Color purple = Color(0xFF9B91B5);
  static const Color red = Color(0xFFC58E91);

  static const Color processBackground = Color(0xFF151C1F);

  static BoxDecoration panelDecoration({double radius = 16}) {
    return BoxDecoration(
      color: card,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border),
    );
  }

  static BoxDecoration processDecoration({double radius = 13}) {
    return BoxDecoration(
      color: processBackground,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border),
    );
  }
}
