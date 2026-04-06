import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../shared/models/models.dart';
import '../providers/faculty_providers.dart';

/// Bottom sheet modal for adding or editing a faculty member.
class FacultyFormModal extends ConsumerStatefulWidget {
  final Teacher? existingTeacher;

  const FacultyFormModal({super.key, this.existingTeacher});

  @override
  ConsumerState<FacultyFormModal> createState() => _FacultyFormModalState();
}

class _FacultyFormModalState extends ConsumerState<FacultyFormModal> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _departmentController;
  late TextEditingController _subjectsController;
  late TextEditingController _maxLoadController;
  bool _isLoading = false;

  bool get _isEditing => widget.existingTeacher != null;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTeacher;
    _nameController = TextEditingController(text: t?.name ?? '');
    _emailController = TextEditingController(text: t?.email ?? '');
    _departmentController = TextEditingController(text: t?.department ?? '');
    _subjectsController = TextEditingController(
      text: t?.subjects.join(', ') ?? '',
    );
    _maxLoadController = TextEditingController(
      text: (t?.maxPeriodsPerWeek ?? 30).toString(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _departmentController.dispose();
    _subjectsController.dispose();
    _maxLoadController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final subjects = _subjectsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final notifier = ref.read(facultyNotifierProvider.notifier);

    if (_isEditing) {
      await notifier.updateTeacher(
        widget.existingTeacher!.copyWith(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          department: _departmentController.text.trim(),
          subjects: subjects,
          maxPeriodsPerWeek: int.tryParse(_maxLoadController.text) ?? 30,
        ),
      );
    } else {
      await notifier.addTeacher(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        department: _departmentController.text.trim(),
        subjects: subjects,
        maxPeriodsPerWeek: int.tryParse(_maxLoadController.text) ?? 30,
      );
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.eduTheme;

    return Container(
      decoration: BoxDecoration(
        color: theme.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          32,
          24,
          32,
          MediaQuery.of(context).viewInsets.bottom + 32,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.outlineVariant.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(9999),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Title
              Text(
                _isEditing ? 'Edit Faculty' : 'Add Faculty',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.04 * 24,
                  color: theme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _isEditing
                    ? 'Update the educator profile below.'
                    : 'Register a new educator in the system.',
                style: TextStyle(fontSize: 14, color: theme.onSurfaceVariant),
              ),
              const SizedBox(height: 32),

              _buildField(
                theme,
                'FULL NAME',
                'Dr. Julian Thorne',
                _nameController,
                Icons.person,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 20),
              _buildField(
                theme,
                'EMAIL',
                'faculty@school.edu',
                _emailController,
                Icons.email,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),
              _buildField(
                theme,
                'DEPARTMENT',
                'Physics',
                _departmentController,
                Icons.business,
              ),
              const SizedBox(height: 20),
              _buildField(
                theme,
                'SUBJECTS (comma separated)',
                'Physics, Advanced Mechanics, Lab',
                _subjectsController,
                Icons.subject,
                validator: (v) =>
                    v == null || v.isEmpty ? 'At least one subject' : null,
              ),
              const SizedBox(height: 20),
              _buildField(
                theme,
                'MAX PERIODS / WEEK',
                '30',
                _maxLoadController,
                Icons.schedule,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 32),

              // Action buttons
              Row(
                children: [
                  // Cancel
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: theme.surfaceContainer,
                          borderRadius: BorderRadius.circular(theme.cardRadius),
                        ),
                        child: Center(
                          child: Text(
                            'CANCEL',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2.0,
                              color: theme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Save
                  Expanded(
                    flex: 2,
                    child: GestureDetector(
                      onTap: _isLoading ? null : _save,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          gradient: theme.accentGradient,
                          borderRadius: BorderRadius.circular(theme.cardRadius),
                        ),
                        child: Center(
                          child: _isLoading
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: theme.onPrimary,
                                  ),
                                )
                              : Text(
                                  _isEditing ? 'UPDATE' : 'ADD FACULTY',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 2.0,
                                    color: theme.onPrimary,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Delete button (edit mode only)
              if (_isEditing) ...[
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: theme.surfaceContainer,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(theme.cardRadius),
                        ),
                        title: Text(
                          'Remove Faculty',
                          style: TextStyle(color: theme.onSurface),
                        ),
                        content: Text(
                          'Are you sure you want to remove ${widget.existingTeacher!.name}? This action cannot be undone.',
                          style: TextStyle(color: theme.onSurfaceVariant),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: Text(
                              'Cancel',
                              style: TextStyle(color: theme.onSurfaceVariant),
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: Text(
                              'Remove',
                              style: TextStyle(color: theme.error),
                            ),
                          ),
                        ],
                      ),
                    );

                    if (confirmed == true && mounted) {
                      await ref
                          .read(facultyNotifierProvider.notifier)
                          .deleteTeacher(widget.existingTeacher!.id);
                      if (mounted) Navigator.of(context).pop();
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: theme.errorContainer.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(theme.cardRadius),
                    ),
                    child: Center(
                      child: Text(
                        'REMOVE FACULTY',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2.0,
                          color: theme.error,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    dynamic theme,
    String label,
    String hint,
    TextEditingController controller,
    IconData icon, {
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.0,
            color: theme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: TextStyle(color: theme.onSurface),
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: theme.onSurfaceVariant.withValues(alpha: 0.4),
            ),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 16, right: 12),
              child: Icon(icon, size: 20, color: theme.primary),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
          ),
        ),
      ],
    );
  }
}
