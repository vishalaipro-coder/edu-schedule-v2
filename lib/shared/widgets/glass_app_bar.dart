import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/theme_extensions.dart';

/// Frosted glass app bar matching the Stitch "glass-header" pattern.
/// Used across Dashboard, Timetable, Substitution, Faculty, Leaves, Settings.
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final IconData? leadingIcon;
  final Widget? leadingWidget;
  final List<Widget>? actions;
  final Widget? bottom;
  final double height;

  const GlassAppBar({
    super.key,
    required this.title,
    this.leadingIcon,
    this.leadingWidget,
    this.actions,
    this.bottom,
    this.height = 64,
  });

  @override
  Size get preferredSize => Size.fromHeight(height + (bottom != null ? 48 : 0));

  @override
  Widget build(BuildContext context) {
    final theme = context.eduTheme;

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: theme.glassBlur,
          sigmaY: theme.glassBlur,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: theme.surfaceVariant.withValues(alpha: theme.glassOpacity),
            boxShadow: [
              BoxShadow(
                color: theme.shadowColor,
                blurRadius: theme.shadowBlur,
                offset: Offset(0, theme.shadowY),
              ),
            ],
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: height,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        // Leading
                        if (leadingWidget != null) ...[
                          leadingWidget!,
                          const SizedBox(width: 12),
                        ] else if (leadingIcon != null) ...[
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: theme.surfaceContainer,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: theme.outlineVariant.withValues(
                                  alpha: 0.1,
                                ),
                              ),
                            ),
                            child: Icon(
                              leadingIcon,
                              color: theme.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],

                        // Title
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.04 * 20,
                            color: theme.onSurface,
                          ),
                        ),

                        const Spacer(),

                        // Actions
                        if (actions != null) ...actions!,
                      ],
                    ),
                  ),
                ),

                // Optional bottom widget (e.g., filter chips)
                if (bottom != null) bottom!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Notification bell button used in the top-right of almost every screen.
class NotificationBell extends StatelessWidget {
  final VoidCallback? onTap;

  const NotificationBell({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = context.eduTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.transparent,
        ),
        child: Icon(
          Icons.notifications_outlined,
          color: theme.primary,
          size: 24,
        ),
      ),
    );
  }
}
