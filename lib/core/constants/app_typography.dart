import 'package:material_ui/material_ui.dart';

class AppTypography {
  static const String fontFamily = 'Manrope';

  static const heading = TextStyle(
    fontFamily: fontFamily,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: Color(0xFFF2F5F7),
  );

  static const title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: Color(0xFFF2F5F7),
  );

  static const body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: Color(0xFF9AAAB9),
  );

  static const label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: Color(0xFF8292A2),
  );

  static const metric = TextStyle(
    fontFamily: 'Consolas',
    fontSize: 25,
    fontWeight: FontWeight.bold,
    color: Color(0xFFF2F5F7),
  );
}
