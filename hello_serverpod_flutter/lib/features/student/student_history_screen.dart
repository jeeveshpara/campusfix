// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/workspace_heading.dart';
import '../../core/widgets/issue_card.dart';
import '../../core/widgets/issue_filter_bar.dart';
import '../../core/widgets/state_views.dart';
import '../../state/campus_issue_controller.dart';

/// Searchable, filterable, paginated complaint list scoped to the student.
class StudentHistoryScreen extends StatelessWidget {
  const StudentHistoryScreen({
    super.key,
    required this.controller,
    required this.onIssueTap,
    required this.onSubmitTap,
  });

  final CampusIssueController controller;
  final ValueChanged<CampusIssue> onIssueTap;
  final VoidCallback onSubmitTap;

  @override
  Widget build(BuildContext context) {
    final filtered = controller.filteredIssues;
    final visible = controller.paginatedIssues;
    final total = controller.allIssues.length;

    return RefreshIndicator(
      onRefresh: () => controller.loadIssues(showLoading: false),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              WorkspaceHeading(
                section: 'Student workspace',
                title: 'My Complaints',
                description: controller.hasLoaded
                    ? 'Showing ${visible.length} of ${filtered.length} matching complaints ($total total)'
                    : 'Track your submitted campus complaints and their status.',
                action: FilledButton.icon(
                  onPressed: onSubmitTap,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('New complaint'),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              IssueFilterBar(controller: controller),
              const SizedBox(height: AppSpacing.md),
              if (controller.isLoading && !controller.hasLoaded)
                const LoadingView()
              else if (controller.errorMessage != null && !controller.hasLoaded)
                ErrorStateView(
                  title: controller.isUnauthorized
                      ? 'Sign in required'
                      : 'Could not load complaints',
                  message: controller.errorMessage!,
                  onRetry: controller.loadIssues,
                )
              else if (total == 0)
                EmptyStateView(
                  icon: Icons.inbox_outlined,
                  title: 'No complaints submitted yet',
                  message:
                      'Submit your first campus issue and it will appear here right away.',
                  actionLabel: 'Report an Issue',
                  onAction: onSubmitTap,
                )
              else if (filtered.isEmpty)
                EmptyStateView(
                  icon: Icons.search_off_rounded,
                  title: 'No matching complaints',
                  message:
                      'Try adjusting your title search, category, status, or date filters.',
                  actionLabel: 'Clear filters',
                  onAction: controller.clearFilters,
                )
              else
                Column(
                  children: [
                    for (final issue in visible) ...[
                      IssueCard(
                        issue: issue,
                        onTap: () => onIssueTap(issue),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    if (controller.hasMoreIssues) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Center(
                        child: OutlinedButton.icon(
                          onPressed: controller.loadMoreIssues,
                          icon: const Icon(Icons.expand_more_rounded),
                          label: Text(
                            'Load more (${filtered.length - visible.length} remaining)',
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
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
