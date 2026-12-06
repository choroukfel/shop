import 'package:material_ui/material_ui.dart';

const nomApplication = 'Fashion Store';

abstract final class AppColors {
  static const violet = Color(0xFF6A11CB);
  static const rose = Color(0xFFFF2E93);
  static const orange = Color(0xFFFF8A00);
  static const encre = Color(0xFF1B1035);
  static const lavande = Color(0xFFEDE4FF);
  static const fond = Color(0xFFF7F3FF);
  static const danger = Color(0xFFE53935);
  static const succes = Color(0xFF00B37A);

  static const primaire = violet;
  static const accent = rose;

  static const degrade = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [violet, rose, orange],
  );

  static const degradeChaud = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [orange, rose],
  );

  static const degradeDoux = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFDF2FF), lavande],
  );
}

ThemeData construireTheme() {
  final arrondi = BorderRadius.circular(18);
  final schema = ColorScheme.fromSeed(seedColor: AppColors.violet).copyWith(
    primary: AppColors.violet,
    secondary: AppColors.rose,
    tertiary: AppColors.orange,
    error: AppColors.danger,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: schema,
    scaffoldBackgroundColor: AppColors.fond,
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final plateforme in TargetPlatform.values)
          plateforme: const ZoomPageTransitionsBuilder(),
      },
    ),
    appBarTheme: const AppBarThemeData(
      backgroundColor: AppColors.violet,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 21,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.8,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Colors.white,
      prefixIconColor: AppColors.violet,
      border: OutlineInputBorder(borderRadius: arrondi),
      enabledBorder: OutlineInputBorder(
        borderRadius: arrondi,
        borderSide: const BorderSide(color: AppColors.lavande, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: arrondi,
        borderSide: const BorderSide(color: AppColors.rose, width: 2),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.violet,
        side: const BorderSide(color: AppColors.violet, width: 1.8),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.rose,
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.rose),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.encre,
      contentTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
