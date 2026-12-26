// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:campusfix_client/campusfix_client.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/theme/design_tokens.dart';
import '../../state/campus_issue_controller.dart';

/// Segmented horizontal distribution bar for Pending / In Progress / Resolved.
class StatusDistributionCard extends StatelessWidget {
  const StatusDistributionCard({
    super.key,
    required this.summary,
    required this.onStatusTap,
  });

  final CampusIssueSummary summary;
  final ValueChanged<String> onStatusTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final total = summary.total;

    final entries = [
      (IssueConstants.statusPending, summary.pending),
      (IssueConstants.statusInProgress, summary.inProgress),
      (IssueConstants.statusResolved, summary.resolved),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Status Distribution',
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  '${summary.resolutionRate.toStringAsFixed(0)}% resolved',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: IssueConstants.statusColor(
                      IssueConstants.statusResolved,
                      brightness,
                    ),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 14,
                child: total == 0
                    ? Container(
                        color: theme.colorScheme.surfaceContainerHighest,
                      )
                    : Row(
                        children: [
                          for (final entry in entries)
                            if (entry.$2 > 0)
                              Expanded(
                                flex: entry.$2,
                                child: Container(
                                  color: IssueConstants.statusColor(
                                    entry.$1,
                                    brightness,
                                  ),
                                ),
                              ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                for (final entry in entries)
                  ActionChip(
                    avatar: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: IssueConstants.statusColor(
                          entry.$1,
                          brightness,
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                    label: Text('${entry.$1}: ${entry.$2}'),
                    onPressed: () => onStatusTap(entry.$1),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 14-day daily complaint volume trend chart rendered with Material 3 bars.
class TrendBarChartCard extends StatelessWidget {
  const TrendBarChartCard({
    super.key,
    required this.dailyTrend,
  });

  final Map<String, int> dailyTrend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final entries = dailyTrend.entries.toList();
    final maxVal = entries.fold<int>(
      0,
      (prev, e) => e.value > prev ? e.value : prev,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Complaint Trends (Last 14 Days)',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Daily complaint submissions calculated from real database records.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            if (entries.isEmpty)
              Text(
                'No trend data available yet.',
                style: theme.textTheme.bodyMedium,
              )
            else
              SizedBox(
                height: 150,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final needsScroll =
                        entries.length > 7 && constraints.maxWidth < 380;
                    final bars = [
                      for (final entry in entries)
                        SizedBox(
                          width: needsScroll
                              ? 28
                              : (constraints.maxWidth / entries.length).clamp(
                                  22,
                                  64,
                                ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Tooltip(
                              message: '${entry.key}: ${entry.value}',
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (entry.value > 0)
                                    Text(
                                      '${entry.value}',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  const SizedBox(height: 4),
                                  AnimatedContainer(
                                    duration: disableMotion
                                        ? Duration.zero
                                        : const Duration(milliseconds: 300),
                                    curve: Curves.easeOutCubic,
                                    height: maxVal == 0
                                        ? 6
                                        : (entry.value / maxVal) * 96 + 4,
                                    decoration: BoxDecoration(
                                      color: entry.value > 0
                                          ? scheme.primary
                                          : scheme.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    entry.key.length >= 10
                                        ? entry.key.substring(8, 10)
                                        : entry.key,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontSize: 9.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ];
                    if (needsScroll) {
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: bars,
                        ),
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: bars,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Real administrative audit feed rendered from `complaint_status_history`.
class RecentAdminActivityCard extends StatelessWidget {
  const RecentAdminActivityCard({
    super.key,
    required this.activities,
    required this.onOpenIssue,
  });

  final List<ComplaintStatusHistory> activities;
  final ValueChanged<int> onOpenIssue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.history_rounded, size: 20, color: scheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Latest Administrative Activity',
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (activities.isEmpty)
              Text(
                'No audit activity recorded yet.',
                style: theme.textTheme.bodyMedium,
              )
            else
              Column(
                children: [
                  for (var i = 0; i < activities.length; i++) ...[
                    _ActivityRow(
                      entry: activities[i],
                      onTap: () => onOpenIssue(activities[i].issueId),
                    ),
                    if (i < activities.length - 1) const Divider(),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.entry,
    required this.onTap,
  });

  final ComplaintStatusHistory entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = IssueConstants.statusColor(entry.newStatus, theme.brightness);
    final summary = entry.previousStatus == null
        ? 'Complaint #${entry.issueId} submitted (${entry.newStatus})'
        : entry.previousStatus == entry.newStatus
        ? 'Complaint #${entry.issueId} updated (${entry.newStatus})'
        : 'Complaint #${entry.issueId}: ${entry.previousStatus} → ${entry.newStatus}';

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(top: 5),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(summary, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    '${IssueConstants.formatTimestamp(entry.changedAt)}'
                    '${entry.updatedByName != null ? ' • ${entry.updatedByName}' : ''}',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (entry.remarks != null &&
                      entry.remarks!.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      entry.remarks!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}

/// Horizontal bar breakdown of complaints per category.
class CategoryBreakdownCard extends StatelessWidget {
  const CategoryBreakdownCard({
    super.key,
    required this.summary,
    required this.onCategoryTap,
  });

  final CampusIssueSummary summary;
  final ValueChanged<String> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final maxCount = summary.byCategory.values.fold<int>(
      0,
      (prev, val) => val > prev ? val : prev,
    );

    final categories = <String>{
      ...IssueConstants.categories,
      ...summary.byCategory.keys,
    }.toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Complaints by Category',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Tap any category to filter the complaint queue.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            for (final category in categories) ...[
              _BreakdownRow(
                icon: IssueConstants.categoryIcon(category),
                label: category,
                count: summary.byCategory[category] ?? 0,
                fraction: maxCount == 0
                    ? 0
                    : (summary.byCategory[category] ?? 0) / maxCount,
                color: IssueConstants.categoryColor(category, brightness),
                onTap: () => onCategoryTap(category),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

/// Top campus locations ranked by complaint volume.
class LocationBreakdownCard extends StatelessWidget {
  const LocationBreakdownCard({
    super.key,
    required this.summary,
    required this.onLocationTap,
  });

  final CampusIssueSummary summary;
  final ValueChanged<String> onLocationTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final entries = summary.byLocation.entries.take(6).toList();
    final maxCount = entries.isEmpty ? 0 : entries.first.value;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top Locations',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Campus areas with the highest number of reports.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            if (entries.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Location hotspots will appear once complaints are submitted.',
                  style: theme.textTheme.bodyMedium,
                ),
              )
            else
              for (final entry in entries) ...[
                _BreakdownRow(
                  icon: Icons.location_on_outlined,
                  label: entry.key,
                  count: entry.value,
                  fraction: maxCount == 0 ? 0 : entry.value / maxCount,
                  color: scheme.secondary,
                  onTap: () => onLocationTap(entry.key),
                ),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.icon,
    required this.label,
    required this.count,
    required this.fraction,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int count;
  final double fraction;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final clamped = fraction.clamp(0.0, 1.0);
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$count',
                  style: theme.textTheme.labelLarge,
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Container(
                height: 7,
                width: double.infinity,
                color: theme.colorScheme.surfaceContainerHighest,
                alignment: Alignment.centerLeft,
                child: AnimatedFractionallySizedBox(
                  duration: disableMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  widthFactor: clamped,
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
