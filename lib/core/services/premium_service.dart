import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Premium feature tiers.
enum PremiumTier { free, premium }

/// Features that can be gated behind premium.
enum PremiumFeature {
  // Advanced Features (from ADVANCED_ROADMAP.md)
  aiBestFitExplainer,
  predictiveFatigueMonitoring,
  pushNotificationDeepLinking,
  digitalLessonPlanHandoff,
  multiCampusDepartmentalSilos,
  bulkCsvImporter,
  interactiveDragDropTimetable,
  offlineFirstSyncing,
  parentStudentPortal,
  roomSpecificQrTags,
  adminAuditLog,
  // Theme options
  allThemes,
}

/// Service that checks whether a feature is unlocked.
/// All features are BUILT — this just controls visibility.
class PremiumService {
  PremiumTier _tier;

  PremiumService(this._tier);

  PremiumTier get tier => _tier;
  bool get isPremium => _tier == PremiumTier.premium;

  /// Check if a specific feature is available.
  bool isUnlocked(PremiumFeature feature) {
    if (_tier == PremiumTier.premium) return true;

    // Free tier features
    switch (feature) {
      case PremiumFeature.adminAuditLog:
      case PremiumFeature.allThemes:
        return true; // Always available
      default:
        return false; // Premium only
    }
  }

  /// Upgrade to premium (called after purchase verification).
  void upgrade() {
    _tier = PremiumTier.premium;
  }

  /// List of premium-only features for the upgrade screen.
  static const premiumFeatures = [
    _FeatureInfo(
      feature: PremiumFeature.aiBestFitExplainer,
      name: 'AI Best-Fit Explainer',
      description: 'Understand why each substitute was selected',
      icon: 'auto_awesome',
    ),
    _FeatureInfo(
      feature: PremiumFeature.predictiveFatigueMonitoring,
      name: 'Fatigue Monitoring',
      description: '3-day burnout alerts for overloaded faculty',
      icon: 'monitor_heart',
    ),
    _FeatureInfo(
      feature: PremiumFeature.bulkCsvImporter,
      name: 'Bulk CSV Import',
      description: 'Import faculty and schedules from spreadsheets',
      icon: 'upload_file',
    ),
    _FeatureInfo(
      feature: PremiumFeature.interactiveDragDropTimetable,
      name: 'Drag & Drop Timetable',
      description: 'Visually rearrange periods with drag gestures',
      icon: 'drag_indicator',
    ),
    _FeatureInfo(
      feature: PremiumFeature.offlineFirstSyncing,
      name: 'Offline-First Sync',
      description: 'Work without internet, sync when connected',
      icon: 'cloud_sync',
    ),
    _FeatureInfo(
      feature: PremiumFeature.parentStudentPortal,
      name: 'Parent/Student Portal',
      description: 'Read-only schedule access for parents',
      icon: 'family_restroom',
    ),
    _FeatureInfo(
      feature: PremiumFeature.multiCampusDepartmentalSilos,
      name: 'Multi-Campus Support',
      description: 'Manage multiple campuses from one dashboard',
      icon: 'domain',
    ),
  ];
}

class _FeatureInfo {
  final PremiumFeature feature;
  final String name;
  final String description;
  final String icon;

  const _FeatureInfo({
    required this.feature,
    required this.name,
    required this.description,
    required this.icon,
  });
}

/// Provider for PremiumService.
final premiumServiceProvider = Provider<PremiumService>((ref) {
  // Default to free; will be upgraded via in-app purchase later
  return PremiumService(PremiumTier.free);
});

/// Quick check provider.
final isPremiumProvider = Provider<bool>((ref) {
  return ref.watch(premiumServiceProvider).isPremium;
});
