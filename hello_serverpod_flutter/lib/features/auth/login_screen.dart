// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../data/auth_gateway.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';
import 'role_landing_screen.dart';

/// Email/password sign-in screen wired to Serverpod `emailIdp.login` and
/// persistent JWT session management.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.authGateway,
    required this.onAuthenticated,
    this.initialRole = AppRole.student,
  });

  final AppRole initialRole;
  final CampusAuthGateway authGateway;
  final Future<void> Function(AppRole requestedRole) onAuthenticated;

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
  bool _isSubmitting = false;
  String? _errorMessage;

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

  Future<void> _handleSignIn() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await widget.authGateway.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        rememberMe: _rememberMe,
      );
      if (!mounted) return;
      await widget.onAuthenticated(_selectedRole);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = widget.authGateway.friendlyAuthError(error);
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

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
                  onSelectionChanged: _isSubmitting
                      ? null
                      : (s) => setState(() => _selectedRole = s.first),
                ),
                if (_selectedRole == AppRole.admin) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Administrator views unlock only for accounts verified with '
                    'server-side ADMIN privileges.',
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
                if (_errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: scheme.errorContainer,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          color: scheme.onErrorContainer,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _emailController,
                  enabled: !_isSubmitting,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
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
                  enabled: !_isSubmitting,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onFieldSubmitted: (_) => _handleSignIn(),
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
                      onChanged: _isSubmitting
                          ? null
                          : (v) => setState(() => _rememberMe = v ?? true),
                    ),
                    const Expanded(child: Text('Remember me')),
                    TextButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ForgotPasswordScreen(
                                  authGateway: widget.authGateway,
                                ),
                              ),
                            ),
                      child: const Text('Forgot password?'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: _isSubmitting ? null : _handleSignIn,
                  icon: _isSubmitting
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: scheme.onPrimary,
                          ),
                        )
                      : const Icon(Icons.login_rounded, size: 18),
                  label: Text(_isSubmitting ? 'Signing in...' : 'Sign In'),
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
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pushReplacement(
                              MaterialPageRoute<void>(
                                builder: (_) => RegisterScreen(
                                  authGateway: widget.authGateway,
                                  onAuthenticated: () =>
                                      widget.onAuthenticated(AppRole.student),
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
