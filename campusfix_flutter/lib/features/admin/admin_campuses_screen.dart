import 'dart:convert';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:campusfix_client/campusfix_client.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/workspace_heading.dart';
import '../../state/campus_issue_controller.dart';

/// Multi-tenant campus workspace settings and SuperAdmin campus provisioning.
class AdminCampusesScreen extends StatefulWidget {
  const AdminCampusesScreen({super.key, required this.controller});

  final CampusIssueController controller;

  @override
  State<AdminCampusesScreen> createState() => _AdminCampusesScreenState();
}

class _AdminCampusesScreenState extends State<AdminCampusesScreen> {
  final _nameController = TextEditingController();
  final _domainsController = TextEditingController();
  final _buildingsController = TextEditingController();
  final _adminEmailsController = TextEditingController();
  bool _requireDomainMatch = false;
  bool _saving = false;
  int? _syncedOrgId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          widget.controller.isVerifiedAdmin &&
          widget.controller.myOrganization == null &&
          !widget.controller.isLoadingCampuses) {
        widget.controller.loadCampusManagementData();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _domainsController.dispose();
    _buildingsController.dispose();
    _adminEmailsController.dispose();
    super.dispose();
  }

  void _syncFieldsIfNeeded(Organization? org) {
    if (org == null || _syncedOrgId == org.id) return;
    _syncedOrgId = org.id;
    _nameController.text = org.name;
    _domainsController.text = org.allowedEmailDomains ?? '';
    _buildingsController.text = _decodeList(org.buildingsJson).join(', ');
    _adminEmailsController.text = _decodeList(org.adminEmailsJson).join(', ');
    _requireDomainMatch = org.requireDomainMatch;
  }

  List<String> _decodeList(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    final trimmed = raw.trim();
    if (trimmed.startsWith('[')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is List) {
          return decoded
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList();
        }
      } on FormatException {
        // Fallback below.
      }
    }
    return trimmed
        .split(RegExp(r'[,;\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  Future<void> _saveCurrentCampus() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await widget.controller.updateMyOrganization(
        name: _nameController.text.trim(),
        allowedEmailDomains: _domainsController.text.trim(),
        requireDomainMatch: _requireDomainMatch,
        buildings: _decodeList(_buildingsController.text),
        adminEmails: _decodeList(_adminEmailsController.text),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Campus workspace configuration saved.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.controller.friendlyErrorMessage(error)),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _openCreateCampusDialog() async {
    final created = await showDialog<Organization>(
      context: context,
      builder: (_) => _CreateCampusDialog(
        controller: widget.controller,
        decodeList: _decodeList,
      ),
    );

    if (created != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Provisioned campus "${created.name}" (/c/${created.slug}).',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final org = widget.controller.myOrganization;
        _syncFieldsIfNeeded(org);

        if (widget.controller.isLoadingCampuses && org == null) {
          return const LoadingView();
        }
        if (widget.controller.campusesErrorMessage != null && org == null) {
          return ErrorStateView(
            message: widget.controller.campusesErrorMessage!,
            onRetry: widget.controller.loadCampusManagementData,
          );
        }

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.maxContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                WorkspaceHeading(
                  section: 'Multi-Tenancy',
                  title: 'Campuses & Domain Rules',
                  description:
                      'Manage workspace onboarding, allowed student email domains, and campus directories.',
                  action: Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: widget.controller.loadCampusManagementData,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Refresh'),
                      ),
                      if (widget.controller.isSuperAdmin)
                        FilledButton.icon(
                          key: const ValueKey('new-campus-button'),
                          onPressed: _openCreateCampusDialog,
                          icon: const Icon(
                            Icons.add_business_rounded,
                            size: 18,
                          ),
                          label: const Text('New Campus'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (org != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.apartment_rounded,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Active Workspace: ${org.name}',
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              Chip(label: Text('/c/${org.slug}')),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            controller: _nameController,
                            enabled: !_saving,
                            decoration: const InputDecoration(
                              labelText: 'Campus Display Name',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            controller: _domainsController,
                            enabled: !_saving,
                            decoration: const InputDecoration(
                              labelText: 'Allowed Student Email Domains',
                              hintText:
                                  'e.g. campus.edu, engineering.campus.edu',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'Restrict student signup to allowed domains',
                            ),
                            subtitle: const Text(
                              'Blocks registration from personal emails when enabled.',
                            ),
                            value: _requireDomainMatch,
                            onChanged: _saving
                                ? null
                                : (v) => setState(
                                    () => _requireDomainMatch = v,
                                  ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: _buildingsController,
                            enabled: !_saving,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText:
                                  'Campus Building Directory (comma separated)',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            controller: _adminEmailsController,
                            enabled: !_saving,
                            decoration: const InputDecoration(
                              labelText: 'Tenant Admin Allowlist Emails',
                              hintText: 'e.g. dean@campus.edu, ops@campus.edu',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton.icon(
                              key: const ValueKey('save-campus-settings'),
                              onPressed: _saving ? null : _saveCurrentCampus,
                              icon: _saving
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.save_outlined, size: 18),
                              label: Text(
                                _saving ? 'Saving...' : 'Save Campus Settings',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (widget.controller.isSuperAdmin &&
                    widget.controller.allOrganizations.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'All Provisioned Campuses (${widget.controller.allOrganizations.length})',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          for (final item in widget.controller.allOrganizations)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor: scheme.primaryContainer,
                                child: Icon(
                                  Icons.school_outlined,
                                  color: scheme.onPrimaryContainer,
                                  size: 18,
                                ),
                              ),
                              title: Text(item.name),
                              subtitle: Text(
                                '/c/${item.slug}'
                                '${item.requireDomainMatch && (item.allowedEmailDomains?.isNotEmpty ?? false) ? ' • Domains: ${item.allowedEmailDomains}' : ' • Open registration'}',
                              ),
                              trailing: Chip(
                                label: Text(
                                  item.isActive ? 'Active' : 'Suspended',
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CreateCampusDialog extends StatefulWidget {
  const _CreateCampusDialog({
    required this.controller,
    required this.decodeList,
  });

  final CampusIssueController controller;
  final List<String> Function(String?) decodeList;

  @override
  State<_CreateCampusDialog> createState() => _CreateCampusDialogState();
}

class _CreateCampusDialogState extends State<_CreateCampusDialog> {
  final _nameCtrl = TextEditingController();
  final _slugCtrl = TextEditingController();
  final _domainsCtrl = TextEditingController();
  final _adminCtrl = TextEditingController();
  bool _requireDomain = false;
  bool _saving = false;
  String? _dialogError;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _slugCtrl.dispose();
    _domainsCtrl.dispose();
    _adminCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _dialogError = null;
    });
    try {
      final org = await widget.controller.createOrganization(
        name: _nameCtrl.text,
        slug: _slugCtrl.text,
        allowedEmailDomains: _domainsCtrl.text,
        requireDomainMatch: _requireDomain,
        adminEmails: widget.decodeList(_adminCtrl.text),
      );
      if (mounted) Navigator.of(context).pop(org);
    } catch (error) {
      if (mounted) {
        setState(() {
          _dialogError = widget.controller.friendlyErrorMessage(error);
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Provision New Campus'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const ValueKey('create-campus-name'),
              controller: _nameCtrl,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Campus Name *',
                hintText: 'e.g. MIT Engineering',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              key: const ValueKey('create-campus-slug'),
              controller: _slugCtrl,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Slug (for /c/<slug> URL) *',
                hintText: 'e.g. mit',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              key: const ValueKey('create-campus-domains'),
              controller: _domainsCtrl,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Allowed Email Domains (comma separated)',
                hintText: 'e.g. mit.edu, cs.mit.edu',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _adminCtrl,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Tenant Admin Emails (comma separated)',
                hintText: 'e.g. dean@mit.edu',
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Require matching email domain on signup'),
              value: _requireDomain,
              onChanged: _saving
                  ? null
                  : (v) => setState(() => _requireDomain = v),
            ),
            if (_dialogError != null)
              Text(
                _dialogError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('confirm-create-campus'),
          onPressed: _saving ? null : _submit,
          child: Text(_saving ? 'Creating...' : 'Create Campus'),
        ),
      ],
    );
  }
}
