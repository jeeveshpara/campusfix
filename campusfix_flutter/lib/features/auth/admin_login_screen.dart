// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/design_tokens.dart';
import '../../data/auth_gateway.dart';
import 'forgot_password_screen.dart';
import 'login_screen.dart';
import 'role_landing_screen.dart';

/// Dedicated administrator authentication page separated from the student
/// sign-in flow. Verifies server-side `ADMIN` authorization immediately after
/// login and revokes non-admin sessions before granting access.
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({
    super.key,
    required this.authGateway,
    required this.onAdminAuthenticated,
    this.onSwitchToStudentLogin,
    this.onBackToHome,
  });

  final CampusAuthGateway authGateway;
  final Future<void> Function() onAdminAuthenticated;
  final VoidCallback? onSwitchToStudentLogin;
  final VoidCallback? onBackToHome;

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleAdminSignIn() async {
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

      final isAdmin = await widget.authGateway.verifyIsAdmin();
      if (!isAdmin) {
        try {
          await widget.authGateway.logout();
        } catch (_) {}
        if (!mounted) return;
        setState(() {
          _errorMessage =
              'Access denied: this account does not have administrator / operations '
              'privileges. Please use the Student Sign In page.';
        });
        return;
      }

      if (!mounted) return;
      await widget.onAdminAuthenticated();
    } catch (error) {
      if (widget.authGateway.isAuthenticated) {
        try {
          await widget.authGateway.logout();
        } catch (_) {}
      }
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

  void _openStudentLogin() {
    final custom = widget.onSwitchToStudentLogin;
    if (custom != null) {
      custom();
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return buildAuthScaffold(
      context: context,
      title: 'Administrator Portal',
      onBackToHome: widget.onBackToHome,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.admin_panel_settings_rounded,
                      size: 30,
                      color: scheme.secondary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Administrator Sign In',
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Restricted to authorized campus operations staff.',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        size: 18,
                        color: scheme.secondary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          'Server-verified ADMIN authorization is checked on every sign-in. Student accounts are blocked here.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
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
                          Icons.gpp_bad_outlined,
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
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  controller: _emailController,
                  enabled: !_isSubmitting,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(
                    labelText: 'Administrator email',
                    hintText: 'admin@university.edu',
                    prefixIcon: Icon(Icons.alternate_email_rounded),
                  ),
                  validator: (value) {
                    final v = value?.trim() ?? '';
                    if (v.isEmpty) {
                      return 'Please enter your administrator email.';
                    }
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
                  onFieldSubmitted: (_) => _handleAdminSignIn(),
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
                          : (v) => setState(() => _rememberMe = v ?? false),
                    ),
                    const Expanded(child: Text('Keep admin signed in')),
                    TextButton(
                      onPressed: _isSubmitting
                          ? null
                          : () {
                              SystemNavigator.routeInformationUpdated(
                                uri: Uri(path: '/forgot-password'),
                              );
                              Navigator.of(context)
                                  .push(
                                    MaterialPageRoute<void>(
                                      settings: const RouteSettings(
                                        name: '/forgot-password',
                                      ),
                                      builder: (_) => ForgotPasswordScreen(
                                        authGateway: widget.authGateway,
                                      ),
                                    ),
                                  )
                                  .then((_) {
                                    if (mounted) {
                                      SystemNavigator.routeInformationUpdated(
                                        uri: Uri(path: '/admin'),
                                        replace: true,
                                      );
                                    }
                                  });
                            },
                      child: const Text('Forgot password?'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.secondary,
                    foregroundColor: scheme.onSecondary,
                  ),
                  onPressed: _isSubmitting ? null : _handleAdminSignIn,
                  icon: _isSubmitting
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: scheme.onSecondary,
                          ),
                        )
                      : const Icon(Icons.shield_outlined, size: 18),
                  label: Text(
                    _isSubmitting
                        ? 'Verifying admin access...'
                        : 'Sign In to Admin Portal',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextButton.icon(
                  onPressed: _isSubmitting ? null : _openStudentLogin,
                  icon: const Icon(Icons.school_outlined, size: 18),
                  label: const Text('Not an administrator? Student Sign In'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Convenience helper used when replacing [AdminLoginScreen] with [LoginScreen].
MaterialPageRoute<void> buildStudentLoginRoute({
  required CampusAuthGateway authGateway,
  required Future<void> Function() onStudentAuthenticated,
  RouteSettings? settings,
}) {
  return MaterialPageRoute<void>(
    settings: settings,
    builder: (_) => LoginScreen(
      authGateway: authGateway,
      onAuthenticated: (_) => onStudentAuthenticated(),
    ),
  );
}
