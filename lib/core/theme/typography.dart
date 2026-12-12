import 'package:material_ui/material_ui.dart';

abstract final class AppTypography {
  static const String sansFamily = 'PlusJakartaSans';
  static const String letterFamily = 'CourierPrime';

  static const TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: sansFamily,
      fontSize: 26,
      fontWeight: FontWeight.w700,
      height: 1.4,
    ),
    headlineLarge: TextStyle(
      fontFamily: sansFamily,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.4,
    ),
    titleLarge: TextStyle(
      fontFamily: sansFamily,
      fontSize: 20,
      fontWeight: FontWeight.w700,
      height: 1.4,
    ),
    titleMedium: TextStyle(
      fontFamily: sansFamily,
      fontSize: 16,
      fontWeight: FontWeight.w700,
      height: 1.4,
    ),
    bodyLarge: TextStyle(fontFamily: sansFamily, fontSize: 16, height: 1.4),
    bodyMedium: TextStyle(fontFamily: sansFamily, fontSize: 14, height: 1.4),
    bodySmall: TextStyle(fontFamily: sansFamily, fontSize: 12, height: 1.4),
    labelLarge: TextStyle(
      fontFamily: sansFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.4,
    ),
  );

  static const TextStyle letterPreview = TextStyle(
    fontFamily: letterFamily,
    fontSize: 14,
    height: 1.5,
  );
}
