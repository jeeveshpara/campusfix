// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';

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
                        key: ValueKey(
                          'res-${row.issue.id}-${row.issue.status}-${row.issue.assignedAdminId}',
                        ),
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
                      onPressed: page.offset > 0
                          ? () => widget.controller.loadResolutionPage(
                              offset: page.offset - page.limit,
                            )
                          : null,
                      child: const Text('Previous'),
                    ),
                    OutlinedButton(
                      onPressed: page.offset + rows.length < page.totalCount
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
  final _remarksController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nextStatus = widget.row.issue.status;
    _selectedAdminId = widget.row.issue.assignedAdminId;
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

    final statusChanged = _nextStatus != issue.status;
    final assignmentChanged = _selectedAdminId != issue.assignedAdminId;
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

    if (!statusChanged && !assignmentChanged && remarkText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No changes to save.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      if (assignmentChanged) {
        await widget.controller.assignIssue(issueId, _selectedAdminId);
      }
      if (statusChanged) {
        await widget.controller.updateIssueStatus(
          issueId,
          _nextStatus,
          remarks: remarkText.isEmpty ? null : remarkText,
        );
      } else if (remarkText.isNotEmpty) {
        await widget.controller.addIssueRemark(issueId, remarkText);
      }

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
                final statusField = DropdownButtonFormField<String>(
                  initialValue: _nextStatus,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: [
                    for (final s in IssueConstants.statusChoices(issue.status))
                      DropdownMenuItem(value: s, child: Text(s)),
                  ],
                  onChanged: _saving
                      ? null
                      : (v) {
                          if (v != null) setState(() => _nextStatus = v);
                        },
                );
                final assigneeField = DropdownButtonFormField<UuidValue?>(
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
                  onChanged: _saving
                      ? null
                      : (v) => setState(() => _selectedAdminId = v),
                );
                if (isNarrow) {
                  return Column(
                    children: [
                      statusField,
                      const SizedBox(height: AppSpacing.sm),
                      assigneeField,
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: statusField),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: assigneeField),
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
