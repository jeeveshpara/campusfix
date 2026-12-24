// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:campusfix_client/campusfix_client.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/category_chip.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';
import '../../core/widgets/status_stepper.dart';
import '../../core/widgets/workspace_heading.dart';
import '../../state/campus_issue_controller.dart';

/// Dedicated Student complaint tracking screen with #ID lookup and steppers.
class ComplaintTrackingScreen extends StatefulWidget {
  const ComplaintTrackingScreen({
    super.key,
    required this.controller,
    required this.onIssueTap,
  });

  final CampusIssueController controller;
  final ValueChanged<CampusIssue> onIssueTap;

  @override
  State<ComplaintTrackingScreen> createState() =>
      _ComplaintTrackingScreenState();
}

class _ComplaintTrackingScreenState extends State<ComplaintTrackingScreen> {
  final _idController = TextEditingController();
  CampusIssue? _lookupResult;
  CampusIssueDetail? _lookupDetail;
  String? _lookupError;
  bool _lookingUp = false;
  int _lookupRequest = 0;

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  Future<void> _searchById() async {
    if (_lookingUp) return;
    final request = ++_lookupRequest;
    final raw = _idController.text.trim().replaceFirst('#', '');
    if (raw.isEmpty) {
      setState(() {
        _lookupResult = null;
        _lookupDetail = null;
        _lookupError = 'Enter a complaint ID number (e.g. 1).';
      });
      return;
    }
    final parsed = int.tryParse(raw);
    if (parsed == null || parsed <= 0) {
      setState(() {
        _lookupResult = null;
        _lookupDetail = null;
        _lookupError = 'Please enter a valid numeric complaint ID.';
      });
      return;
    }

    setState(() {
      _lookingUp = true;
      _lookupResult = null;
      _lookupDetail = null;
      _lookupError = null;
    });
    try {
      final detail = await widget.controller.fetchIssueDetail(parsed);
      if (!mounted || request != _lookupRequest) return;
      setState(() {
        _lookupResult = detail.issue;
        _lookupDetail = detail;
      });
    } catch (error) {
      if (!mounted || request != _lookupRequest) return;
      setState(
        () => _lookupError = widget.controller.friendlyErrorMessage(
          error,
          fallback: 'Unable to find this complaint. Please try again.',
        ),
      );
    } finally {
      if (mounted && request == _lookupRequest) {
        setState(() => _lookingUp = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tracked = widget.controller.recentIssues(limit: 12);

    return RefreshIndicator(
      onRefresh: () => widget.controller.loadIssues(showLoading: false),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              const WorkspaceHeading(
                section: 'Student workspace',
                title: 'Complaint Tracking',
                description:
                    'Look up a complaint by ID or monitor progress across recent reports.',
              ),
              const SizedBox(height: AppSpacing.md),

              // Lookup card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Track by Complaint ID',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isNarrow = constraints.maxWidth < 460;
                          final field = TextField(
                            controller: _idController,
                            keyboardType: TextInputType.number,
                            onSubmitted: (_) => _searchById(),
                            decoration: const InputDecoration(
                              hintText: 'Enter complaint ID (e.g. 1 or #1)',
                              prefixIcon: Icon(Icons.tag_rounded),
                            ),
                          );
                          final button = FilledButton.icon(
                            onPressed: _lookingUp ? null : _searchById,
                            icon: const Icon(Icons.search_rounded, size: 18),
                            label: const Text('Track'),
                          );

                          if (isNarrow) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                field,
                                const SizedBox(height: AppSpacing.sm),
                                button,
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: field),
                              const SizedBox(width: AppSpacing.sm),
                              button,
                            ],
                          );
                        },
                      ),
                      if (_lookingUp) const LinearProgressIndicator(),
                      if (_lookupError != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          _lookupError!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ],
                      if (_lookupResult != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        const Divider(),
                        const SizedBox(height: AppSpacing.md),
                        _TrackingCardBody(
                          issue: _lookupResult!,
                          history: _lookupDetail?.history ?? const [],
                          onOpen: () => widget.onIssueTap(_lookupResult!),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              Text(
                'Live Progress Overview',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),

              if (widget.controller.isLoading && !widget.controller.hasLoaded)
                const LoadingView()
              else if (widget.controller.errorMessage != null &&
                  !widget.controller.hasLoaded)
                ErrorStateView(
                  message: widget.controller.errorMessage!,
                  onRetry: widget.controller.loadIssues,
                )
              else if (tracked.isEmpty)
                const EmptyStateView(
                  icon: Icons.track_changes_rounded,
                  title: 'Nothing to track yet',
                  message:
                      'Once you submit a complaint, its live progress stepper will appear here.',
                )
              else
                Column(
                  children: [
                    for (final issue in tracked) ...[
                      _TrackingIssueCard(
                        controller: widget.controller,
                        issue: issue,
                        onOpen: widget.onIssueTap,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrackingCardBody extends StatelessWidget {
  const _TrackingCardBody({
    required this.issue,
    required this.history,
    required this.onOpen,
    this.historyLoading = false,
    this.historyError,
    this.onRetry,
  });

  final CampusIssue issue;
  final List<ComplaintStatusHistory> history;
  final VoidCallback onOpen;
  final bool historyLoading;
  final String? historyError;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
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
          '${issue.location} • ${IssueConstants.formatTimestamp(issue.createdAt)}',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.md),
        if (historyLoading)
          const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.sm),
            child: LinearProgressIndicator(),
          )
        else if (historyError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  size: 17,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    historyError!,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                if (onRetry != null)
                  TextButton(
                    onPressed: onRetry,
                    child: const Text('Retry'),
                  ),
              ],
            ),
          )
        else if (history.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusStepper(
                currentStatus: issue.status,
                history: history,
                assignedAdminId: issue.assignedAdminId,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Backend status history',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              for (final entry in history)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.history_rounded,
                        size: 15,
                        color: theme.colorScheme.secondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${_historyLabel(entry)} • '
                          '${IssueConstants.formatTimestamp(entry.changedAt)}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          )
        else
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(
              'No status history was returned for this complaint.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        const SizedBox(height: AppSpacing.xs),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: onOpen,
            icon: const Icon(Icons.open_in_new_rounded, size: 16),
            label: const Text('View details'),
          ),
        ),
      ],
    );
  }
}

