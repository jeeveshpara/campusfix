// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:campusfix_client/campusfix_client.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../data/auth_gateway.dart';
import 'login_screen.dart';
import 'role_landing_screen.dart';

/// Multi-step email/password account registration screen wired to Serverpod
/// `emailIdp` (`startRegistration` -> `verifyRegistrationCode` ->
/// `finishRegistration` + `userProfile.updateFullName`).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.authGateway,
    required this.onAuthenticated,
    this.onSwitchToSignIn,
    this.onBackToHome,
    this.initialCampusSlug,
  });

  final CampusAuthGateway authGateway;
  final Future<void> Function() onAuthenticated;
  final VoidCallback? onSwitchToSignIn;
  final VoidCallback? onBackToHome;
  final String? initialCampusSlug;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _detailsFormKey = GlobalKey<FormState>();
  final _codeFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _codeController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  UuidValue? _accountRequestId;
  String? _errorMessage;
  String? _infoMessage;
  List<TenantPublicConfig> _campuses = const [];
  TenantPublicConfig? _selectedCampus;

  @override
  void initState() {
    super.initState();
    _loadCampuses();
  }

  @override
  void didUpdateWidget(covariant RegisterScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialCampusSlug != widget.initialCampusSlug &&
        _campuses.isNotEmpty) {
      final preferredSlug = widget.initialCampusSlug?.trim().toLowerCase();
      final matched = preferredSlug != null && preferredSlug.isNotEmpty
          ? _campuses
                .where((c) => c.slug.toLowerCase() == preferredSlug)
                .firstOrNull
          : _campuses.first;
      if (matched != null && matched.slug != _selectedCampus?.slug) {
        setState(() => _selectedCampus = matched);
      }
    }
  }

  Future<void> _loadCampuses() async {
    try {
      final list = await widget.authGateway.listActiveCampuses();
      if (!mounted || list.isEmpty) return;
      final preferredSlug = widget.initialCampusSlug?.trim().toLowerCase();
      final matched = preferredSlug != null && preferredSlug.isNotEmpty
          ? list.where((c) => c.slug.toLowerCase() == preferredSlug).firstOrNull
          : list.first;
      setState(() {
        _campuses = list;
        _selectedCampus = matched ?? list.first;
      });
    } catch (_) {
      // Offline / test fallback: standard email registration still works cleanly.
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _startRegistration() async {
    if (_isSubmitting || !_detailsFormKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      final email = _emailController.text.trim();
      final requestId = await widget.authGateway.startRegistration(
        email: email,
        campusSlug: _selectedCampus?.slug ?? widget.initialCampusSlug,
      );
      if (!mounted) return;
      setState(() {
        _accountRequestId = requestId;
        _infoMessage =
            'Verification code sent to $email. Check your inbox (or server logs in dev mode).';
      });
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

  Future<void> _verifyAndComplete() async {
    final requestId = _accountRequestId;
    if (requestId == null ||
        _isSubmitting ||
        !_codeFormKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final token = await widget.authGateway.verifyRegistrationCode(
        accountRequestId: requestId,
        verificationCode: _codeController.text.trim(),
      );
      await widget.authGateway.finishRegistration(
        registrationToken: token,
        password: _passwordController.text,
        fullName: _nameController.text.trim(),
      );
      if (!mounted) return;
      await widget.onAuthenticated();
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

  Future<void> _resendCode() async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      final email = _emailController.text.trim();
      final requestId = await widget.authGateway.startRegistration(
        email: email,
        campusSlug: _selectedCampus?.slug ?? widget.initialCampusSlug,
      );
      if (!mounted) return;
      setState(() {
        _accountRequestId = requestId;
        _infoMessage = 'A new verification code has been requested for $email.';
      });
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
    final awaitingCode = _accountRequestId != null;

    return buildAuthScaffold(
      context: context,
      title: 'Create Account',
      onBackToHome: widget.onBackToHome,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: CampusFixLogo(iconSize: 40)),
              const SizedBox(height: AppSpacing.md),
              Text(
                awaitingCode
                    ? 'Verify your campus email'
                    : 'Create your CampusFix account',
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                awaitingCode
                    ? 'Enter the verification code sent to ${_emailController.text.trim()}.'
                    : 'Track your complaints and receive status updates in one place.',
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              if (_infoMessage != null) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.mark_email_read_outlined,
                        color: scheme.onSecondaryContainer,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          _infoMessage!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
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
              const SizedBox(height: AppSpacing.lg),
              if (!awaitingCode)
                Form(
                  key: _detailsFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_campuses.isNotEmpty) ...[
                        DropdownButtonFormField<String>(
                          key: ValueKey(
                            'register-campus-dropdown-${_selectedCampus?.slug}',
                          ),
                          initialValue: _selectedCampus?.slug,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Campus Workspace',
                            prefixIcon: Icon(Icons.apartment_rounded),
                          ),
                          items: [
                            for (final campus in _campuses)
                              DropdownMenuItem<String>(
                                value: campus.slug,
                                child: Text(
                                  campus.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: _isSubmitting
                              ? null
                              : (slug) {
                                  if (slug == null) return;
                                  setState(() {
                                    _selectedCampus = _campuses.firstWhere(
                                      (c) => c.slug == slug,
                                    );
                                  });
                                },
                        ),
                        if (_selectedCampus != null &&
                            _selectedCampus!.requireDomainMatch &&
                            _selectedCampus!
                                .allowedEmailDomains
                                .isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Requires campus email: ${_selectedCampus!.allowedEmailDomains.map((d) => '@$d').join(', ')}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                      ],
                      TextFormField(
                        controller: _nameController,
                        enabled: !_isSubmitting,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        decoration: const InputDecoration(
                          labelText: 'Full name',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().length < 2) {
                            return 'Please enter your full name.';
                          }
                          return null;
                        },
                      ),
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
                          if (v.isEmpty ||
                              !v.contains('@') ||
                              !v.contains('.')) {
                            return 'Please enter a valid campus email.';
                          }
                          final campus = _selectedCampus;
                          if (campus != null &&
                              campus.requireDomainMatch &&
                              campus.allowedEmailDomains.isNotEmpty) {
                            final domain = v
                                .substring(v.lastIndexOf('@') + 1)
                                .toLowerCase();
                            if (!campus.allowedEmailDomains.contains(domain)) {
                              return 'Use your ${campus.name} email (${campus.allowedEmailDomains.map((d) => '@$d').join(', ')}).';
                            }
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _passwordController,
                        enabled: !_isSubmitting,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.newPassword],
                        decoration: InputDecoration(
                          labelText: 'Password',
                          helperText:
                              'Minimum 8 characters, no leading or trailing spaces.',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.length < 8 ||
                              value.trim() != value) {
                            return 'Use at least 8 characters with no outer spaces.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _confirmController,
                        enabled: !_isSubmitting,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _startRegistration(),
                        decoration: const InputDecoration(
                          labelText: 'Confirm password',
                          prefixIcon: Icon(Icons.verified_user_outlined),
                        ),
                        validator: (value) {
                          if (value != _passwordController.text) {
                            return 'Passwords do not match.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FilledButton.icon(
                        onPressed: _isSubmitting ? null : _startRegistration,
                        icon: _isSubmitting
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: scheme.onPrimary,
                                ),
                              )
                            : const Icon(
                                Icons.person_add_alt_1_outlined,
                                size: 18,
                              ),
                        label: Text(
                          _isSubmitting
                              ? 'Sending verification code...'
                              : 'Create Account',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account?',
                            style: theme.textTheme.bodyMedium,
                          ),
                          TextButton(
                            onPressed: _isSubmitting
                                ? null
                                : () {
                                    final switchFn = widget.onSwitchToSignIn;
                                    if (switchFn != null) {
                                      switchFn();
                                      return;
                                    }
                                    SystemNavigator.routeInformationUpdated(
                                      uri: Uri(path: '/login'),
                                      replace: true,
                                    );
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute<void>(
                                        settings: const RouteSettings(
                                          name: '/login',
                                        ),
                                        builder: (_) => LoginScreen(
                                          authGateway: widget.authGateway,
                                          onAuthenticated: (_) =>
                                              widget.onAuthenticated(),
                                        ),
                                      ),
                                    );
                                  },
                            child: const Text('Sign In'),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              else
                Form(
                  key: _codeFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _codeController,
                        enabled: !_isSubmitting,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _verifyAndComplete(),
                        decoration: const InputDecoration(
                          labelText: 'Verification code',
                          hintText: 'Enter the code from your email',
                          prefixIcon: Icon(Icons.pin_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter the verification code.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FilledButton.icon(
                        onPressed: _isSubmitting ? null : _verifyAndComplete,
                        icon: _isSubmitting
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: scheme.onPrimary,
                                ),
                              )
                            : const Icon(
                                Icons.check_circle_outline_rounded,
                                size: 18,
                              ),
                        label: Text(
                          _isSubmitting
                              ? 'Verifying account...'
                              : 'Verify & Complete Sign Up',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: _isSubmitting ? null : _resendCode,
                            child: const Text('Resend code'),
                          ),
                          TextButton(
                            onPressed: _isSubmitting
                                ? null
                                : () => setState(() {
                                    _accountRequestId = null;
                                    _codeController.clear();
                                    _errorMessage = null;
                                    _infoMessage = null;
                                  }),
                            child: const Text('Change details'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
