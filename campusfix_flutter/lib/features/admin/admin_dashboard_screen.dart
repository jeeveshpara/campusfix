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
import 'admin_stats_widgets.dart';

/// Live Admin Dashboard backed by `client.campusIssue.getStats()`.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({
    super.key,
    required this.controller,
    required this.onOpenQueue,
    required this.onIssueTap,
    required this.onOpenIssueById,
  });

  final CampusIssueController controller;
  final VoidCallback onOpenQueue;
  final ValueChanged<CampusIssue> onIssueTap;
  final ValueChanged<int> onOpenIssueById;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final stats = controller.adminStats;
    final summary = controller.summary;
    final recent = controller.recentAdminIssues;

    return RefreshIndicator(
      onRefresh: () => controller.loadAdminData(showLoading: false),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              DashboardBanner(
                eyebrow: controller.isTechnician && !controller.isVerifiedAdmin
                    ? 'Department queue'
                    : 'Operations workspace',
                title: controller.isTechnician && !controller.isVerifiedAdmin
                    ? 'Technician Overview'
                    : 'Admin Overview',
                description:
                    'Monitor campus requests, SLA targets, department routing, and resolution activity.',
                actionLabel: 'All Complaints',
                actionIcon: Icons.list_alt_rounded,
                onAction: () {
                  controller.clearFilters();
                  onOpenQueue();
                },
              ),
              if (controller.isVerifiedAdmin) ...[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Chip(
                      avatar: Icon(
                        Icons.warning_amber_rounded,
                        size: 16,
                        color: scheme.error,
                      ),
                      label: Text('SLA Breached: ${stats?.slaBreached ?? 0}'),
                    ),
                    Chip(
                      avatar: const Icon(Icons.priority_high_rounded, size: 16),
                      label: Text('Urgent Open: ${stats?.urgent ?? 0}'),
                    ),
                    if (stats?.averageSatisfactionRating != null)
                      Chip(
                        avatar: const Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: Color(0xFFF59E0B),
                        ),
                        label: Text(
                          'Avg Rating: ${stats!.averageSatisfactionRating!.toStringAsFixed(1)}/5',
                        ),
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.timer_outlined, size: 16),
                      label: const Text('Run SLA Check'),
                      onPressed: controller.isMutatingAdmin
                          ? null
                          : () async {
                              try {
                                final escalated = await controller
                                    .runSlaScanNow();
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'SLA scan finished: $escalated issue(s) escalated.',
                                    ),
                                  ),
                                );
                              } catch (error) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      controller.friendlyErrorMessage(error),
                                    ),
                                    backgroundColor: scheme.error,
                                  ),
                                );
                              }
                            },
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.lg),

              if ((controller.isLoading || controller.isLoadingAdmin) &&
                  stats == null)
                const LoadingView(message: 'Loading admin statistics...')
              else if (controller.adminErrorMessage != null && stats == null)
                ErrorStateView(
                  message: controller.adminErrorMessage!,
                  onRetry: controller.loadAdminData,
                )
              else ...[
                // 6 required live KPI cards
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 900
                        ? 3
                        : constraints.maxWidth >= 560
                        ? 2
                        : 1;
                    const spacing = 12.0;
                    final itemWidth =
                        (constraints.maxWidth - (columns - 1) * spacing) /
                        columns;

                    final cards = [
                      StatCard(
                        label: 'Total Complaints',
                        value: '${summary.total}',
                        icon: Icons.inbox_rounded,
                        accentColor: scheme.primary,
                        subtitle:
                            '${summary.resolutionRate.toStringAsFixed(0)}% resolved',
                        onTap: () {
                          controller.clearFilters();
                          onOpenQueue();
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
                        subtitle: 'Awaiting triage',
                        onTap: () {
                          controller.applyQuickFilter(
                            status: IssueConstants.statusPending,
                          );
                          onOpenQueue();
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
                        subtitle: 'Actively handled',
                        onTap: () {
                          controller.applyQuickFilter(
                            status: IssueConstants.statusInProgress,
                          );
                          onOpenQueue();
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
                        subtitle: 'Closed issues',
                        onTap: () {
                          controller.applyQuickFilter(
                            status: IssueConstants.statusResolved,
                          );
                          onOpenQueue();
                        },
                      ),
                      StatCard(
                        label: 'Submitted Today',
                        value: '${stats?.submittedToday ?? 0}',
                        icon: Icons.today_rounded,
                        accentColor: scheme.secondary,
                        subtitle: 'UTC day count',
                      ),
                      StatCard(
                        label: 'Awaiting Attention',
                        value:
                            '${stats?.awaitingAttention ?? (summary.pending + summary.inProgress)}',
                        icon: Icons.priority_high_rounded,
                        accentColor: scheme.error,
                        subtitle: '${stats?.unassigned ?? 0} unassigned',
                        onTap: () {
                          controller.applyQuickFilter(onlyUnassigned: true);
                          onOpenQueue();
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
                const SizedBox(height: AppSpacing.md),

                StatusDistributionCard(
                  summary: summary,
                  onStatusTap: (status) {
                    controller.applyQuickFilter(status: status);
                    onOpenQueue();
                  },
                ),
                const SizedBox(height: AppSpacing.md),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final categoryCard = CategoryBreakdownCard(
                      summary: summary,
                      onCategoryTap: (category) {
                        controller.applyQuickFilter(category: category);
                        onOpenQueue();
                      },
                    );
                    final activityCard = RecentAdminActivityCard(
                      activities: stats?.recentActivity ?? const [],
                      onOpenIssue: onOpenIssueById,
                    );

                    if (constraints.maxWidth >= 860) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: categoryCard),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: activityCard),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        categoryCard,
                        const SizedBox(height: AppSpacing.md),
                        activityCard,
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),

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
                        onOpenQueue();
                      },
                      icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                      label: const Text('Manage all'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),

                if (recent.isEmpty)
                  const EmptyStateView(
                    icon: Icons.assignment_turned_in_outlined,
                    title: 'All clear',
                    message: 'No campus complaints have been submitted yet.',
                  )
                else
                  Column(
                    children: [
                      for (final issue in recent) ...[
                        IssueCard(
                          issue: issue,
                          onTap: () => onIssueTap(issue),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ],
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
