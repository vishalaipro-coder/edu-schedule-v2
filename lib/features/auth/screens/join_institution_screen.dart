import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/services/auth_service.dart';
import '../../../app_router.dart';

/// Join Institution screen — teacher/staff registration.
class JoinInstitutionScreen extends ConsumerStatefulWidget {
  final String? initialCode;
  const JoinInstitutionScreen({super.key, this.initialCode});

  @override
  ConsumerState<JoinInstitutionScreen> createState() =>
      _JoinInstitutionScreenState();
}

class _JoinInstitutionScreenState extends ConsumerState<JoinInstitutionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();

  // Join fields
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _joinCodeController = TextEditingController();

  // Login fields
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();

  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    if (widget.initialCode != null) {
      _joinCodeController.text = widget.initialCode!;
      _tabController.index = 1; // Switch to JOIN tab
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _joinCodeController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    super.dispose();
  }

  Future<void> _joinInstitution() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final user = await ref
          .read(authServiceProvider)
          .registerTeacher(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
            name: _nameController.text.trim(),
            joinCode: _joinCodeController.text.trim(),
          );

      if (mounted) {
        if (user.status == 'pending_approval') {
          _showPendingDialog();
        } else {
          context.go(AppRoutes.dashboard);
        }
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _login() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final user = await ref
          .read(authServiceProvider)
          .signIn(
            email: _loginEmailController.text.trim(),
            password: _loginPasswordController.text.trim(),
          );

      if (mounted) {
        if (user.status == 'pending_approval') {
          _showPendingDialog();
        } else if (user.status == 'blocked') {
          setState(
            () => _error =
                'Your account has been blocked. Contact your administrator.',
          );
        } else {
          context.go(AppRoutes.dashboard);
        }
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showPendingDialog() {
    final theme = context.eduTheme;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(theme.cardRadius),
        ),
        title: Text(
          'Awaiting Approval',
          style: TextStyle(color: theme.onSurface, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Your registration has been submitted. An administrator will approve your access shortly.',
          style: TextStyle(color: theme.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(authServiceProvider).signOut();
              context.go(AppRoutes.welcome);
            },
            child: Text('OK', style: TextStyle(color: theme.primary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.eduTheme;

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  Text(
                    'Enter Your\nDomain.',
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
                    'Use your credentials or invitation code.',
                    style: TextStyle(
                      fontSize: 14,
                      color: theme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            // Tab bar
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: theme.surfaceContainer,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: theme.surfaceBright,
                  borderRadius: BorderRadius.circular(9999),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: theme.onSurface,
                unselectedLabelColor: theme.onSurfaceVariant,
                labelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
                tabs: const [
                  Tab(text: 'SIGN IN'),
                  Tab(text: 'JOIN NEW'),
                ],
              ),
            ),

            // Tab content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // ─── SIGN IN tab ───
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        _buildField(
                          theme: theme,
                          label: 'EMAIL',
                          hint: 'your@email.com',
                          controller: _loginEmailController,
                          icon: Icons.email,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 20),
                        _buildField(
                          theme: theme,
                          label: 'PASSWORD',
                          hint: '••••••••',
                          controller: _loginPasswordController,
                          icon: Icons.lock,
                          isPassword: true,
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 16),
                          _errorBanner(theme),
                        ],
                        const SizedBox(height: 32),
                        _submitButton(theme, 'SIGN IN', _login),
                      ],
                    ),
                  ),

                  // ─── JOIN tab ───
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          _buildField(
                            theme: theme,
                            label: 'INSTITUTION CODE',
                            hint: '123456',
                            controller: _joinCodeController,
                            icon: Icons.vpn_key,
                            keyboardType: TextInputType.number,
                            validator: (v) => v == null || v.length != 6
                                ? '6-digit code required'
                                : null,
                          ),
                          const SizedBox(height: 20),
                          _buildField(
                            theme: theme,
                            label: 'YOUR NAME',
                            hint: 'Prof. Elena Vance',
                            controller: _nameController,
                            icon: Icons.person,
                            validator: (v) =>
                                v == null || v.isEmpty ? 'Required' : null,
                          ),
                          const SizedBox(height: 20),
                          _buildField(
                            theme: theme,
                            label: 'EMAIL',
                            hint: 'faculty@school.edu',
                            controller: _emailController,
                            icon: Icons.email,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) => v == null || !v.contains('@')
                                ? 'Invalid email'
                                : null,
                          ),
                          const SizedBox(height: 20),
                          _buildField(
                            theme: theme,
                            label: 'PASSWORD',
                            hint: '••••••••',
                            controller: _passwordController,
                            icon: Icons.lock,
                            isPassword: true,
                            validator: (v) => v == null || v.length < 6
                                ? 'Min 6 chars'
                                : null,
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 16),
                            _errorBanner(theme),
                          ],
                          const SizedBox(height: 32),
                          _submitButton(
                            theme,
                            'JOIN INSTITUTION',
                            _joinInstitution,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorBanner(dynamic theme) {
    return Container(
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
              style: TextStyle(color: theme.error, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _submitButton(dynamic theme, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: _isLoading ? null : onTap,
      child: Container(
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
              : Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.0,
                    color: theme.onPrimary,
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
