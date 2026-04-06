import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../app_router.dart';

/// Welcome / Onboarding screen — matching `welcome_onboarding_dark` Stitch export.
/// Features: Hero text, Create/Join cards, stat row, footer.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.eduTheme;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: theme.background,
      body: Stack(
        children: [
          // ─── Background Architectural Blurs ───
          Positioned(
            top: -size.height * 0.1,
            right: -size.width * 0.05,
            child: Container(
              width: 500,
              height: 500,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.surfaceVariant.withValues(alpha: 0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -size.height * 0.1,
            left: -size.width * 0.05,
            child: Container(
              width: 600,
              height: 600,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.primary.withValues(alpha: 0.05),
              ),
            ),
          ),

          // ─── Glass Header ───
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: theme.glassBlur,
                  sigmaY: theme.glassBlur,
                ),
                child: Container(
                  color: theme.surfaceVariant.withValues(
                    alpha: theme.glassOpacity,
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 24,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.account_balance,
                                color: theme.primary,
                                size: 28,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                theme.displayName,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.04 * 20,
                                  color: theme.onSurface,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'VERSION 4.2.0',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 1.0,
                              color: theme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ─── Main Content ───
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 120, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: theme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(
                        color: theme.outlineVariant.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      'ACADEMIC EXCELLENCE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: theme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Hero Headline
                  Text(
                    'Architecting the\nFuture of Learning.',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                      letterSpacing: -0.04 * 48,
                      color: theme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Subtitle
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: Text(
                      'Experience the silent authority of administrative precision. EduSchedule provides the infrastructure for institutions that demand clarity over noise.',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w300,
                        height: 1.6,
                        color: theme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // ─── Bento Action Cards ───
                  _ActionCard(
                    theme: theme,
                    icon: Icons.add_business,
                    title: 'Establish New',
                    subtitle:
                        'Register a fresh institution profile and define your academic hierarchies from the ground up.',
                    buttonText: 'CREATE INSTITUTION',
                    isPrimary: true,
                    bgIcon: Icons.architecture,
                    onTap: () {
                      context.go(AppRoutes.createInstitution);
                    },
                  ),
                  const SizedBox(height: 16),
                  _ActionCard(
                    theme: theme,
                    icon: Icons.login,
                    title: 'Enter Domain',
                    subtitle:
                        'Use an invitation code or administrative credentials to access an existing institutional network.',
                    buttonText: 'JOIN INSTITUTION',
                    isPrimary: false,
                    onTap: () {
                      context.go(AppRoutes.joinInstitution);
                    },
                  ),

                  const SizedBox(height: 64),

                  // ─── Stats Row ───
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Trust badge area
                      Expanded(
                        flex: 2,
                        child: Container(
                          height: 160,
                          decoration: BoxDecoration(
                            color: theme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(
                              theme.cardRadius,
                            ),
                          ),
                          child: Stack(
                            children: [
                              // Gradient overlay
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                      theme.cardRadius,
                                    ),
                                    gradient: LinearGradient(
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                      colors: [
                                        theme.background,
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 16,
                                left: 16,
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.verified,
                                      size: 12,
                                      color: theme.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'TRUSTED BY 400+ GLOBAL ACADEMIES',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w400,
                                        letterSpacing: 2.0,
                                        color: theme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 32),
                      // Stat
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 48,
                              height: 1,
                              color: theme.outlineVariant.withValues(
                                alpha: 0.3,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '99.9%',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w300,
                                color: theme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'UPTIME SCHEDULE PRECISION',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 2.0,
                                color: theme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '"The Monolith has redefined how we perceive institutional synchronization."',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w300,
                                fontStyle: FontStyle.italic,
                                color: theme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 48),

                  // ─── Footer ───
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Wrap(
                          spacing: 16,
                          children: [
                            _FooterLink(text: 'PRIVACY', theme: theme),
                            _FooterLink(text: 'DOCS', theme: theme),
                            _FooterLink(text: 'SUPPORT', theme: theme),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: theme.primary,
                              boxShadow: [
                                BoxShadow(
                                  color: theme.primary.withValues(alpha: 0.4),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'SYSTEM NOMINAL',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w400,
                              letterSpacing: 1.5,
                              color: theme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Action Card (Create / Join) ───
class _ActionCard extends StatelessWidget {
  final dynamic theme;
  final IconData icon;
  final String title;
  final String subtitle;
  final String buttonText;
  final bool isPrimary;
  final IconData? bgIcon;
  final VoidCallback? onTap;

  const _ActionCard({
    required this.theme,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.isPrimary,
    this.bgIcon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: theme.surfaceContainer,
          borderRadius: BorderRadius.circular(theme.cardRadius),
          border: isPrimary
              ? null
              : Border.all(color: theme.outlineVariant.withValues(alpha: 0.1)),
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: theme.shadowColor,
                    blurRadius: theme.shadowBlur,
                    offset: Offset(0, theme.shadowY),
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            // Background icon (ghost)
            if (bgIcon != null)
              Positioned(
                bottom: -40,
                right: -20,
                child: Opacity(
                  opacity: 0.03,
                  child: Icon(bgIcon, size: 200, color: theme.onSurface),
                ),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  size: 36,
                  color: isPrimary ? theme.onSurface : theme.onSurfaceVariant,
                ),
                const SizedBox(height: 24),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: theme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 1.4,
                    color: theme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 32),
                // CTA Button
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: isPrimary ? theme.accentGradient : null,
                    color: isPrimary ? null : Colors.transparent,
                    borderRadius: BorderRadius.circular(theme.cardRadius),
                    border: isPrimary
                        ? null
                        : Border.all(color: theme.outlineVariant),
                  ),
                  child: Center(
                    child: Text(
                      buttonText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.0,
                        color: isPrimary ? theme.onPrimary : theme.onSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String text;
  final dynamic theme;

  const _FooterLink({required this.text, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w400,
        letterSpacing: 1.5,
        color: theme.onSurfaceVariant,
      ),
    );
  }
}
