// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:campusfix_client/campusfix_client.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/category_chip.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';
import '../../core/widgets/workspace_heading.dart';
import '../../state/campus_issue_controller.dart';

/// Live Admin assignment, status transition, and resolution remarks workspace.
class AdminResolutionScreen extends StatefulWidget {
  const AdminResolutionScreen({
    super.key,
    required this.controller,
    required this.onIssueTap,
  });

  final CampusIssueController controller;
  final ValueChanged<CampusIssue> onIssueTap;

  @override
  State<AdminResolutionScreen> createState() => _AdminResolutionScreenState();
}

class _AdminResolutionScreenState extends State<AdminResolutionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.controller.loadResolutionPage();
    });
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.controller.resolutionPage;
    final rows = page?.items ?? const <AdminIssueRow>[];

    return RefreshIndicator(
      onRefresh: () =>
          widget.controller.loadResolutionPage(offset: page?.offset ?? 0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              const WorkspaceHeading(
                section: 'Operations workspace',
                title: 'Resolution & Assignment',
                description:
                    'Assign work, update statuses, and record resolution remarks.',
              ),
              const SizedBox(height: AppSpacing.md),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<AdminQueueView>(
                  segments: const [
                    ButtonSegment(
                      value: AdminQueueView.open,
                      label: Text('Open'),
                    ),
                    ButtonSegment(
                      value: AdminQueueView.unassigned,
                      label: Text('Unassigned'),
                    ),
                    ButtonSegment(
                      value: AdminQueueView.assigned,
                      label: Text('Assigned'),
                    ),
                  ],
                  selected: {widget.controller.resolutionView},
                  onSelectionChanged: (s) =>
                      widget.controller.loadResolutionPage(view: s.first),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (widget.controller.isLoadingResolution)
                const LoadingView()
              else if (widget.controller.resolutionError != null)
                ErrorStateView(
                  message: widget.controller.resolutionError!,
                  onRetry: widget.controller.loadResolutionPage,
                )
              else if (rows.isEmpty)
                const EmptyStateView(
                  icon: Icons.task_alt_rounded,
                  title: 'No complaints in this view',
                  message: 'Switch filter tabs or refresh to see more items.',
                )
              else
                Column(
                  children: [
                    for (final row in rows) ...[
                      _ResolutionActionCard(
                        key: ValueKey('res-${row.issue.id}'),
                        row: row,
                        controller: widget.controller,
                        onOpenDetail: () => widget.onIssueTap(row.issue),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ),
              if (page != null && page.totalCount > page.limit)
                Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      '${page.offset + 1}–${page.offset + rows.length} of ${page.totalCount}',
                    ),
                    OutlinedButton(
                      onPressed:
                          page.offset > 0 &&
                              !widget.controller.isLoadingResolution
                          ? () => widget.controller.loadResolutionPage(
                              offset: page.offset - page.limit,
                            )
                          : null,
                      child: const Text('Previous'),
                    ),
                    OutlinedButton(
                      onPressed:
                          page.offset + rows.length < page.totalCount &&
                              !widget.controller.isLoadingResolution
                          ? () => widget.controller.loadResolutionPage(
                              offset: page.offset + page.limit,
                            )
                          : null,
                      child: const Text('Next'),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResolutionActionCard extends StatefulWidget {
  const _ResolutionActionCard({
    super.key,
    required this.row,
    required this.controller,
    required this.onOpenDetail,
  });

  final AdminIssueRow row;
  final CampusIssueController controller;
  final VoidCallback onOpenDetail;

  @override
  State<_ResolutionActionCard> createState() => _ResolutionActionCardState();
}

class _ResolutionActionCardState extends State<_ResolutionActionCard> {
  late String _nextStatus;
  late UuidValue? _selectedAdminId;
  late int? _selectedDepartmentId;
  final _remarksController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nextStatus = widget.row.issue.status;
    _selectedAdminId = widget.row.issue.assignedAdminId;
    _selectedDepartmentId = widget.row.issue.departmentId;
  }

  @override
  void didUpdateWidget(covariant _ResolutionActionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.row.issue.status != widget.row.issue.status) {
      _nextStatus = widget.row.issue.status;
    }
    if (oldWidget.row.issue.assignedAdminId !=
        widget.row.issue.assignedAdminId) {
      _selectedAdminId = widget.row.issue.assignedAdminId;
    }
    if (oldWidget.row.issue.departmentId != widget.row.issue.departmentId) {
      _selectedDepartmentId = widget.row.issue.departmentId;
    }
  }

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    final issue = widget.row.issue;
    final issueId = issue.id;
    if (issueId == null || _saving) return;

    final isAdmin = widget.controller.isVerifiedAdmin;
    final statusChanged = _nextStatus != issue.status;
    final assignmentChanged =
        isAdmin && _selectedAdminId != issue.assignedAdminId;
    final departmentChanged =
        isAdmin && _selectedDepartmentId != issue.departmentId;
    final remarkText = _remarksController.text.trim();

    if (statusChanged &&
        _nextStatus == IssueConstants.statusResolved &&
        remarkText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Resolution remarks are required when resolving a complaint.',
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    if (!statusChanged &&
        !assignmentChanged &&
        !departmentChanged &&
        remarkText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No changes to save.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await widget.controller.saveAdminResolution(
        issueId: issueId,
        assignmentChanged: assignmentChanged,
        adminId: _selectedAdminId,
        departmentChanged: departmentChanged,
        departmentId: _selectedDepartmentId,
        statusChanged: statusChanged,
        nextStatus: _nextStatus,
        remarks: remarkText,
      );

      if (!mounted) return;
      _remarksController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Complaint #$issueId updated successfully.')),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final issue = widget.row.issue;
    final admins = widget.controller.admins;
    final departments = widget.controller.departments;
    final isAdmin = widget.controller.isVerifiedAdmin;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (issue.id != null)
                        Text(
                          '#${issue.id}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      CategoryChip(category: issue.category),
                    ],
                  ),
                ),
                StatusBadge(status: issue.status, compact: true),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(issue.title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(
              'Student: ${widget.row.studentDisplayName ?? 'Student'} • '
              '${issue.location}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 640;
                final statusChoices = IssueConstants.statusChoices(
                  issue.status,
                );
                if (!statusChoices.contains(_nextStatus)) {
                  _nextStatus = issue.status;
                }
                final statusField = DropdownButtonFormField<String>(
                  key: ValueKey('status-${issue.id}-$_nextStatus'),
                  initialValue: _nextStatus,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: [
                    for (final s in statusChoices)
                      DropdownMenuItem(value: s, child: Text(s)),
                  ],
                  onChanged: _saving
                      ? null
                      : (v) {
                          if (v != null) setState(() => _nextStatus = v);
                        },
                );
                final hasAssignedAdminInList =
                    _selectedAdminId == null ||
                    admins.any((a) => a.authUserId == _selectedAdminId);
                final assigneeField = DropdownButtonFormField<UuidValue?>(
                  key: ValueKey(
                    'admin-${issue.id}-$_selectedAdminId-${admins.length}',
                  ),
                  initialValue: _selectedAdminId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Assigned Administrator',
                    prefixIcon: Icon(Icons.assignment_ind_outlined, size: 18),
                  ),
                  items: [
                    const DropdownMenuItem<UuidValue?>(
                      value: null,
                      child: Text('Unassigned'),
                    ),
                    if (!hasAssignedAdminInList)
                      DropdownMenuItem<UuidValue?>(
                        value: _selectedAdminId,
                        child: Text(
                          widget.row.assignedAdminName ??
                              'Assigned Administrator',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    for (final admin in admins)
                      DropdownMenuItem<UuidValue?>(
                        value: admin.authUserId,
                        child: Text(
                          admin.fullName?.trim().isNotEmpty == true
                              ? admin.fullName!
                              : (admin.email ?? 'Administrator'),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (_saving || !isAdmin)
                      ? null
                      : (v) => setState(() => _selectedAdminId = v),
                );
                final hasDeptInList =
                    _selectedDepartmentId == null ||
                    departments.any((d) => d.id == _selectedDepartmentId);
                final deptField = departments.isEmpty || !isAdmin
                    ? null
                    : DropdownButtonFormField<int?>(
                        key: ValueKey(
                          'dept-${issue.id}-$_selectedDepartmentId-${departments.length}',
                        ),
                        initialValue: _selectedDepartmentId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Department',
                          prefixIcon: Icon(Icons.apartment_rounded, size: 18),
                        ),
                        items: [
                          if (!hasDeptInList)
                            DropdownMenuItem<int?>(
                              value: _selectedDepartmentId,
                              child: Text(
                                'Department #$_selectedDepartmentId',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          for (final d in departments)
                            DropdownMenuItem<int?>(
                              value: d.id,
                              child: Text(
                                d.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: _saving
                            ? null
                            : (v) => setState(() => _selectedDepartmentId = v),
                      );
                if (isNarrow) {
                  return Column(
                    children: [
                      statusField,
                      if (isAdmin) ...[
                        const SizedBox(height: AppSpacing.sm),
                        assigneeField,
                      ],
                      if (deptField != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        deptField,
                      ],
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: statusField),
                    if (isAdmin) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: assigneeField),
                    ],
                    if (deptField != null) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: deptField),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _remarksController,
              enabled: !_saving,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: _nextStatus == IssueConstants.statusResolved
                    ? 'Resolution remarks * (required to resolve)'
                    : 'Remarks (optional)',
                hintText: 'Record progress update or closure summary...',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: widget.onOpenDetail,
                  icon: const Icon(Icons.history_rounded, size: 18),
                  label: const Text('View History'),
                ),
                FilledButton.icon(
                  onPressed: _saving ? null : _saveChanges,
                  icon: _saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined, size: 18),
                  label: Text(_saving ? 'Saving...' : 'Save Changes'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
