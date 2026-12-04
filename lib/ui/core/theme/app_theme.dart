import 'package:material_ui/material_ui.dart';
import '../../../domain/models/calculator_models.dart';

/// Luminous "Sunlit Tactile Glass" light-only color tokens matching the UI samples.
class AppColors {
  const AppColors._();

  static const Color porcelain = Color(0xFFFFFFFF);
  static const Color alabaster = Color(0xFFF7FAFF);
  static const Color historyBg = Color(0xFFF4F8FF);
  static const Color segmentedTrack = Color(0xFFE8F1FA);

  static const Color skyWash = Color(0xFFE0F2FE);
  static const Color mintWash = Color(0xFFECFDF5);
  static const Color lavenderWash = Color(0xFFEDE9FE);

  static const Color operatorSurface = Color(0xFFE1F2FE);
  static const Color operatorSurfaceEnd = Color(0xFFD6EDFE);
  static const Color cerulean = Color(0xFF0284C7);

  static const Color cyanAccent = Color(0xFF0EA5E9);
  static const Color skyBright = Color(0xFF38BDF8);
  static const Color mintBright = Color(0xFF34D399);
  static const Color aquaMint = Color(0xFF14B8A6);
  static const Color aquaBright = Color(0xFF2DD4BF);
  static const Color periwinkle = Color(0xFF818CF8);

  static const Color slateNavy = Color(0xFF0F172A);
  static const Color indigoSlate = Color(0xFF475569);
  static const Color mutedSlate = Color(0xFF64748B);

  static const List<Color> equalsGradient = [
    Color(0xFF27B9F2),
    Color(0xFF0EA5E9),
    Color(0xFF2DD4BF),
  ];

  static const List<Color> voicePillGradient = [
    Color(0xCCF0FDFA),
    Color(0xCCBAE6FD),
    Color(0xCCC7D2FE),
  ];

  static const List<Color> aquaMicGradient = [
    Color(0xFF38BDF8),
    Color(0xFF2DD4BF),
  ];

  static List<BoxShadow> get ambientCardShadow => [
        BoxShadow(
          color: cyanAccent.withValues(alpha: 0.08),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: slateNavy.withValues(alpha: 0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get keycapShadow => [
        BoxShadow(
          color: cyanAccent.withValues(alpha: 0.07),
          blurRadius: 14,
          offset: const Offset(0, 6),
        ),
        BoxShadow(
          color: slateNavy.withValues(alpha: 0.04),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ];

  static List<Color> chipGradient(ChipTone tone) {
    switch (tone) {
      case ChipTone.sky:
        return const [Color(0xFFCBEAFE), Color(0xFFBAE6FD)];
      case ChipTone.mint:
        return const [Color(0xFFC2F5E4), Color(0xFFA7F3D0)];
      case ChipTone.periwinkle:
        return const [Color(0xFFD8DCFB), Color(0xFFC7D2FE)];
      case ChipTone.apricot:
        return const [Color(0xFFFED7BD), Color(0xFFFEC5A7)];
    }
  }

  static List<Color> badgeGradient(HistoryBadgeColor color) {
    switch (color) {
      case HistoryBadgeColor.coral:
        return const [Color(0xFFFB8A6E), Color(0xFFF96854)];
      case HistoryBadgeColor.mint:
        return const [Color(0xFF6EE7B7), Color(0xFF34D399)];
      case HistoryBadgeColor.sky:
        return const [Color(0xFF7DD3FC), Color(0xFF38BDF8)];
      case HistoryBadgeColor.periwinkle:
        return const [Color(0xFFA5B4FC), Color(0xFF818CF8)];
    }
  }
}

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.alabaster,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.cyanAccent,
        brightness: Brightness.light,
        surface: AppColors.porcelain,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: AppColors.slateNavy,
          fontWeight: FontWeight.w600,
          letterSpacing: -1.2,
        ),
        titleLarge: TextStyle(
          color: AppColors.slateNavy,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        bodyMedium: TextStyle(
          color: AppColors.slateNavy,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
