// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/widgets/state_views.dart';
import '../../state/campus_issue_controller.dart';
import 'admin_stats_widgets.dart';

/// Admin Reports & Analytics screen backed by real PostgreSQL statistics.
class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({
    super.key,
    required this.controller,
    required this.onOpenQueue,
  });

  final CampusIssueController controller;
  final VoidCallback onOpenQueue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final stats = controller.adminStats;
    final summary = controller.summary;
    final avgHours = stats?.averageResolutionHours;

    return RefreshIndicator(
      onRefresh: () => controller.loadAdminData(showLoading: false),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Text(
                'Reports & Analytics',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Real trends, resolution performance, category breakdown, and location hotspots.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              if ((controller.isLoading || controller.isLoadingAdmin) &&
                  stats == null)
                const LoadingView(message: 'Loading analytics...')
              else if (controller.adminErrorMessage != null && stats == null)
                ErrorStateView(
                  message: controller.adminErrorMessage!,
                  onRetry: controller.loadAdminData,
                )
              else ...[
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 760 ? 4 : 2;
                    const spacing = 12.0;
                    final w =
                        (constraints.maxWidth - (cols - 1) * spacing) / cols;

                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        SizedBox(
                          width: w,
                          child: StatCard(
                            label: 'Total Volume',
                            value: '${summary.total}',
                            icon: Icons.bar_chart_rounded,
                            accentColor: scheme.primary,
                          ),
                        ),
                        SizedBox(
                          width: w,
                          child: StatCard(
                            label: 'Resolution Rate',
                            value:
                                '${summary.resolutionRate.toStringAsFixed(0)}%',
                            icon: Icons.verified_outlined,
                            accentColor: IssueConstants.statusColor(
                              IssueConstants.statusResolved,
                              brightness,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: w,
                          child: StatCard(
                            label: 'Avg Resolution Time',
                            value: avgHours == null
                                ? '—'
                                : '${avgHours.toStringAsFixed(1)}h',
                            icon: Icons.timer_outlined,
                            accentColor: scheme.secondary,
                          ),
                        ),
                        SizedBox(
                          width: w,
                          child: StatCard(
                            label: 'Unassigned',
                            value: '${stats?.unassigned ?? 0}',
                            icon: Icons.person_off_outlined,
                            accentColor: scheme.error,
                          ),
                        ),
                        SizedBox(
                          width: w,
                          child: StatCard(
                            label: 'SLA Breached',
                            value: '${stats?.slaBreached ?? 0}',
                            icon: Icons.warning_amber_rounded,
                            accentColor: scheme.error,
                          ),
                        ),
                        SizedBox(
                          width: w,
                          child: StatCard(
                            label: 'Auto-Escalated',
                            value: '${stats?.escalated ?? 0}',
                            icon: Icons.trending_up_rounded,
                            accentColor: scheme.tertiary,
                          ),
                        ),
                        SizedBox(
                          width: w,
                          child: StatCard(
                            label: 'Urgent Open',
                            value: '${stats?.urgent ?? 0}',
                            icon: Icons.priority_high_rounded,
                            accentColor: scheme.error,
                          ),
                        ),
                        SizedBox(
                          width: w,
                          child: StatCard(
                            label: 'Avg Rating',
                            value: stats?.averageSatisfactionRating == null
                                ? '—'
                                : '${stats!.averageSatisfactionRating!.toStringAsFixed(1)}/5',
                            icon: Icons.star_rounded,
                            accentColor: const Color(0xFFF59E0B),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TrendBarChartCard(dailyTrend: stats?.dailyTrend ?? const {}),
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
                    final locationCard = LocationBreakdownCard(
                      summary: summary,
                      onLocationTap: (loc) {
                        controller.applyQuickFilter(location: loc);
                        onOpenQueue();
                      },
                    );
                    if (constraints.maxWidth >= 820) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: categoryCard),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: locationCard),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        categoryCard,
                        const SizedBox(height: AppSpacing.md),
                        locationCard,
                      ],
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
