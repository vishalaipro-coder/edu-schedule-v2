import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/premium_service.dart';
import '../../core/theme/theme_extensions.dart';

/// Widget that gates content behind premium.
/// Shows the child if unlocked, or a premium upsell card if locked.
class PremiumGate extends ConsumerWidget {
  final PremiumFeature feature;
  final Widget child;
  final String? featureName;
  final String? featureDescription;

  const PremiumGate({
    super.key,
    required this.feature,
    required this.child,
    this.featureName,
    this.featureDescription,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final premium = ref.watch(premiumServiceProvider);

    if (premium.isUnlocked(feature)) return child;

    return _PremiumLockedCard(
      featureName: featureName ?? feature.name,
      featureDescription: featureDescription,
    );
  }
}

class _PremiumLockedCard extends StatelessWidget {
  final String featureName;
  final String? featureDescription;

  const _PremiumLockedCard({
    required this.featureName,
    this.featureDescription,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.eduTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: theme.surfaceContainer,
        borderRadius: BorderRadius.circular(theme.cardRadius),
        border: Border.all(color: theme.primary.withValues(alpha: 0.15)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: theme.accentGradient,
            ),
            child: Icon(Icons.lock, color: theme.onPrimary, size: 28),
          ),
          const SizedBox(height: 16),
          Text(
            featureName,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: theme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          if (featureDescription != null) ...[
            const SizedBox(height: 8),
            Text(
              featureDescription!,
              style: TextStyle(fontSize: 14, color: theme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: theme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(9999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.diamond, size: 14, color: theme.primary),
                const SizedBox(width: 6),
                Text(
                  'PREMIUM FEATURE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.0,
                    color: theme.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              gradient: theme.accentGradient,
              borderRadius: BorderRadius.circular(theme.cardRadius),
            ),
            child: Center(
              child: Text(
                'UPGRADE TO PREMIUM',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.0,
                  color: theme.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