String _historyLabel(ComplaintStatusHistory entry) {
  if (entry.previousStatus == null) {
    return 'Complaint submitted (${entry.newStatus})';
  }
  if (entry.previousStatus == entry.newStatus) {
    return 'Update recorded (${entry.newStatus})';
  }
  return '${entry.previousStatus} → ${entry.newStatus}';
}

class _TrackingIssueCard extends StatefulWidget {
  const _TrackingIssueCard({
    required this.controller,
    required this.issue,
    required this.onOpen,
  });

  final CampusIssueController controller;
  final CampusIssue issue;
  final ValueChanged<CampusIssue> onOpen;

  @override
  State<_TrackingIssueCard> createState() => _TrackingIssueCardState();
}

class _TrackingIssueCardState extends State<_TrackingIssueCard> {
  Future<CampusIssueDetail>? _detailFuture;

  @override
  void initState() {
    super.initState();
    _initDetailFuture();
  }

  @override
  void didUpdateWidget(covariant _TrackingIssueCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.issue.id != widget.issue.id ||
        oldWidget.issue.status != widget.issue.status ||
        oldWidget.issue.updatedAt != widget.issue.updatedAt) {
      _initDetailFuture();
    }
  }

  void _initDetailFuture() {
    final id = widget.issue.id;
    _detailFuture = id == null ? null : widget.controller.fetchIssueDetail(id);
  }

  void _retryDetail() {
    setState(_initDetailFuture);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: FutureBuilder<CampusIssueDetail>(
        future: _detailFuture,
        builder: (context, snapshot) {
          final detail = snapshot.data;
          final issue = detail?.issue ?? widget.issue;
          final error = snapshot.hasError
              ? widget.controller.friendlyErrorMessage(
                  snapshot.error!,
                  fallback: 'Unable to load status history.',
                )
              : null;
          return InkWell(
            onTap: () => widget.onOpen(issue),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: _TrackingCardBody(
                issue: issue,
                history: detail?.history ?? const [],
                historyLoading:
                    snapshot.connectionState == ConnectionState.waiting,
                historyError: error,
                onRetry: _retryDetail,
                onOpen: () => widget.onOpen(issue),
              ),
            ),
          );
        },
      ),
    );
  }
}
