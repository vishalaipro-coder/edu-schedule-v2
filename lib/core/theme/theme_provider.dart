import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'edu_theme_data.dart';
import 'edu_themes.dart';

/// Key for persisting the theme choice.
const _kThemeKey = 'edu_theme_type';

/// Notifier that manages the active theme and persists the choice.
class ThemeNotifier extends StateNotifier<EduThemeData> {
  final SharedPreferences _prefs;

  ThemeNotifier(this._prefs)
    : super(EduThemes.fromType(_loadSavedType(_prefs)));

  static EduThemeType _loadSavedType(SharedPreferences prefs) {
    final saved = prefs.getString(_kThemeKey);
    if (saved == null) return EduThemeType.dark; // Default: Silent Authority
    try {
      return EduThemeType.values.firstWhere((t) => t.name == saved);
    } catch (_) {
      return EduThemeType.dark;
    }
  }

  /// Switch to a new theme and persist the choice.
  void setTheme(EduThemeType type) {
    state = EduThemes.fromType(type);
    _prefs.setString(_kThemeKey, type.name);
  }

  /// Get the current theme type.
  EduThemeType get currentType => state.type;
}

/// Provider for [SharedPreferences] (must be overridden in main).
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Override sharedPreferencesProvider in main()');
});

/// Global theme notifier provider.
final themeProvider = StateNotifierProvider<ThemeNotifier, EduThemeData>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ThemeNotifier(prefs);
});
