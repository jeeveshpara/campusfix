// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:campusfix_client/campusfix_client.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/category_chip.dart';
import '../../core/widgets/issue_attachments_card.dart';
import '../../core/widgets/status_badge.dart';
import '../../core/widgets/status_stepper.dart';
import '../../state/campus_issue_controller.dart';

/// Shared complaint details view that fetches REAL `complaint_status_history`
/// from the backend via [CampusIssueController.fetchIssueDetail].
/// Never fabricates timeline events.
class IssueDetailScreen extends StatefulWidget {
  const IssueDetailScreen({
    super.key,
    required this.issue,
    required this.role,
    this.controller,
  });

  final CampusIssue issue;
  final AppRole role;
  final CampusIssueController? controller;

  @override
  State<IssueDetailScreen> createState() => _IssueDetailScreenState();
}

class _IssueDetailScreenState extends State<IssueDetailScreen> {
  Future<CampusIssueDetail>? _detailFuture;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  void _loadDetail() {
    final issueId = widget.issue.id;
    final controller = widget.controller;
    if (issueId != null && controller != null) {
      _detailFuture = controller.fetchIssueDetail(issueId);
    }
  }

  void _retry() {
    setState(_loadDetail);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isAdmin = widget.role == AppRole.admin;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.issue.id != null
              ? 'Complaint #${widget.issue.id}'
              : 'Complaint Details',
        ),
        actions: [
          if (widget.issue.id != null && widget.controller != null)
            IconButton(
              tooltip: 'Refresh status history',
              onPressed: _retry,
              icon: const Icon(Icons.refresh_rounded),
            ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: SafeArea(
        child: FutureBuilder<CampusIssueDetail>(
          future: _detailFuture,
          builder: (context, snapshot) {
            final detail = snapshot.data;
            final issue = detail?.issue ?? widget.issue;
            final history = detail?.history ?? const <ComplaintStatusHistory>[];
            final isLoadingHistory =
                snapshot.connectionState == ConnectionState.waiting;
            final historyError = snapshot.hasError
                ? (widget.controller?.friendlyErrorMessage(snapshot.error!) ??
                      'Unable to load status history.')
                : null;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.maxContentWidth,
                ),
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 820;
                        final detailsColumn = Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _IssueOverviewCard(
                              issue: issue,
                              departmentName: detail?.departmentName,
                              hasUpvoted: detail?.hasUserUpvoted ?? false,
                              onToggleUpvote:
                                  widget.controller != null && issue.id != null
                                  ? () async {
                                      try {
                                        await widget.controller!.toggleUpvote(
                                          issue.id!,
                                        );
                                        if (!context.mounted) return;
                                        _retry();
                                      } catch (error) {
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              widget.controller!
                                                  .friendlyErrorMessage(error),
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  : null,
                            ),
                            if (!isAdmin &&
                                widget.controller != null &&
                                issue.id != null &&
                                issue.status == IssueConstants.statusResolved &&
                                widget.controller!.currentProfile?.authUserId ==
                                    issue.studentId) ...[
                              const SizedBox(height: AppSpacing.md),
                              _StudentResolutionFeedbackCard(
                                issue: issue,
                                controller: widget.controller!,
                                onUpdated: _retry,
                              ),
                            ],
                            const SizedBox(height: AppSpacing.md),
                            if (widget.controller != null) ...[
                              IssueAttachmentsCard(
                                issue: issue,
                                attachments:
                                    detail?.attachments ??
                                    const <IssueAttachment>[],
                                controller: widget.controller!,
                                isAdminWorkspace: isAdmin,
                                isLoading: isLoadingHistory,
                                onChanged: _retry,
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            _IssueProgressCard(
                              issue: issue,
                              history: history,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _StatusTimelineCard(
                              history: history,
                              isLoading: isLoadingHistory,
                              errorMessage: historyError,
                              onRetry: _retry,
                            ),
                          ],
                        );

                        final sideColumn = Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _IssueMetadataCard(
                              issue: issue,
                              studentName: detail?.studentName,
                              assignedAdminName: detail?.assignedAdminName,
                              departmentName: detail?.departmentName,
                            ),
                            if (issue.resolutionRemarks != null &&
                                issue.resolutionRemarks!.trim().isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.md),
                              Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.lg),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.comment_outlined,
                                            size: 18,
                                            color: scheme.secondary,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Latest Remarks',
                                            style: theme.textTheme.titleMedium,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        issue.resolutionRemarks!,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(color: scheme.onSurface),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            if (isAdmin &&
                                widget.controller != null &&
                                widget.controller!.isOperationsStaff) ...[
                              const SizedBox(height: AppSpacing.md),
                              _AdminResolutionCard(
                                issue: issue,
                                assignedAdminName: detail?.assignedAdminName,
                                controller: widget.controller!,
                                onUpdated: _retry,
                              ),
                            ],
                          ],
                        );

                        if (isWide) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 3, child: detailsColumn),
                              const SizedBox(width: AppSpacing.lg),
                              Expanded(flex: 2, child: sideColumn),
                            ],
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            detailsColumn,
                            const SizedBox(height: AppSpacing.md),
                            sideColumn,
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _IssueOverviewCard extends StatelessWidget {
  const _IssueOverviewCard({
    required this.issue,
    this.departmentName,
    this.hasUpvoted = false,
    this.onToggleUpvote,
  });

  final CampusIssue issue;
  final String? departmentName;
  final bool hasUpvoted;
  final Future<void> Function()? onToggleUpvote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final slaLabel = IssueConstants.slaStatusLabel(issue);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CategoryChip(category: issue.category),
                StatusBadge(status: issue.status),
                if (issue.priority != null)
                  Chip(
                    avatar: Icon(
                      IssueConstants.priorityIcon(issue.priority!),
                      size: 16,
                      color: IssueConstants.priorityColor(
                        issue.priority!,
                        theme.brightness,
                      ),
                    ),
                    label: Text('${issue.priority!} Priority'),
                  ),
                if (departmentName != null && departmentName!.isNotEmpty)
                  Chip(
                    avatar: const Icon(Icons.apartment_rounded, size: 16),
                    label: Text(departmentName!),
                  ),
                if (slaLabel != null)
                  Chip(
                    backgroundColor: issue.slaBreached == true
                        ? scheme.errorContainer
                        : scheme.surfaceContainerHigh,
                    label: Text(
                      slaLabel,
                      style: TextStyle(
                        color: issue.slaBreached == true
                            ? scheme.onErrorContainer
                            : scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(issue.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(
              issue.description,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.92),
              ),
            ),
            if (onToggleUpvote != null) ...[
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: onToggleUpvote,
                icon: Icon(
                  hasUpvoted
                      ? Icons.thumb_up_alt_rounded
                      : Icons.thumb_up_outlined,
                  size: 16,
                ),
                label: Text('Me Too (${issue.upvoteCount ?? 0})'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StudentResolutionFeedbackCard extends StatefulWidget {
  const _StudentResolutionFeedbackCard({
    required this.issue,
    required this.controller,
    required this.onUpdated,
  });

  final CampusIssue issue;
  final CampusIssueController controller;
  final VoidCallback onUpdated;

  @override
  State<_StudentResolutionFeedbackCard> createState() =>
      _StudentResolutionFeedbackCardState();
}

class _StudentResolutionFeedbackCardState
    extends State<_StudentResolutionFeedbackCard> {
  late int _rating;
  final _commentController = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _rating = widget.issue.satisfactionRating ?? 5;
    _commentController.text = widget.issue.feedbackComment ?? '';
  }

  @override
  void didUpdateWidget(covariant _StudentResolutionFeedbackCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.issue.satisfactionRating != widget.issue.satisfactionRating) {
      _rating = widget.issue.satisfactionRating ?? 5;
    }
    if (oldWidget.issue.feedbackComment != widget.issue.feedbackComment) {
      _commentController.text = widget.issue.feedbackComment ?? '';
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitRating() async {
    final id = widget.issue.id;
    if (id == null || _busy) return;
    setState(() => _busy = true);
    try {
      await widget.controller.submitSatisfactionRating(
        id,
        _rating,
        comment: _commentController.text.trim(),
      );
      if (!mounted) return;
      widget.onUpdated();
      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        const SnackBar(content: Text('Thank you for rating the resolution.')),
      );
    } catch (error) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(content: Text(widget.controller.friendlyErrorMessage(error))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reopenComplaint() async {
    final id = widget.issue.id;
    if (id == null || _busy) return;
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _ReopenComplaintDialog(issueId: id),
    );
    if (reason == null || reason.trim().isEmpty || !mounted) return;

    setState(() => _busy = true);
    try {
      await widget.controller.reopenIssue(id, reason.trim());
      if (!mounted) return;
      widget.onUpdated();
      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(content: Text('Complaint #$id reopened for review.')),
      );
    } catch (error) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(content: Text(widget.controller.friendlyErrorMessage(error))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canReopen = IssueConstants.canStudentReopen(widget.issue);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resolution Feedback & Reopen',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Rate your resolution experience (1–5 stars) or reopen within 7 days if the problem persists.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                for (var star = 1; star <= 5; star++)
                  IconButton(
                    tooltip: '$star star${star == 1 ? '' : 's'}',
                    onPressed: _busy
                        ? null
                        : () => setState(() => _rating = star),
                    icon: Icon(
                      star <= _rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: star <= _rating
                          ? const Color(0xFFF59E0B)
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(width: 8),
                Text('$_rating/5', style: theme.textTheme.labelLarge),
              ],
            ),
            TextField(
              controller: _commentController,
              enabled: !_busy,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Optional feedback comment',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _busy ? null : _submitRating,
                  icon: const Icon(Icons.rate_review_outlined, size: 18),
                  label: Text(
                    widget.issue.satisfactionRating != null
                        ? 'Update Rating'
                        : 'Submit Rating',
                  ),
                ),
                if (canReopen)
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _reopenComplaint,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Reopen Issue (7-day window)'),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '7-day reopen window expired',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReopenComplaintDialog extends StatefulWidget {
  const _ReopenComplaintDialog({required this.issueId});

  final int issueId;

  @override
  State<_ReopenComplaintDialog> createState() => _ReopenComplaintDialogState();
}

class _ReopenComplaintDialogState extends State<_ReopenComplaintDialog> {
  final _reasonController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Reopen Complaint #${widget.issueId}'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _reasonController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Reason for reopening *',
            hintText: 'Explain why this issue still needs attention...',
          ),
          validator: (value) {
            if (value == null || value.trim().length < 4) {
              return 'Please explain why the issue should be reopened.';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(_reasonController.text.trim());
            }
          },
          child: const Text('Reopen Issue'),
        ),
      ],
    );
  }
}

class _IssueProgressCard extends StatelessWidget {
  const _IssueProgressCard({
    required this.issue,
    required this.history,
  });

  final CampusIssue issue;
  final List<ComplaintStatusHistory> history;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Resolution Progress', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Complaint submitted → Complaint reviewed → Work in progress → Resolved',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (history.isEmpty)
              Text(
                'The backend did not return status history for this complaint yet.',
                style: theme.textTheme.bodySmall,
              )
            else
              StatusStepper(
                currentStatus: issue.status,
                history: history,
                assignedAdminId: issue.assignedAdminId,
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusTimelineCard extends StatelessWidget {
  const _StatusTimelineCard({
    required this.history,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
  });

  final List<ComplaintStatusHistory> history;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.history_rounded, size: 20, color: scheme.primary),
                const SizedBox(width: 8),
                Text('Status History', style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (errorMessage != null)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.errorContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline_rounded, color: scheme.error),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        errorMessage!,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    TextButton(
                      onPressed: onRetry,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            else if (history.isEmpty)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Text(
                  'No status history records were returned by the backend for this complaint yet.',
                  style: theme.textTheme.bodySmall,
                ),
              )
            else
              Column(
                children: [
                  for (var i = 0; i < history.length; i++) ...[
                    _HistoryEntryRow(
                      entry: history[i],
                      isLast: i == history.length - 1,
                    ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _HistoryEntryRow extends StatelessWidget {
  const _HistoryEntryRow({
    required this.entry,
    required this.isLast,
  });

  final ComplaintStatusHistory entry;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = IssueConstants.statusColor(entry.newStatus, theme.brightness);
    final title = entry.previousStatus == null
        ? 'Complaint submitted (${entry.newStatus})'
        : entry.previousStatus == entry.newStatus
        ? 'Update recorded (${entry.newStatus})'
        : '${entry.previousStatus} → ${entry.newStatus}';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: scheme.outlineVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    '${IssueConstants.formatTimestamp(entry.changedAt)}'
                    '${entry.updatedByName != null ? ' • ${entry.updatedByName}' : ''}',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (entry.remarks != null &&
                      entry.remarks!.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      entry.remarks!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IssueMetadataCard extends StatelessWidget {
  const _IssueMetadataCard({
    required this.issue,
    this.studentName,
    this.assignedAdminName,
    this.departmentName,
  });

  final CampusIssue issue;
  final String? studentName;
  final String? assignedAdminName;
  final String? departmentName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reference Details', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            _MetadataRow(
              icon: Icons.tag_rounded,
              label: 'Reference Number',
              value: issue.id != null ? '#${issue.id}' : 'Pending ID',
            ),
            const SizedBox(height: 12),
            _MetadataRow(
              icon: Icons.category_outlined,
              label: 'Category',
              value: issue.category,
            ),
            const SizedBox(height: 12),
            _MetadataRow(
              icon: Icons.location_on_outlined,
              label: 'Campus Location',
              value: issue.location,
            ),
            const SizedBox(height: 12),
            _MetadataRow(
              icon: Icons.calendar_today_outlined,
              label: 'Submitted',
              value: IssueConstants.formatTimestamp(issue.createdAt),
            ),
            const SizedBox(height: 12),
            _MetadataRow(
              icon: Icons.update_rounded,
              label: 'Last Updated',
              value: IssueConstants.formatTimestamp(
                issue.updatedAt ?? issue.createdAt,
              ),
            ),
            if (issue.resolvedAt != null) ...[
              const SizedBox(height: 12),
              _MetadataRow(
                icon: Icons.check_circle_outline_rounded,
                label: 'Resolved On',
                value: IssueConstants.formatTimestamp(issue.resolvedAt!),
              ),
            ],
            if (studentName != null && studentName!.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              _MetadataRow(
                icon: Icons.person_outline_rounded,
                label: 'Reported By',
                value: studentName!,
              ),
            ],
            if (departmentName != null &&
                departmentName!.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              _MetadataRow(
                icon: Icons.apartment_rounded,
                label: 'Department Queue',
                value: departmentName!,
              ),
            ],
            if (assignedAdminName != null &&
                assignedAdminName!.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              _MetadataRow(
                icon: Icons.assignment_ind_outlined,
                label: 'Assigned Staff',
                value: assignedAdminName!,
              ),
            ],
            if (issue.resolutionDueAt != null) ...[
              const SizedBox(height: 12),
              _MetadataRow(
                icon: Icons.timer_outlined,
                label: 'SLA Target Resolution',
                value: IssueConstants.formatTimestamp(issue.resolutionDueAt!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: scheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.bodySmall),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AdminResolutionCard extends StatefulWidget {
  const _AdminResolutionCard({
    required this.issue,
    required this.controller,
    required this.onUpdated,
    this.assignedAdminName,
  });

  final CampusIssue issue;
  final String? assignedAdminName;
  final CampusIssueController controller;
  final VoidCallback onUpdated;

  @override
  State<_AdminResolutionCard> createState() => _AdminResolutionCardState();
}

class _AdminResolutionCardState extends State<_AdminResolutionCard> {
  late String _selectedStatus;
  late UuidValue? _selectedAdminId;
  late int? _selectedDepartmentId;
  final _remarksController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.issue.status;
    _selectedAdminId = widget.issue.assignedAdminId;
    _selectedDepartmentId = widget.issue.departmentId;
  }

  @override
  void didUpdateWidget(covariant _AdminResolutionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.issue.status != widget.issue.status) {
      _selectedStatus = widget.issue.status;
    }
    if (oldWidget.issue.assignedAdminId != widget.issue.assignedAdminId) {
      _selectedAdminId = widget.issue.assignedAdminId;
    }
    if (oldWidget.issue.departmentId != widget.issue.departmentId) {
      _selectedDepartmentId = widget.issue.departmentId;
    }
  }

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final issueId = widget.issue.id;
    if (issueId == null || _saving) return;

    final isAdmin = widget.controller.isVerifiedAdmin;
    final statusChanged = _selectedStatus != widget.issue.status;
    final assignmentChanged =
        isAdmin && _selectedAdminId != widget.issue.assignedAdminId;
    final departmentChanged =
        isAdmin && _selectedDepartmentId != widget.issue.departmentId;
    final remarkText = _remarksController.text.trim();

    if (statusChanged &&
        _selectedStatus == IssueConstants.statusResolved &&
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
        nextStatus: _selectedStatus,
        remarks: remarkText,
      );

      if (!mounted) return;
      _remarksController.clear();
      widget.onUpdated();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Complaint #$issueId updated.')),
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
    final scheme = theme.colorScheme;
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
                Icon(
                  Icons.admin_panel_settings_outlined,
                  size: 20,
                  color: scheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isAdmin ? 'Admin Resolution' : 'Operations Update',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (isAdmin) ...[
              DropdownButtonFormField<UuidValue?>(
                key: ValueKey(
                  'detail-admin-${widget.issue.id}-$_selectedAdminId-${admins.length}',
                ),
                initialValue: _selectedAdminId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Assigned Administrator',
                ),
                items: [
                  const DropdownMenuItem<UuidValue?>(
                    value: null,
                    child: Text('Unassigned'),
                  ),
                  if (_selectedAdminId != null &&
                      !admins.any((a) => a.authUserId == _selectedAdminId))
                    DropdownMenuItem<UuidValue?>(
                      value: _selectedAdminId,
                      child: Text(
                        widget.assignedAdminName ?? 'Assigned Administrator',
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
                onChanged: _saving
                    ? null
                    : (v) => setState(() => _selectedAdminId = v),
              ),
              if (departments.isNotEmpty) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<int?>(
                  key: ValueKey(
                    'detail-dept-${widget.issue.id}-$_selectedDepartmentId-${departments.length}',
                  ),
                  initialValue: _selectedDepartmentId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Assigned Department',
                  ),
                  items: [
                    if (_selectedDepartmentId != null &&
                        !departments.any((d) => d.id == _selectedDepartmentId))
                      DropdownMenuItem<int?>(
                        value: _selectedDepartmentId,
                        child: Text(
                          'Department #$_selectedDepartmentId',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    for (final dept in departments)
                      DropdownMenuItem<int?>(
                        value: dept.id,
                        child: Text(
                          dept.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (v) => setState(() => _selectedDepartmentId = v),
                ),
              ],
              const SizedBox(height: 12),
            ],
            DropdownButtonFormField<String>(
              key: ValueKey(
                'detail-status-${widget.issue.id}-$_selectedStatus',
              ),
              initialValue: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Status',
              ),
              items: [
                for (final status in IssueConstants.statusChoices(
                  widget.issue.status,
                ))
                  DropdownMenuItem(value: status, child: Text(status)),
              ],
              onChanged: _saving
                  ? null
                  : (v) {
                      if (v != null) setState(() => _selectedStatus = v);
                    },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _remarksController,
              enabled: !_saving,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: _selectedStatus == IssueConstants.statusResolved
                    ? 'Resolution remarks * (required)'
                    : 'Resolution remarks',
                hintText: 'Add maintenance notes or closure summary...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined, size: 18),
                label: Text(_saving ? 'Saving...' : 'Save Update'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
