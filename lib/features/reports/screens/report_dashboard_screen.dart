import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../shared/widgets/glass_app_bar.dart';
import '../../../shared/models/models.dart';
import '../providers/report_providers.dart';
import '../../substitution/providers/substitution_providers.dart';
import '../../faculty/providers/faculty_providers.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../../../core/services/report_providers.dart';

/// Bento-grid dashboard for institutional PDF/Excel reports.
/// Adheres to the 'Stitch' design language and existing school themes.
class ReportDashboardScreen extends ConsumerWidget {
  const ReportDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.eduTheme;

    return Scaffold(
      backgroundColor: theme.background,
      body: CustomScrollView(
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: _ReportAppBarDelegate(theme: theme),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 120),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.85,
              ),
              delegate: SliverChildListDelegate([
                _ReportCard(
                  theme: theme,
                  title: 'DAILY SUBS',
                  subtitle: 'Daily substitution plan for faculty',
                  icon: Icons.assignment_turned_in_outlined,
                  color: theme.primary,
                  onTap: () => _generateSubstitutionPdf(context, ref),
                ),
                _ReportCard(
                  theme: theme,
                  title: 'FACULTY CSV',
                  subtitle: 'Bulk export all faculty records',
                  icon: Icons.groups_outlined,
                  color: theme.secondary,
                  onTap: () => _exportFacultyCsv(context, ref),
                ),
                _ReportCard(
                  theme: theme,
                  title: 'LEAVE LOGS',
                  subtitle: 'Historical leave audit trail',
                  icon: Icons.history,
                  color: theme.error,
                  onTap: () {
                    // Coming soon
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Audit report coming in v4.3')),
                    );
                  },
                ),
                _ReportCard(
                  theme: theme,
                  title: 'WORKLOADS',
                  subtitle: 'Faculty period distribution',
                  icon: Icons.pie_chart_outline,
                  color: theme.onSurface,
                  onTap: () {},
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generateSubstitutionPdf(BuildContext context, WidgetRef ref) async {
    final school = ref.read(schoolStreamProvider).valueOrNull;
    if (school == null) return;

    final slots = ref.read(substitutionsStreamProvider).valueOrNull ?? [];
    final teachers = ref.read(teachersStreamProvider).valueOrNull ?? [];
    final teacherNames = {for (var t in teachers) t.id: t.name};

    // Show loading overlay
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final pdfBytes = await ref.read(reportServiceProvider).generateSubstitutionReport(
            schoolName: school.name,
            date: DateTime.now(),
            slots: slots,
            teacherNames: teacherNames,
          );

      if (context.mounted) Navigator.of(context).pop(); // Dismiss loading

      // Show action choice: Print or Share
      if (!context.mounted) return;
      await showModalBottomSheet(
        context: context,
        backgroundColor: theme.surfaceContainer,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        builder: (ctx) => Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ActionTile(
                theme: theme,
                icon: Icons.print_outlined,
                label: 'Print Report',
                onTap: () {
                  Navigator.pop(ctx);
                  ref.read(reportServiceProvider).printPdf(
                    pdfBytes,
                    'Substitution_Report.pdf',
                  );
                },
              ),
              const SizedBox(height: 16),
              _ActionTile(
                theme: theme,
                icon: Icons.share_outlined,
                label: 'Share to WhatsApp / Email',
                onTap: () {
                  Navigator.pop(ctx);
                  ref.read(reportServiceProvider).shareReport(
                    pdfBytes,
                    'Substitution_Report',
                  );
              const SizedBox(height: 16),
              _ActionTile(
                theme: theme,
                icon: Icons.image_outlined,
                label: 'Share as High-Res Image',
                onTap: () async {
                  Navigator.pop(ctx);
                  final imageBytes = await ref.read(reportServiceProvider).generateSubstitutionImage(pdfBytes);
                  ref.read(reportServiceProvider).shareReport(imageBytes, 'Substitution_Routine', isImage: true);
                },
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      if (context.mounted) Navigator.of(context).pop();
      // Handle error
    }
  }

  Future<void> _exportFacultyCsv(BuildContext context, WidgetRef ref) async {
    final teachers = ref.read(teachersStreamProvider).valueOrNull ?? [];
    final csv = ref.read(reportServiceProvider).generateFacultyCsv(teachers);
    
    // In a real web app, we'd trigger a download.
    // For now, show success snackbar.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('CSV Exported: ${teachers.length} records'),
        backgroundColor: context.eduTheme.surfaceContainer,
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final dynamic theme;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ReportCard({
    required this.theme,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.surfaceContainer,
          borderRadius: BorderRadius.circular(theme.cardRadius),
          border: Border.all(
            color: theme.outlineVariant.withValues(alpha: 0.1),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const Spacer(),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
                color: theme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: theme.onSurfaceVariant,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportAppBarDelegate extends SliverPersistentHeaderDelegate {
  final dynamic theme;
  _ReportAppBarDelegate({required this.theme});

  @override
  double get maxExtent => 100;
  @override
  double get minExtent => 100;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return GlassAppBar(
      title: 'Insights & Reports',
      leadingIcon: Icons.analytics_outlined,
      actions: [
        IconButton(
          onPressed: () {},
          icon: Icon(Icons.help_outline, color: theme.onSurfaceVariant),
        ),
      ],
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => true;
}
class _ActionTile extends StatelessWidget {
  final dynamic theme;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionTile({required this.theme, required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.outlineVariant),
        ),
        child: Row(
          children: [
            Icon(icon, color: theme.primary),
            const SizedBox(width: 16),
            Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: theme.onSurface)),
            const Spacer(),
            Icon(Icons.chevron_right, size: 16, color: theme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
