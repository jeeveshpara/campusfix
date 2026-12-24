// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/brand_widgets.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';
import 'role_landing_screen.dart';

/// Login UI screen aligned with the planned M3 `serverpod_auth_idp` flow.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.initialRole = AppRole.student,
    required this.onContinuePreview,
  });

  final AppRole initialRole;
  final ValueChanged<AppRole> onContinuePreview;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late AppRole _selectedRole;
  bool _obscurePassword = true;
  bool _rememberMe = true;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handlePreviewSignIn() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Preview mode: serverpod_auth_idp email/password auth will be connected in Milestone 3.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return buildAuthScaffold(
      context: context,
      title: 'Sign In',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: CampusFixLogo(iconSize: 40)),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Welcome back',
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Sign in to manage and track campus issues.',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                const DependencyNoticeBanner(
                  message:
                      'UI Preview Only — Authentication is not active yet. '
                      'serverpod_auth_idp will be wired in Milestone 3.',
                ),
                const SizedBox(height: AppSpacing.lg),
                SegmentedButton<AppRole>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: AppRole.student,
                      icon: Icon(Icons.school_outlined, size: 16),
                      label: Text('Student'),
                    ),
                    ButtonSegment(
                      value: AppRole.admin,
                      icon: Icon(Icons.admin_panel_settings_outlined, size: 16),
                      label: Text('Admin'),
                    ),
                  ],
                  selected: {_selectedRole},
                  onSelectionChanged: (s) =>
                      setState(() => _selectedRole = s.first),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Campus email',
                    hintText: 'name@university.edu',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    final v = value?.trim() ?? '';
                    if (v.isEmpty) return 'Please enter your campus email.';
                    if (!v.contains('@') || !v.contains('.')) {
                      return 'Please enter a valid email address.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword
                          ? 'Show password'
                          : 'Hide password',
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password.';
                    }
                    if (value.length < 8) {
                      return 'Password must be at least 8 characters.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Checkbox(
                      value: _rememberMe,
                      onChanged: (v) =>
                          setState(() => _rememberMe = v ?? false),
                    ),
                    const Expanded(child: Text('Remember me')),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ForgotPasswordScreen(),
                        ),
                      ),
                      child: const Text('Forgot password?'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                FilledButton.icon(
                  onPressed: _handlePreviewSignIn,
                  icon: const Icon(Icons.lock_clock_outlined, size: 18),
                  label: const Text('Sign In (Enabled in M3)'),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: () => widget.onContinuePreview(_selectedRole),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: Text(
                    'Continue to ${_selectedRole == AppRole.admin ? 'Admin' : 'Student'} Workspace',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'New to CampusFix?',
                      style: theme.textTheme.bodyMedium,
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => RegisterScreen(
                            onContinuePreview: () =>
                                widget.onContinuePreview(AppRole.student),
                          ),
                        ),
                      ),
                      child: const Text('Create account'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
