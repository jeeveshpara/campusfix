// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:campusfix_client/campusfix_client.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/dashboard_banner.dart';
import '../../core/widgets/issue_card.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/widgets/state_views.dart';
import '../../state/campus_issue_controller.dart';

/// Student home dashboard with KPIs, quick report CTA, and recent complaints.
class StudentDashboardScreen extends StatelessWidget {
  const StudentDashboardScreen({
    super.key,
    required this.controller,
    required this.onSubmitTap,
    required this.onViewHistoryTap,
    required this.onIssueTap,
  });

  final CampusIssueController controller;
  final VoidCallback onSubmitTap;
  final VoidCallback onViewHistoryTap;
  final ValueChanged<CampusIssue> onIssueTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final summary = controller.summary;
    final recent = controller.recentIssues(limit: 4);
    final profile = controller.currentProfile;
    final displayName = (profile?.fullName?.trim().isNotEmpty ?? false)
        ? profile!.fullName!.trim()
        : (profile?.email?.trim().isNotEmpty ?? false)
        ? profile!.email!.trim()
        : null;
    final welcomeTitle = displayName != null
        ? 'Welcome back, $displayName'
        : 'Welcome back';

    return RefreshIndicator(
      onRefresh: () => controller.loadIssues(showLoading: false),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              DashboardBanner(
                eyebrow: 'Student workspace',
                title: welcomeTitle,
                description:
                    'Report campus issues and follow their progress in one place.',
                actionLabel: 'Report Issue',
                actionIcon: Icons.add_rounded,
                onAction: onSubmitTap,
              ),
              const SizedBox(height: AppSpacing.xl),

              // Summary KPI cards
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 760 ? 4 : 2;
                  const spacing = 12.0;
                  final itemWidth =
                      (constraints.maxWidth - (columns - 1) * spacing) /
                      columns;

                  final cards = [
                    StatCard(
                      label: 'Total Issues',
                      value: '${summary.total}',
                      icon: Icons.assignment_outlined,
                      accentColor: scheme.primary,
                      onTap: () {
                        controller.clearFilters();
                        onViewHistoryTap();
                      },
                    ),
                    StatCard(
                      label: 'Pending',
                      value: '${summary.pending}',
                      icon: Icons.schedule_rounded,
                      accentColor: IssueConstants.statusColor(
                        IssueConstants.statusPending,
                        brightness,
                      ),
                      onTap: () {
                        controller.applyQuickFilter(
                          status: IssueConstants.statusPending,
                        );
                        onViewHistoryTap();
                      },
                    ),
                    StatCard(
                      label: 'In Progress',
                      value: '${summary.inProgress}',
                      icon: Icons.autorenew_rounded,
                      accentColor: IssueConstants.statusColor(
                        IssueConstants.statusInProgress,
                        brightness,
                      ),
                      onTap: () {
                        controller.applyQuickFilter(
                          status: IssueConstants.statusInProgress,
                        );
                        onViewHistoryTap();
                      },
                    ),
                    StatCard(
                      label: 'Resolved',
                      value: '${summary.resolved}',
                      icon: Icons.check_circle_rounded,
                      accentColor: IssueConstants.statusColor(
                        IssueConstants.statusResolved,
                        brightness,
                      ),
                      onTap: () {
                        controller.applyQuickFilter(
                          status: IssueConstants.statusResolved,
                        );
                        onViewHistoryTap();
                      },
                    ),
                  ];

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final card in cards)
                        SizedBox(width: itemWidth, child: card),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),

              // Quick browse by category
              Text(
                'Browse by Category',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in controller.activeCategories)
                    ActionChip(
                      avatar: Icon(
                        IssueConstants.categoryIcon(category),
                        size: 16,
                        color: IssueConstants.categoryColor(
                          category,
                          brightness,
                        ),
                      ),
                      label: Text(
                        '$category (${summary.byCategory[category] ?? 0})',
                      ),
                      onPressed: () {
                        controller.applyQuickFilter(category: category);
                        onViewHistoryTap();
                      },
                    ),
                ],
              ),
              const SizedBox(height: 24),

              // Recent complaints
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Complaints',
                    style: theme.textTheme.titleMedium,
                  ),
                  TextButton.icon(
                    onPressed: () {
                      controller.clearFilters();
                      onViewHistoryTap();
                    },
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: const Text('View all'),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (controller.isLoading && !controller.hasLoaded)
                const LoadingView()
              else if (controller.errorMessage != null && !controller.hasLoaded)
                ErrorStateView(
                  title: controller.isUnauthorized
                      ? 'Sign in required'
                      : 'Something went wrong',
                  message: controller.errorMessage!,
                  onRetry: controller.loadIssues,
                )
              else if (recent.isEmpty)
                EmptyStateView(
                  icon: Icons.inbox_outlined,
                  title: 'No complaints yet',
                  message:
                      'Help keep the campus running smoothly by reporting your first issue.',
                  actionLabel: 'Report an Issue',
                  onAction: onSubmitTap,
                )
              else
                Column(
                  children: [
                    for (final issue in recent) ...[
                      IssueCard(
                        issue: issue,
                        onTap: () => onIssueTap(issue),
                      ),
                      const SizedBox(height: 12),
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
