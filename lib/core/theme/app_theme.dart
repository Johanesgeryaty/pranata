import 'package:material_ui/material_ui.dart';

import 'colors.dart';
import 'typography.dart';

abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    fontFamily: AppTypography.sansFamily,
    textTheme: AppTypography.textTheme,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: PranataColors.primary,
          surface: PranataColors.background,
        ).copyWith(
          primary: PranataColors.primary,
          surface: PranataColors.background,
        ),
    scaffoldBackgroundColor: PranataColors.background,
  );
}
