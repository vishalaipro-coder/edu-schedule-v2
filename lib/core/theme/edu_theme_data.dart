import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// The 4 premium themes extracted from Stitch design exports.
enum EduThemeType {
  /// "The Silent Authority" — Charcoal/Slate monochrome
  dark,

  /// "The Digital Chancellor" — British Racing Green / Warm Ivory
  green,

  /// "The Luminous Architect" — Deep Indigo with luminous accents
  modern,

  /// Light editorial mode — Silvered grays, high legibility
  light,
}

/// Complete design token set for a single theme.
/// Every visual property that changes across themes is captured here.
class EduThemeData {
  // ─── Identity ───
  final EduThemeType type;
  final String displayName;
  final Brightness brightness;

  // ─── Surface Hierarchy (Tonal Layering) ───
  final Color background;
  final Color surface;
  final Color surfaceContainerLowest;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color surfaceBright;
  final Color surfaceVariant;

  // ─── Content Colors ───
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color onBackground;

  // ─── Primary Palette ───
  final Color primary;
  final Color primaryDim;
  final Color primaryContainer;
  final Color onPrimary;
  final Color onPrimaryContainer;

  // ─── Secondary ───
  final Color secondary;
  final Color secondaryContainer;
  final Color onSecondary;

  // ─── Error ───
  final Color error;
  final Color errorContainer;
  final Color onError;

  // ─── Outline ───
  final Color outline;
  final Color outlineVariant;

  // ─── Inverse ───
  final Color inverseSurface;

  // ─── Gradient ───
  final Color gradientStart;
  final Color gradientEnd;
  final double gradientAngle; // degrees

  // ─── Typography ───
  final String headlineFont;
  final String bodyFont;
  final String labelFont;

  // ─── Geometry ───
  final double cardRadius;
  final double chipRadius;
  final double bottomNavRadius;
  final double modalRadius;

  // ─── Glass ───
  final double glassOpacity;
  final double glassBlur;

  // ─── Shadow ───
  final Color shadowColor;
  final double shadowBlur;
  final double shadowY;

  const EduThemeData({
    required this.type,
    required this.displayName,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.surfaceBright,
    required this.surfaceVariant,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.onBackground,
    required this.primary,
    required this.primaryDim,
    required this.primaryContainer,
    required this.onPrimary,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.secondaryContainer,
    required this.onSecondary,
    required this.error,
    required this.errorContainer,
    required this.onError,
    required this.outline,
    required this.outlineVariant,
    required this.inverseSurface,
    required this.gradientStart,
    required this.gradientEnd,
    this.gradientAngle = 135,
    required this.headlineFont,
    required this.bodyFont,
    required this.labelFont,
    this.cardRadius = 16,
    this.chipRadius = 9999,
    this.bottomNavRadius = 32,
    this.modalRadius = 16,
    this.glassOpacity = 0.7,
    this.glassBlur = 24,
    required this.shadowColor,
    this.shadowBlur = 40,
    this.shadowY = 20,
  });

  /// Builds a Flutter [LinearGradient] for CTA buttons.
  LinearGradient get accentGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gradientStart, gradientEnd],
  );

  /// Converts to a Flutter [ThemeData] for seamless integration.
  ThemeData toFlutterTheme() {
    final headlineTf = _fontFamily(headlineFont);
    final bodyTf = _fontFamily(bodyFont);
    final labelTf = _fontFamily(labelFont);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primary,
        onPrimary: onPrimary,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondary: secondary,
        onSecondary: onSecondary,
        secondaryContainer: secondaryContainer,
        onSecondaryContainer: onSurfaceVariant,
        error: error,
        onError: onError,
        errorContainer: errorContainer,
        onErrorContainer: error,
        surface: surface,
        onSurface: onSurface,
        onSurfaceVariant: onSurfaceVariant,
        outline: outline,
        outlineVariant: outlineVariant,
        inverseSurface: inverseSurface,
        onInverseSurface: onPrimary,
        inversePrimary: primaryDim,
        surfaceContainerLowest: surfaceContainerLowest,
        surfaceContainerLow: surfaceContainerLow,
        surfaceContainer: surfaceContainer,
        surfaceContainerHigh: surfaceContainerHigh,
        surfaceContainerHighest: surfaceContainerHighest,
        surfaceBright: surfaceBright,
      ),
      textTheme: TextTheme(
        displayLarge: headlineTf.copyWith(
          fontSize: 57,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.04 * 57,
          color: onSurface,
        ),
        displayMedium: headlineTf.copyWith(
          fontSize: 45,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.04 * 45,
          color: onSurface,
        ),
        displaySmall: headlineTf.copyWith(
          fontSize: 36,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.04 * 36,
          color: onSurface,
        ),
        headlineLarge: headlineTf.copyWith(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.02 * 32,
          color: onSurface,
        ),
        headlineMedium: headlineTf.copyWith(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
        headlineSmall: headlineTf.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
        titleLarge: bodyTf.copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        titleMedium: bodyTf.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        titleSmall: bodyTf.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        bodyLarge: bodyTf.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: onSurface,
        ),
        bodyMedium: bodyTf.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: onSurfaceVariant,
        ),
        bodySmall: bodyTf.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: onSurfaceVariant,
        ),
        labelLarge: labelTf.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.05 * 14,
          color: onSurface,
        ),
        labelMedium: labelTf.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.05 * 12,
          color: onSurfaceVariant,
        ),
        labelSmall: labelTf.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.05 * 10,
          color: onSurfaceVariant,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceContainer,
        selectedColor: primary,
        labelStyle: labelTf.copyWith(fontSize: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(chipRadius),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          borderSide: BorderSide(color: primary, width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        labelStyle: labelTf.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.05 * 10,
          color: onSurfaceVariant,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(cardRadius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: labelTf.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1 * 12,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onSurface,
          side: BorderSide(color: outlineVariant.withValues(alpha: 0.3)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(cardRadius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surfaceContainerLow,
        selectedItemColor: onSurface,
        unselectedItemColor: onSurfaceVariant.withValues(alpha: 0.6),
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: labelTf.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.05 * 10,
        ),
        unselectedLabelStyle: labelTf.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.05 * 10,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceVariant.withValues(alpha: glassOpacity),
        foregroundColor: onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: headlineTf.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.04 * 20,
          color: onSurface,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: outlineVariant.withValues(alpha: 0.2),
        thickness: 1,
      ),
    );
  }

  TextStyle _fontFamily(String fontName) {
    switch (fontName) {
      case 'Manrope':
        return GoogleFonts.manrope();
      case 'Newsreader':
        return GoogleFonts.newsreader();
      case 'Plus Jakarta Sans':
        return GoogleFonts.plusJakartaSans();
      default:
        return GoogleFonts.manrope();
    }
  }
}
