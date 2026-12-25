// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/stat_card.dart';
import '../../state/campus_issue_controller.dart';

/// Shared Profile screen displaying authenticated user details, role, and
/// live workspace metrics, with profile rename and sign-out controls.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.controller,
    required this.onBackToLanding,
    this.onUpdateName,
    this.onLogout,
  });

  final CampusIssueController controller;
  final VoidCallback onBackToLanding;
  final Future<void> Function(String fullName)? onUpdateName;
  final Future<void> Function({bool allDevices})? onLogout;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isBusy = false;

  Future<void> _editName() async {
    final update = widget.onUpdateName;
    if (update == null || _isBusy) return;
    final current = widget.controller.currentProfile?.fullName ?? '';
    final nameController = TextEditingController(text: current);
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update display name'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: nameController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Full name',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
            validator: (value) {
              if (value == null || value.trim().length < 2) {
                return 'Please enter at least 2 characters.';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(context).pop(true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    final nextName = nameController.text.trim();
    nameController.dispose();
    if (confirmed != true || !mounted) return;

    setState(() => _isBusy = true);
    try {
      await update(nextName);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile name updated.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.controller.friendlyErrorMessage(
              error,
              fallback: 'Unable to update profile name.',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _signOut({bool allDevices = false}) async {
    final logout = widget.onLogout;
    if (logout == null) {
      widget.onBackToLanding();
      return;
    }
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      await logout(allDevices: allDevices);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final profile = widget.controller.currentProfile;
    final isAdmin = widget.controller.role == AppRole.admin;
    final isVerifiedAdmin = widget.controller.isVerifiedAdmin;
    final summary = widget.controller.summary;

    final displayName = (profile?.fullName?.trim().isNotEmpty ?? false)
        ? profile!.fullName!.trim()
        : (profile?.email?.trim().isNotEmpty ?? false)
        ? profile!.email!.trim()
        : (isAdmin ? 'Admin Workspace' : 'Guest Workspace');
    final emailLine = (profile?.email?.trim().isNotEmpty ?? false)
        ? profile!.email!.trim()
        : 'Not signed in';
    final roleLabel = profile != null
        ? 'Verified Role: ${profile.role == 'SUPER_ADMIN' ? 'SuperAdmin' : profile.role}'
        : (isAdmin ? 'Admin View (Unauthenticated)' : 'Guest Session');

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text('Profile', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Account identity, role verification, and workspace metrics.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 560;
                    final isTechnician = widget.controller.isTechnician;
                    final avatar = CircleAvatar(
                      radius: 34,
                      backgroundColor: isVerifiedAdmin
                          ? scheme.secondaryContainer
                          : isTechnician
                          ? scheme.tertiaryContainer
                          : scheme.primaryContainer,
                      child: Icon(
                        isVerifiedAdmin
                            ? Icons.admin_panel_settings_rounded
                            : isTechnician
                            ? Icons.engineering_rounded
                            : Icons.school_rounded,
                        size: 32,
                        color: isVerifiedAdmin
                            ? scheme.secondary
                            : isTechnician
                            ? scheme.tertiary
                            : scheme.primary,
                      ),
                    );
                    final info = Column(
                      crossAxisAlignment: isNarrow
                          ? CrossAxisAlignment.center
                          : CrossAxisAlignment.start,
                      children: [
                        Text(displayName, style: theme.textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(emailLine, style: theme.textTheme.bodyMedium),
                        if (profile != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Member since ${IssueConstants.formatTimestamp(profile.createdAt)}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          alignment: isNarrow
                              ? WrapAlignment.center
                              : WrapAlignment.start,
                          children: [
                            Chip(
                              avatar: Icon(
                                isVerifiedAdmin
                                    ? Icons.verified_user_outlined
                                    : isTechnician
                                    ? Icons.engineering_outlined
                                    : Icons.person_outline_rounded,
                                size: 16,
                              ),
                              label: Text(roleLabel),
                            ),
                            if (profile?.departmentName?.trim().isNotEmpty ??
                                false)
                              Chip(
                                avatar: const Icon(
                                  Icons.apartment_rounded,
                                  size: 16,
                                ),
                                label: Text(profile!.departmentName!.trim()),
                              ),
                            if (profile?.organizationSlug?.trim().isNotEmpty ??
                                false)
                              Chip(
                                avatar: const Icon(
                                  Icons.school_outlined,
                                  size: 16,
                                ),
                                label: Text(
                                  profile!.organizationName
                                              ?.trim()
                                              .isNotEmpty ??
                                          false
                                      ? '${profile.organizationName!} (/c/${profile.organizationSlug!})'
                                      : '/c/${profile.organizationSlug!}',
                                ),
                              ),
                            if (profile != null && widget.onUpdateName != null)
                              ActionChip(
                                avatar: const Icon(
                                  Icons.edit_outlined,
                                  size: 16,
                                ),
                                label: const Text('Edit Name'),
                                onPressed: _isBusy ? null : _editName,
                              ),
                          ],
                        ),
                      ],
                    );

                    final actions = Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: isNarrow
                          ? WrapAlignment.center
                          : WrapAlignment.end,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _isBusy ? null : () => _signOut(),
                          icon: const Icon(Icons.logout_rounded, size: 18),
                          label: Text(
                            profile != null ? 'Sign Out' : 'Back to Sign In',
                          ),
                        ),
                        if (profile != null && widget.onLogout != null)
                          TextButton(
                            onPressed: _isBusy
                                ? null
                                : () => _signOut(allDevices: true),
                            child: const Text('Sign out all devices'),
                          ),
                      ],
                    );

                    if (isNarrow) {
                      return Column(
                        children: [
                          avatar,
                          const SizedBox(height: AppSpacing.md),
                          info,
                          const SizedBox(height: AppSpacing.md),
                          actions,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        avatar,
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(child: info),
                        actions,
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Workspace Activity (Live PostgreSQL Data)',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 680 ? 3 : 1;
                const spacing = 12.0;
                final width =
                    (constraints.maxWidth - (columns - 1) * spacing) / columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    SizedBox(
                      width: width,
                      child: StatCard(
                        label: 'Complaints Loaded',
                        value: '${summary.total}',
                        icon: Icons.assignment_outlined,
                        accentColor: scheme.primary,
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: StatCard(
                        label: 'Pending / Active',
                        value: '${summary.pending + summary.inProgress}',
                        icon: Icons.timelapse_rounded,
                        accentColor: IssueConstants.statusColor(
                          IssueConstants.statusPending,
                          brightness,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: StatCard(
                        label: 'Resolved',
                        value: '${summary.resolved}',
                        icon: Icons.check_circle_outline_rounded,
                        accentColor: IssueConstants.statusColor(
                          IssueConstants.statusResolved,
                          brightness,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
