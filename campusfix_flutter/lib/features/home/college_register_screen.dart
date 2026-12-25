// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:campusfix_client/campusfix_client.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../data/auth_gateway.dart';
import '../auth/role_landing_screen.dart';

/// Public 2-step College Onboarding page (`/college/register`) allowing an
/// institution to verify its official administrator email via OTP, provision an
/// isolated CampusFix tenant workspace (`/c/<slug>`), and launch into Admin.
class CollegeRegisterScreen extends StatefulWidget {
  const CollegeRegisterScreen({
    super.key,
    required this.authGateway,
    required this.onCollegeProvisioned,
    required this.onOpenCollegesDirectory,
    required this.onBackToHome,
  });

  final CampusAuthGateway authGateway;
  final Future<void> Function() onCollegeProvisioned;
  final VoidCallback onOpenCollegesDirectory;
  final VoidCallback onBackToHome;

  @override
  State<CollegeRegisterScreen> createState() => _CollegeRegisterScreenState();
}

class _CollegeRegisterScreenState extends State<CollegeRegisterScreen> {
  final _detailsFormKey = GlobalKey<FormState>();
  final _codeFormKey = GlobalKey<FormState>();

  final _collegeNameController = TextEditingController();
  final _slugController = TextEditingController();
  final _domainsController = TextEditingController();
  final _buildingsController = TextEditingController();
  final _adminNameController = TextEditingController();
  final _adminEmailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _codeController = TextEditingController();

  bool _slugEditedManually = false;
  bool _requireDomainMatch = true;
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  UuidValue? _accountRequestId;
  String? _errorMessage;
  String? _infoMessage;

