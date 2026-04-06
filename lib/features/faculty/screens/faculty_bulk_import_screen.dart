import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../shared/widgets/glass_app_bar.dart';
import '../../../shared/models/models.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../../../core/services/firestore_service.dart';

/// Guided CSV importer for bulk faculty data. 
/// Maintains the "Stitch" glassmorphic UI language.
class FacultyBulkImportScreen extends ConsumerStatefulWidget {
  const FacultyBulkImportScreen({super.key});

  @override
  ConsumerState<FacultyBulkImportScreen> createState() => _FacultyBulkImportScreenState();
}

class _FacultyBulkImportScreenState extends ConsumerState<FacultyBulkImportScreen> {
  int _currentStep = 0;
  List<List<dynamic>>? _csvData;
  List<String> _headers = [];
  Map<String, String?> _mappings = {
    'name': null,
    'email': null,
    'department': null,
  };
  @override
  Widget build(BuildContext context) {
    final theme = context.eduTheme;

    return Scaffold(
      backgroundColor: theme.background,
      body: Column(
        children: [
          GlassAppBar(
            title: 'Bulk Import',
            leadingIcon: Icons.upload_file,
          ),
          
          // Stepper Indicator
          _StepIndicator(theme: theme, current: _currentStep),
          
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _buildCurrentStepView(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStepView() {
    switch (_currentStep) {
      case 0: return _buildUploadStep();
      case 1: return _buildMappingStep();
      case 2: return _buildPreviewStep();
      default: return const SizedBox();
    }
  }

  Widget _buildUploadStep() {
    final theme = context.eduTheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: _pickFile,
            child: Container(
              margin: const EdgeInsets.all(32),
              padding: const EdgeInsets.all(48),
              decoration: BoxDecoration(
                color: theme.surfaceContainer,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: theme.primary.withValues(alpha: 0.3),
                  width: 2,
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                children: [
                  Icon(Icons.add_to_drive, size: 48, color: theme.primary),
                  const SizedBox(height: 16),
                  Text(
                    'Select CSV File',
                    style: TextStyle(
                      fontSize: 18, 
                      fontWeight: FontWeight.w700, 
                      color: theme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ensure headers are on the first row',
                    style: TextStyle(fontSize: 12, color: theme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMappingStep() {
    if (_headers.isEmpty) return const Center(child: Text("Invalid CSV"));
    final theme = context.eduTheme;
    
    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        Text(
          'Map your CSV columns',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: theme.onSurface),
        ),
        const SizedBox(height: 24),
        ..._mappings.keys.map((target) => _MappingRow(
          theme: theme,
          label: target[0].toUpperCase() + target.substring(1),
          headers: _headers,
          selected: _mappings[target],
          onChanged: (val) => setState(() => _mappings[target] = val),
        )),
        const SizedBox(height: 32),
        _ActionButton(
          theme: theme,
          label: 'REVIEW DATA',
          onTap: () => setState(() => _currentStep = 2),
          enabled: _mappings.values.every((v) => v != null),
        ),
      ],
    );
  }

  Widget _buildPreviewStep() {
    final theme = context.eduTheme;
    final rowCount = (_csvData?.length ?? 1) - 1;

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(32),
            itemCount: (rowCount > 5 ? 5 : rowCount) + 1,
            itemBuilder: (ctx, idx) {
              if (idx == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Text(
                    'Confirm Import ($rowCount records)',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: theme.onSurface),
                  ),
                );
              }
              final row = _csvData![idx];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: theme.primary.withValues(alpha: 0.15),
                      child: Text(row[_headers.indexOf(_mappings['name']!)].toString()[0], 
                        style: TextStyle(color: theme.primary)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(row[_headers.indexOf(_mappings['name']!)].toString(), 
                            style: TextStyle(fontWeight: FontWeight.w600, color: theme.onSurface)),
                          Text(row[_headers.indexOf(_mappings['email']!)].toString(), 
                            style: TextStyle(fontSize: 12, color: theme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(32),
          child: _ActionButton(
            theme: theme,
            label: 'FINALIZE IMPORT',
            onTap: _performImport,
            isPrimary: true,
          ),
        ),
      ],
    );
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
      withData: true,
    );

    if (result != null) {
      final bytes = result.files.first.bytes!;
      final csvString = utf8.decode(bytes);
      final data = const CsvToListConverter().convert(csvString);
      
      if (data.isNotEmpty) {
        setState(() {
          _csvData = data;
          _headers = data[0].map((e) => e.toString()).toList();
          _currentStep = 1;

          // Auto-mapping logic
          for (var target in _mappings.keys) {
            for (var header in _headers) {
              if (header.toLowerCase().contains(target.toLowerCase())) {
                _mappings[target] = header;
              }
            }
          }
        });
      }
    }
  }

  Future<void> _performImport() async {
    final schoolId = ref.read(currentSchoolIdProvider);
    if (schoolId == null || _csvData == null) return;

    // Show loading logic...
    for (var i = 1; i < _csvData!.length; i++) {
      final row = _csvData![i];
      final teacher = Teacher(
        id: '', // Generated by Firestore
        schoolId: schoolId,
        name: row[_headers.indexOf(_mappings['name']!)].toString(),
        email: row[_headers.indexOf(_mappings['email']!)].toString(),
        subjects: [], // Default empty for bulk import
        department: _mappings['department'] != null 
          ? row[_headers.indexOf(_mappings['department']!)].toString() 
          : 'General',
        status: 'active',
      );
      await ref.read(firestoreServiceProvider).addTeacher(schoolId, teacher);
    }
    
    if (mounted) Navigator.of(context).pop();
  }
}

class _MappingRow extends StatelessWidget {
  final dynamic theme;
  final String label;
  final List<String> headers;
  final String? selected;
  final Function(String?) onChanged;

  const _MappingRow({
    required this.theme,
    required this.label,
    required this.headers,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, 
            letterSpacing: 2, color: theme.onSurfaceVariant)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: theme.surfaceContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selected,
                isExpanded: true,
                dropdownColor: theme.surfaceContainer,
                hint: Text('Select Column', style: TextStyle(color: theme.onSurfaceVariant)),
                items: headers.map((h) => DropdownMenuItem(
                  value: h, 
                  child: Text(h, style: TextStyle(color: theme.onSurface))
                )).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final dynamic theme;
  final int current;
  const _StepIndicator({required this.theme, required this.current});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (index) => Container(
          width: 64,
          height: 4,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: index <= current ? theme.primary : theme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(99),
          ),
        )),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final dynamic theme;
  final String label;
  final VoidCallback onTap;
  final bool enabled;
  final bool isPrimary;

  const _ActionButton({required this.theme, required this.label, required this.onTap, this.enabled = true, this.isPrimary = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: isPrimary ? theme.accentGradient : null,
          color: isPrimary ? null : (enabled ? theme.surfaceContainer : theme.surfaceContainer.withValues(alpha: 0.5)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Text(label, style: TextStyle(color: isPrimary ? theme.onPrimary : (enabled ? theme.primary : theme.onSurfaceVariant), 
            fontWeight: FontWeight.w800, letterSpacing: 2)),
        ),
      ),
    );
  }
}
