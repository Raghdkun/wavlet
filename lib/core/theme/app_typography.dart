import 'package:flutter/painting.dart';

abstract final class AppTypography {
  static const _heading = 'Sora';
  static const _body = 'PlusJakartaSans';

  // Headings (Sora)
  static TextStyle h1 = TextStyle(
    fontFamily: _heading,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  static TextStyle h2 = TextStyle(
    fontFamily: _heading,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  static TextStyle h3 = TextStyle(
    fontFamily: _heading,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  static TextStyle h4 = TextStyle(
    fontFamily: _heading,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  // Body (Plus Jakarta Sans)
  static TextStyle bodyLarge = TextStyle(
    fontFamily: _body,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static TextStyle bodyMedium = TextStyle(
    fontFamily: _body,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static TextStyle bodySmall = TextStyle(
    fontFamily: _body,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  // Labels
  static TextStyle labelLarge = TextStyle(
    fontFamily: _body,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  static TextStyle labelMedium = TextStyle(
    fontFamily: _body,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  static TextStyle labelSmall = TextStyle(
    fontFamily: _body,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    height: 1.3,
  );

  // Special
  static TextStyle amount = TextStyle(
    fontFamily: _heading,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  static TextStyle amountSmall = TextStyle(
    fontFamily: _heading,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );
}