  @override
  void dispose() {
    _collegeNameController.dispose();
    _slugController.dispose();
    _domainsController.dispose();
    _buildingsController.dispose();
    _adminNameController.dispose();
    _adminEmailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _onCollegeNameChanged(String value) {
    if (_slugEditedManually) return;
    final suggested = value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    _slugController.text = suggested.length > 36
        ? suggested.substring(0, 36)
        : suggested;
  }

  void _onEmailChanged(String value) {
    if (_domainsController.text.trim().isNotEmpty) return;
    final trimmed = value.trim().toLowerCase();
    final at = trimmed.lastIndexOf('@');
    if (at > 0 && at < trimmed.length - 1) {
      final domain = trimmed.substring(at + 1);
      if (domain.contains('.') &&
          !{'gmail.com', 'outlook.com', 'yahoo.com'}.contains(domain)) {
        _domainsController.text = domain;
      }
    }
  }

  List<String> _parseBuildings() {
    return _buildingsController.text
        .split(RegExp(r'[,;\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  Future<void> _startOnboarding() async {
    if (_isSubmitting || !_detailsFormKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      final email = _adminEmailController.text.trim();
      final requestId = await widget.authGateway.startCollegeOnboarding(
        email: email,
        collegeName: _collegeNameController.text.trim(),
        slug: _slugController.text.trim().toLowerCase(),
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
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _verifyAndCreateCollege() async {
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
      await widget.authGateway.finishCollegeRegistration(
        registrationToken: token,
        password: _passwordController.text,
        fullName: _adminNameController.text.trim(),
        collegeName: _collegeNameController.text.trim(),
        slug: _slugController.text.trim().toLowerCase(),
        allowedEmailDomains: _domainsController.text.trim(),
        requireDomainMatch: _requireDomainMatch,
        buildings: _parseBuildings(),
      );
      if (!mounted) return;
      await widget.onCollegeProvisioned();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = widget.authGateway.friendlyAuthError(error);
      });
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final awaitingCode = _accountRequestId != null;

    return buildAuthScaffold(
      context: context,
      title: 'Register College',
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
                    ? 'Verify institutional admin email'
                    : 'Register your college for CampusFix',
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                awaitingCode
                    ? 'Enter the verification code sent to ${_adminEmailController.text.trim()} to activate /c/${_slugController.text.trim().toLowerCase()}.'
                    : 'Launch an isolated campus issue portal with departments, SLA tracking, and student email verification.',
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
                      TextFormField(
                        key: const ValueKey('college-reg-name'),
                        controller: _collegeNameController,
                        enabled: !_isSubmitting,
                        onChanged: _onCollegeNameChanged,
                        decoration: const InputDecoration(
                          labelText: 'College / University Name *',
                          hintText: 'e.g. MIT Engineering',
                          prefixIcon: Icon(Icons.school_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().length < 2) {
                            return 'Enter your college or university name.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        key: const ValueKey('college-reg-slug'),
                        controller: _slugController,
                        enabled: !_isSubmitting,
                        onChanged: (_) => _slugEditedManually = true,
                        decoration: const InputDecoration(
                          labelText: 'Campus Portal Slug *',
                          hintText: 'e.g. mit (creates /c/mit)',
                          prefixIcon: Icon(Icons.link_rounded),
                        ),
                        validator: (value) {
                          final clean = value?.trim().toLowerCase() ?? '';
                          if (!RegExp(
                            r'^[a-z0-9][a-z0-9-]{1,38}[a-z0-9]$',
                          ).hasMatch(clean)) {
                            return 'Use 3–40 lowercase letters, numbers, or hyphens.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        key: const ValueKey('college-reg-domains'),
                        controller: _domainsController,
                        enabled: !_isSubmitting,
                        decoration: const InputDecoration(
                          labelText: 'Allowed Student Email Domain(s)',
                          hintText: 'e.g. mit.edu, cs.mit.edu',
                          prefixIcon: Icon(Icons.domain_verification_outlined),
                        ),
                        validator: (value) {
                          if (_requireDomainMatch &&
                              (value == null || value.trim().isEmpty)) {
                            return 'Enter at least one domain or disable domain restriction.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Restrict student signup to college domain(s)',
                        ),
                        subtitle: const Text(
                          'Prevents personal emails from joining your college workspace.',
                        ),
                        value: _requireDomainMatch,
                        onChanged: _isSubmitting
                            ? null
                            : (v) => setState(() => _requireDomainMatch = v),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: _buildingsController,
                        enabled: !_isSubmitting,
                        decoration: const InputDecoration(
                          labelText: 'Campus Buildings (Optional)',
                          hintText: 'e.g. Main Block, Library, Hostel A',
                          prefixIcon: Icon(Icons.location_city_outlined),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        key: const ValueKey('college-reg-admin-name'),
                        controller: _adminNameController,
                        enabled: !_isSubmitting,
                        decoration: const InputDecoration(
                          labelText: 'Administrator Full Name *',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().length < 2) {
                            return 'Enter the administrator full name.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        key: const ValueKey('college-reg-admin-email'),
                        controller: _adminEmailController,
                        enabled: !_isSubmitting,
                        keyboardType: TextInputType.emailAddress,
                        onChanged: _onEmailChanged,
                        decoration: const InputDecoration(
                          labelText: 'Administrator Official Email *',
                          hintText: 'dean@college.edu',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: (value) {
                          final v = value?.trim() ?? '';
                          if (v.isEmpty ||
                              !v.contains('@') ||
                              !v.contains('.')) {
                            return 'Enter a valid email address.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        key: const ValueKey('college-reg-password'),
                        controller: _passwordController,
                        enabled: !_isSubmitting,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Administrator Password *',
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
                        key: const ValueKey('college-reg-confirm'),
                        controller: _confirmController,
                        enabled: !_isSubmitting,
                        obscureText: _obscurePassword,
                        onFieldSubmitted: (_) => _startOnboarding(),
                        decoration: const InputDecoration(
                          labelText: 'Confirm Password *',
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
                        key: const ValueKey('college-reg-submit'),
                        onPressed: _isSubmitting ? null : _startOnboarding,
                        icon: _isSubmitting
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: scheme.onPrimary,
                                ),
                              )
                            : const Icon(Icons.add_business_rounded, size: 18),
                        label: Text(
                          _isSubmitting
                              ? 'Sending verification code...'
                              : 'Register College Campus',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextButton.icon(
                        onPressed: widget.onOpenCollegesDirectory,
                        icon: const Icon(Icons.apartment_rounded, size: 18),
                        label: const Text('View Connected Colleges'),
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
                        key: const ValueKey('college-reg-code'),
                        controller: _codeController,
                        enabled: !_isSubmitting,
                        textCapitalization: TextCapitalization.characters,
                        inputFormatters: [
                          FilteringTextInputFormatter.deny(RegExp(r'\s')),
                        ],
                        onFieldSubmitted: (_) => _verifyAndCreateCollege(),
                        decoration: const InputDecoration(
                          labelText: 'Verification Code',
                          hintText: '8-character code',
                          prefixIcon: Icon(Icons.pin_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().length < 6) {
                            return 'Enter the verification code from your email.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FilledButton.icon(
                        key: const ValueKey('college-reg-verify'),
                        onPressed: _isSubmitting
                            ? null
                            : _verifyAndCreateCollege,
                        icon: _isSubmitting
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: scheme.onPrimary,
                                ),
                              )
                            : const Icon(Icons.check_circle_outline, size: 18),
                        label: Text(
                          _isSubmitting
                              ? 'Provisioning Campus...'
                              : 'Verify & Launch Campus Portal',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextButton(
                        onPressed: _isSubmitting
                            ? null
                            : () => setState(() {
                                _accountRequestId = null;
                                _codeController.clear();
                                _errorMessage = null;
                                _infoMessage = null;
                              }),
                        child: const Text('Change college details or email'),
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
