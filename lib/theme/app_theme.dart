import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const String fontFamily = 'DMSans';

  static const Color forestGreen = Color(0xFF37855E);
  static const Color mintGreen = Color(0xFF75D481);
  static const Color alertRed = Color(0xFFE63946);
  static const Color inkBlack = Color(0xFF111315);

  static const Color surface = Color.fromARGB(255, 255, 255, 255);
  static const Color surfaceTint = Color(0xFFF3F8F4);
  static const Color neutralSurface = Color(0xFFF4F5F7);
  static const Color line = Color(0xFFE6E9EE);
  static const Color slate = Color(0xFF525E66);
  static const Color ash = Color(0xFF8C969E);

  // Vibrant modern accents
  static const Color electricAmber = Color(0xFFF59E0B);
  static const Color electricAmberBg = Color(0xFFFEF3C7);
  static const Color electricOrange = Color(0xFFEA580C);

  static const Color waterBlue = Color(0xFF0EA5E9);
  static const Color waterBlueBg = Color(0xFFE0F2FE);
  static const Color waterIndigo = Color(0xFF2563EB);

  static const Color accentViolet = Color(0xFF6D28D9);
  static const Color accentVioletBg = Color(0xFFEDE9FE);

  static const Color streakCrimson = Color(0xFF9F1239);
  static const Color streakCrimsonBg = Color(0xFFFFE4E6);

  static const Color emerald = Color(0xFF047857);
  static const Color emeraldDot = Color(0xFF10B981);
  static const Color emeraldBg = Color(0xFFECFDF5);
  static const Color emeraldBorder = Color(0xFFA7F3D0);
  static const Color alertBg = Color(0xFFFEF2F2);
  static const Color alertBorder = Color(0xFFFECACA);

  static const Color darkBackground = Color(0xFF0C1A12);
  static const Color darkSurface = Color(0xFF14291D);
  static const Color darkLine = Color(0xFF234230);

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: forestGreen,
      onPrimary: Colors.white,
      secondary: mintGreen,
      onSecondary: Colors.black,
      tertiary: alertRed,
      onTertiary: Colors.white,
      error: alertRed,
      onError: Colors.white,
      surface: Colors.white,
      onSurface: inkBlack,
      onSurfaceVariant: slate,
      surfaceContainerHighest: surface,
      outline: line,
      outlineVariant: line,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: forestGreen,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: line),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: mintGreen,
          foregroundColor: Colors.black,
          elevation: 0,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: mintGreen,
          foregroundColor: Colors.black,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: forestGreen,
          side: const BorderSide(color: line),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: alertRed,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: forestGreen.withValues(alpha: 0.12),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(color: isSelected ? forestGreen : ash);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? forestGreen : ash,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: forestGreen, width: 1.5),
        ),
      ),
      dividerTheme: const DividerThemeData(color: line, thickness: 1),
    );
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: mintGreen,
      onPrimary: Colors.black,
      secondary: forestGreen,
      onSecondary: Colors.white,
      tertiary: alertRed,
      onTertiary: Colors.white,
      error: alertRed,
      onError: Colors.white,
      surface: darkSurface,
      onSurface: Colors.white,
      onSurfaceVariant: Color(0xFFA7C2B1),
      surfaceContainerHighest: Color(0xFF1A3525),
      outline: darkLine,
      outlineVariant: darkLine,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkSurface,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: darkLine),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: mintGreen,
          foregroundColor: Colors.black,
          elevation: 0,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: mintGreen,
          foregroundColor: Colors.black,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: mintGreen,
        foregroundColor: Colors.black,
        elevation: 3,
      ),
      dividerTheme: const DividerThemeData(color: darkLine, thickness: 1),
    );
  }
}
