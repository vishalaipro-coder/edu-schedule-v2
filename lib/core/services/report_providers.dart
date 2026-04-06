import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/report_service.dart';

/// Provider for the ReportService.
final reportServiceProvider = Provider<ReportService>((ref) {
  return ReportService();
});
