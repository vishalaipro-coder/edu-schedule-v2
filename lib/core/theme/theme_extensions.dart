import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'edu_theme_data.dart';
import 'theme_provider.dart';

/// Extension on [BuildContext] for quick access to EduSchedule theme tokens.
extension EduThemeExtension on BuildContext {
  /// Access the full EduThemeData from a WidgetRef-free context.
  /// Requires the widget tree to have an [EduThemeScope] ancestor.
  EduThemeData get eduTheme {
    final scope = EduThemeScope.of(this);
    return scope;
  }
}

/// InheritedWidget that provides [EduThemeData] down the tree.
/// This allows non-Riverpod widgets to access theme tokens easily.
class EduThemeScope extends InheritedWidget {
  final EduThemeData theme;

  const EduThemeScope({super.key, required this.theme, required super.child});

  static EduThemeData of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<EduThemeScope>();
    assert(scope != null, 'No EduThemeScope found in widget tree');
    return scope!.theme;
  }

  @override
  bool updateShouldNotify(EduThemeScope oldWidget) =>
      theme.type != oldWidget.theme.type;
}

/// Convenience widget that wraps a child with the current theme scope.
class EduThemeScopeWidget extends ConsumerWidget {
  final Widget child;

  const EduThemeScopeWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    return EduThemeScope(theme: theme, child: child);
  }
}
