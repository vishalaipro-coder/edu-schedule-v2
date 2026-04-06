import 'package:flutter/material.dart';
import 'edu_theme_data.dart';

/// All 4 premium Stitch themes — pixel-perfect from the design exports.
class EduThemes {
  EduThemes._();

  // ═══════════════════════════════════════════════════════════════
  // DARK — "The Silent Authority" (Monolith Editorial)
  // ═══════════════════════════════════════════════════════════════
  static const dark = EduThemeData(
    type: EduThemeType.dark,
    displayName: 'The Monolith',
    brightness: Brightness.dark,
    // Surfaces
    background: Color(0xFF0E0E0E),
    surface: Color(0xFF0E0E0E),
    surfaceContainerLowest: Color(0xFF000000),
    surfaceContainerLow: Color(0xFF131313),
    surfaceContainer: Color(0xFF191A1A),
    surfaceContainerHigh: Color(0xFF1F2020),
    surfaceContainerHighest: Color(0xFF252626),
    surfaceBright: Color(0xFF2B2C2C),
    surfaceVariant: Color(0xFF252626),
    // Content
    onSurface: Color(0xFFE7E5E5),
    onSurfaceVariant: Color(0xFFB0AFAD),
    onBackground: Color(0xFFE7E5E5),
    // Primary — Silver
    primary: Color(0xFFC7C6C6),
    primaryDim: Color(0xFFB9B9B9),
    primaryContainer: Color(0xFF505050),
    onPrimary: Color(0xFF3F4041),
    onPrimaryContainer: Color(0xFFD0D0D0),
    // Secondary
    secondary: Color(0xFF9E9E9E),
    secondaryContainer: Color(0xFF3B3B3C),
    onSecondary: Color(0xFF1F2020),
    // Error
    error: Color(0xFFEE7D77),
    errorContainer: Color(0xFF7F2927),
    onError: Color(0xFF490106),
    // Outline
    outline: Color(0xFF8E8D8D),
    outlineVariant: Color(0xFF5A5A5A),
    // Inverse
    inverseSurface: Color(0xFFFCF9F8),
    // Gradient — Silver Brushed Metal
    gradientStart: Color(0xFFC7C6C6),
    gradientEnd: Color(0xFFB9B9B9),
    gradientAngle: 135,
    // Typography — Manrope everywhere
    headlineFont: 'Manrope',
    bodyFont: 'Manrope',
    labelFont: 'Manrope',
    // Geometry
    cardRadius: 16, // 1rem
    chipRadius: 9999,
    bottomNavRadius: 32,
    modalRadius: 16,
    // Glass
    glassOpacity: 0.7,
    glassBlur: 24,
    // Shadow — Ambient editorial glow
    shadowColor: Color(0x0AE7E5E5), // rgba(231,229,229,0.04)
    shadowBlur: 40,
    shadowY: 20,
  );

