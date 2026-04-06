import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/services/auth_service.dart';
import '../../../app_router.dart';
import 'schedule_config_screen.dart';

/// Create Institution screen — Step 1: Basic info, then Step 2: Schedule config.
class CreateInstitutionScreen extends ConsumerStatefulWidget {
  const CreateInstitutionScreen({super.key});

  @override
  ConsumerState<CreateInstitutionScreen> createState() =>
      _CreateInstitutionScreenState();
}

class _CreateInstitutionScreenState
    extends ConsumerState<CreateInstitutionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _schoolNameController = TextEditingController();
  final _adminNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _schoolNameController.dispose();
    _adminNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Step 1 validated → navigate to schedule config
  Future<void> _goToScheduleConfig() async {
    if (!_formKey.currentState!.validate()) return;

    // Push the schedule config screen and wait for result
    final result = await Navigator.of(context).push<ScheduleResult>(
      MaterialPageRoute(
        builder: (_) => ScheduleConfigScreen(
          schoolName: _schoolNameController.text.trim(),
          adminName: _adminNameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        ),
      ),
    );

    if (result != null) {
      _createInstitution(result);
    }
  }

  /// Final submission with schedule config.
  Future<void> _createInstitution(ScheduleResult schedule) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Register admin with custom schedule config
      final authService = ref.read(authServiceProvider);
      await authService.registerAdminWithConfig(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        name: _adminNameController.text.trim(),
        schoolName: _schoolNameController.text.trim(),
        periods: schedule.periods,
        daysOfWeek: schedule.daysOfWeek,
        maxPeriodsPerDay: schedule.maxPeriodsPerDay,
      );

      if (mounted) context.go(AppRoutes.dashboard);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.eduTheme;

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back button
                GestureDetector(
                  onTap: () => context.go(AppRoutes.welcome),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: theme.surfaceContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_back,
                      color: theme.onSurface,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Step indicator
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: theme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Text(
                        'STEP 1 OF 2',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.0,
                          color: theme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Headline
                Text(
                  'Establish Your\nAcademic Domain.',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    letterSpacing: -0.04 * 36,
                    color: theme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Register your institution. Next, you\'ll configure your academic schedule.',
                  style: TextStyle(
                    fontSize: 14,
                    color: theme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 40),

                // Form fields
                _buildField(
                  theme: theme,
                  label: 'INSTITUTION NAME',
                  hint: 'Delhi Public School, Sector 45',
                  controller: _schoolNameController,
                  icon: Icons.account_balance,
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 20),
                _buildField(
                  theme: theme,
                  label: 'ADMINISTRATOR NAME',
                  hint: 'Dr. Alistair Thorne',
                  controller: _adminNameController,
                  icon: Icons.person,
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 20),
                _buildField(
                  theme: theme,
                  label: 'EMAIL ADDRESS',
                  hint: 'admin@school.edu',
                  controller: _emailController,
                  icon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    if (!v.contains('@')) return 'Invalid email';
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                _buildField(
                  theme: theme,
                  label: 'PASSWORD',
                  hint: '••••••••',
                  controller: _passwordController,
                  icon: Icons.lock,
                  isPassword: true,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    if (v.length < 6) return 'Minimum 6 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                // Error
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.errorContainer.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(theme.cardRadius),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error, color: theme.error, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _error!,
                              style: TextStyle(
                                color: theme.error,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Submit CTA — goes to schedule config
                GestureDetector(
                  onTap: _isLoading ? null : _goToScheduleConfig,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 18),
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
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'CONFIGURE SCHEDULE',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 2.0,
                                    color: theme.onPrimary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.arrow_forward,
                                  size: 16,
                                  color: theme.onPrimary,
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required dynamic theme,
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType? keyboardType,
    bool isPassword = false,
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
          obscureText: isPassword,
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