  // ═══════════════════════════════════════════════════════════════
  // GREEN — "The Digital Chancellor" (Oxbridge Legacy)
  // ═══════════════════════════════════════════════════════════════
  static const green = EduThemeData(
    type: EduThemeType.green,
    displayName: 'Oxbridge Heritage',
    brightness: Brightness.light,
    // Surfaces — Warm Ivory
    background: Color(0xFFFBFAEE),
    surface: Color(0xFFFBFAEE),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF5F4E8),
    surfaceContainer: Color(0xFFEFEEE2),
    surfaceContainerHigh: Color(0xFFE9E8DC),
    surfaceContainerHighest: Color(0xFFE4E3D7),
    surfaceBright: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFE4E3D7),
    // Content — Ink
    onSurface: Color(0xFF1B1C15),
    onSurfaceVariant: Color(0xFF46483C),
    onBackground: Color(0xFF1B1C15),
    // Primary — British Racing Green
    primary: Color(0xFF061B0E),
    primaryDim: Color(0xFF1B3022),
    primaryContainer: Color(0xFF1B3022),
    onPrimary: Color(0xFFFFFFFF),
    onPrimaryContainer: Color(0xFFD0E9D4),
    // Secondary — Forest Green
    secondary: Color(0xFF006E0C),
    secondaryContainer: Color(0xFFD0E9D4),
    onSecondary: Color(0xFFFFFFFF),
    // Error
    error: Color(0xFFBA1A1A),
    errorContainer: Color(0xFFFFDAD6),
    onError: Color(0xFFFFFFFF),
    // Outline
    outline: Color(0xFF757870),
    outlineVariant: Color(0xFFC5C7B9),
    // Inverse
    inverseSurface: Color(0xFF303128),
    // Gradient — Racing Green lacquer
    gradientStart: Color(0xFF061B0E),
    gradientEnd: Color(0xFF1B3022),
    gradientAngle: 135,
    // Typography — Newsreader (serif) + Manrope
    headlineFont: 'Newsreader',
    bodyFont: 'Manrope',
    labelFont: 'Manrope',
    // Geometry — 20px radius (softer academic feel)
    cardRadius: 20,
    chipRadius: 9999,
    bottomNavRadius: 32,
    modalRadius: 20,
    // Glass
    glassOpacity: 0.8,
    glassBlur: 24,
    // Shadow — Primary-tinted ambient
    shadowColor: Color(0x0F1B3022), // rgba(27,48,34,0.06)
    shadowBlur: 40,
    shadowY: 20,
  );

  // ═══════════════════════════════════════════════════════════════
  // MODERN — "The Luminous Architect" (Indigo)
  // ═══════════════════════════════════════════════════════════════
  static const modern = EduThemeData(
    type: EduThemeType.modern,
    displayName: 'Luminous Architect',
    brightness: Brightness.dark,
    // Surfaces — Deep Indigo
    background: Color(0xFF121318),
    surface: Color(0xFF121318),
    surfaceContainerLowest: Color(0xFF0D0E13),
    surfaceContainerLow: Color(0xFF17181D),
    surfaceContainer: Color(0xFF1E1F24),
    surfaceContainerHigh: Color(0xFF292A2F),
    surfaceContainerHighest: Color(0xFF34343A),
    surfaceBright: Color(0xFF2E2F34),
    surfaceVariant: Color(0xFF292A2F),
    // Content
    onSurface: Color(0xFFE4E1E9),
    onSurfaceVariant: Color(0xFFC7C5CE),
    onBackground: Color(0xFFE4E1E9),
    // Primary — Luminous Indigo
    primary: Color(0xFFBAC3FF),
    primaryDim: Color(0xFF8E99E0),
    primaryContainer: Color(0xFF3F51B5),
    onPrimary: Color(0xFF1A237E),
    onPrimaryContainer: Color(0xFFE8EAFF),
    // Secondary
    secondary: Color(0xFFC7C5CE),
    secondaryContainer: Color(0xFF44444C),
    onSecondary: Color(0xFF2E2E36),
    // Error
    error: Color(0xFFFF8A80),
    errorContainer: Color(0xFF93000A),
    onError: Color(0xFF690005),
    // Outline
    outline: Color(0xFF8E8E96),
    outlineVariant: Color(0xFF44444C),
    // Inverse
    inverseSurface: Color(0xFFE4E1E9),
    // Gradient — Indigo glow
    gradientStart: Color(0xFFBAC3FF),
    gradientEnd: Color(0xFF3F51B5),
    gradientAngle: 45,
    // Typography — Plus Jakarta Sans
    headlineFont: 'Plus Jakarta Sans',
    bodyFont: 'Plus Jakarta Sans',
    labelFont: 'Plus Jakarta Sans',
    // Geometry — 12px radius (architectural)
    cardRadius: 12,
    chipRadius: 9999,
    bottomNavRadius: 32,
    modalRadius: 12,
    // Glass
    glassOpacity: 0.6,
    glassBlur: 20,
    // Shadow — Indigo-tinted ambient
    shadowColor: Color(0x14121318), // 8% opacity indigo
    shadowBlur: 80,
    shadowY: 20,
  );

  // ═══════════════════════════════════════════════════════════════
  // LIGHT — "The Editorial" (Light Silver)
  // ═══════════════════════════════════════════════════════════════
  static const light = EduThemeData(
    type: EduThemeType.light,
    displayName: 'Slate Light',
    brightness: Brightness.light,
    // Surfaces — Light editorial
    background: Color(0xFFFCF9F8),
    surface: Color(0xFFFCF9F8),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF6F3F2),
    surfaceContainer: Color(0xFFF0EDEC),
    surfaceContainerHigh: Color(0xFFEAE7E6),
    surfaceContainerHighest: Color(0xFFE5E2E1),
    surfaceBright: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFE5E2E1),
    // Content
    onSurface: Color(0xFF1C1B1B),
    onSurfaceVariant: Color(0xFF4D4C4C),
    onBackground: Color(0xFF1C1B1B),
    // Primary — Dark Silver
    primary: Color(0xFF5E5F5F),
    primaryDim: Color(0xFF767676),
    primaryContainer: Color(0xFFE3E2E2),
    onPrimary: Color(0xFFFFFFFF),
    onPrimaryContainer: Color(0xFF3E3F40),
    // Secondary
    secondary: Color(0xFF5E5F5F),
    secondaryContainer: Color(0xFFE3E2E2),
    onSecondary: Color(0xFFFFFFFF),
    // Error
    error: Color(0xFFBA1A1A),
    errorContainer: Color(0xFFFFDAD6),
    onError: Color(0xFFFFFFFF),
    // Outline
    outline: Color(0xFF7D7C7C),
    outlineVariant: Color(0xFFCDCACA),
    // Inverse
    inverseSurface: Color(0xFF313030),
    // Gradient — Silver
    gradientStart: Color(0xFF5E5F5F),
    gradientEnd: Color(0xFF767676),
    gradientAngle: 135,
    // Typography — Manrope
    headlineFont: 'Manrope',
    bodyFont: 'Manrope',
    labelFont: 'Manrope',
    // Geometry
    cardRadius: 16,
    chipRadius: 9999,
    bottomNavRadius: 32,
    modalRadius: 16,
    // Glass
    glassOpacity: 0.8,
    glassBlur: 24,
    // Shadow — Subtle neutral
    shadowColor: Color(0x141C1B1B),
    shadowBlur: 40,
    shadowY: 20,
  );

  /// Retrieve theme data by type.
  static EduThemeData fromType(EduThemeType type) {
    switch (type) {
      case EduThemeType.dark:
        return dark;
      case EduThemeType.green:
        return green;
      case EduThemeType.modern:
        return modern;
      case EduThemeType.light:
        return light;
    }
  }

  /// All available themes for the settings selector.
  static const all = [dark, green, modern, light];
}
