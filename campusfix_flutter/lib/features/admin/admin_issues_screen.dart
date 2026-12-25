// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:campusfix_client/campusfix_client.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/category_chip.dart';
import '../../core/widgets/issue_card.dart';
import '../../core/widgets/issue_filter_bar.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';
import '../../core/widgets/workspace_heading.dart';
import '../../state/campus_issue_controller.dart';

/// Admin Complaint Management page with 9-column desktop DataTable, assignment
/// filters, search, category/location/status/date filters, and server pagination.
class AdminIssuesScreen extends StatelessWidget {
  const AdminIssuesScreen({
    super.key,
    required this.controller,
    required this.onIssueTap,
  });

  final CampusIssueController controller;
  final ValueChanged<CampusIssue> onIssueTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final page = controller.adminPage;
    final items = page?.items ?? const <AdminIssueRow>[];
    final totalCount = page?.totalCount ?? 0;
    final limit = page?.limit ?? controller.adminPageLimit;
    final offset = page?.offset ?? controller.adminOffset;

    final rangeStart = totalCount == 0 ? 0 : offset + 1;
    final rangeEnd = offset + items.length;
    final canPrev = offset > 0;
    final canNext = offset + items.length < totalCount;

    return RefreshIndicator(
      onRefresh: () => controller.loadAdminData(showLoading: false),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              WorkspaceHeading(
                section: 'Operations workspace',
                title: 'All Complaints',
                description: page != null
                    ? 'Showing $rangeStart–$rangeEnd of $totalCount complaints'
                    : 'Filter by category, location, status, date, and assignment.',
                action: FilledButton.tonalIcon(
                  onPressed: controller.isLoadingAdmin
                      ? null
                      : () => controller.loadAdminPage(offset: 0),
                  icon: const Icon(Icons.search_rounded, size: 18),
                  label: const Text('Apply Filters'),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              IssueFilterBar(controller: controller, showSortControl: false),
              const SizedBox(height: AppSpacing.xs),
              // Assignment filter row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('All assignments'),
                      selected:
                          !controller.adminOnlyUnassigned &&
                          controller.adminAssignedFilter == null,
                      onSelected: (_) => controller.setAdminAssignmentFilter(),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      avatar: const Icon(Icons.person_off_outlined, size: 16),
                      label: const Text('Unassigned'),
                      selected: controller.adminOnlyUnassigned,
                      onSelected: (selected) => controller
                          .setAdminAssignmentFilter(onlyUnassigned: selected),
                    ),
                    const SizedBox(width: 8),
                    for (final admin in controller.admins) ...[
                      FilterChip(
                        avatar: const Icon(
                          Icons.admin_panel_settings_outlined,
                          size: 16,
                        ),
                        label: Text(
                          admin.fullName?.trim().isNotEmpty == true
                              ? admin.fullName!
                              : 'Admin',
                        ),
                        selected:
                            controller.adminAssignedFilter == admin.authUserId,
                        onSelected: (selected) =>
                            controller.setAdminAssignmentFilter(
                              assignedAdminId: selected
                                  ? admin.authUserId
                                  : null,
                            ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      avatar: const Icon(Icons.warning_amber_rounded, size: 16),
                      label: const Text('SLA Breached'),
                      selected: controller.adminOnlySlaBreached,
                      onSelected: (v) =>
                          controller.setAdminSlaBreachedFilter(v),
                    ),
                    const SizedBox(width: 8),
                    for (final priority in IssueConstants.priorities) ...[
                      FilterChip(
                        label: Text(priority),
                        selected: controller.adminPriorityFilter == priority,
                        onSelected: (selected) =>
                            controller.setAdminPriorityFilter(
                              selected ? priority : null,
                            ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    for (final dept in controller.departments) ...[
                      FilterChip(
                        avatar: const Icon(Icons.apartment_rounded, size: 16),
                        label: Text(dept.name),
                        selected: controller.adminDepartmentFilter == dept.id,
                        onSelected: (selected) =>
                            controller.setAdminDepartmentFilter(
                              selected ? dept.id : null,
                            ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    ChoiceChip(
                      label: const Text('Most Upvoted'),
                      selected: controller.adminSortBy == 'most_upvoted',
                      onSelected: (selected) => controller.setAdminSortBy(
                        selected ? 'most_upvoted' : 'newest',
                      ),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('SLA Due First'),
                      selected: controller.adminSortBy == 'sla_due',
                      onSelected: (selected) => controller.setAdminSortBy(
                        selected ? 'sla_due' : 'newest',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if ((controller.isLoading || controller.isLoadingAdmin) &&
                  page == null)
                const LoadingView(message: 'Loading complaints...')
              else if (controller.adminErrorMessage != null && page == null)
                ErrorStateView(
                  message: controller.adminErrorMessage!,
                  onRetry: controller.loadAdminData,
                )
              else if (items.isEmpty) ...[
                EmptyStateView(
                  icon: Icons.filter_alt_off_outlined,
                  title: controller.hasActiveFilters
                      ? 'No matching complaints'
                      : 'No complaints in queue',
                  message: controller.hasActiveFilters
                      ? 'Adjust your filters or clear them to see all complaints.'
                      : 'Complaints submitted by students will appear here.',
                  actionLabel: controller.hasActiveFilters
                      ? 'Clear filters'
                      : null,
                  onAction: controller.hasActiveFilters
                      ? controller.clearFilters
                      : null,
                ),
                if (canPrev) ...[
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton.icon(
                        onPressed: !controller.isLoadingAdmin
                            ? () => controller.loadAdminPage(
                                offset: (offset - limit).clamp(0, totalCount),
                              )
                            : null,
                        icon: const Icon(Icons.chevron_left_rounded, size: 18),
                        label: const Text('Previous'),
                      ),
                    ],
                  ),
                ],
              ] else ...[
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= AppTheme.dataTableBreakpoint) {
                      return _DesktopIssuesDataTable(
                        rows: items,
                        onIssueTap: onIssueTap,
                      );
                    }
                    return Column(
                      children: [
                        for (final row in items) ...[
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              IssueCard(
                                issue: row.issue,
                                onTap: () => onIssueTap(row.issue),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 12,
                                  top: 4,
                                  bottom: 8,
                                ),
                                child: Text(
                                  'Student: ${row.studentDisplayName ?? 'Student'}'
                                  ' • Assigned: ${row.assignedAdminName ?? 'Unassigned'}',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                // Server-side pagination bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '$rangeStart–$rangeEnd of $totalCount',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    OutlinedButton.icon(
                      onPressed: canPrev && !controller.isLoadingAdmin
                          ? () => controller.loadAdminPage(
                              offset: (offset - limit).clamp(0, totalCount),
                            )
                          : null,
                      icon: const Icon(Icons.chevron_left_rounded, size: 18),
                      label: const Text('Previous'),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    OutlinedButton.icon(
                      onPressed: canNext && !controller.isLoadingAdmin
                          ? () => controller.loadAdminPage(
                              offset: offset + limit,
                            )
                          : null,
                      icon: const Icon(Icons.chevron_right_rounded, size: 18),
                      label: const Text('Next'),
                    ),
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

class _DesktopIssuesDataTable extends StatelessWidget {
  const _DesktopIssuesDataTable({
    required this.rows,
    required this.onIssueTap,
  });

  final List<AdminIssueRow> rows;
  final ValueChanged<CampusIssue> onIssueTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 1080),
          child: DataTable(
            showCheckboxColumn: false,
            horizontalMargin: 16,
            columnSpacing: 16,
            dataRowMinHeight: 58,
            dataRowMaxHeight: 72,
            columns: const [
              DataColumn(label: Text('ID')),
              DataColumn(label: Text('Title')),
              DataColumn(label: Text('Student')),
              DataColumn(label: Text('Category')),
              DataColumn(label: Text('Location')),
              DataColumn(label: Text('Submitted')),
              DataColumn(label: Text('Assigned Admin')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Actions')),
            ],
            rows: [
              for (final row in rows)
                DataRow(
                  onSelectChanged: (_) => onIssueTap(row.issue),
                  cells: [
                    DataCell(
                      Text(
                        row.issue.id != null ? '#${row.issue.id}' : '—',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    DataCell(
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 220),
                        child: Text(
                          row.issue.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        row.studentDisplayName ?? 'Student',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DataCell(CategoryChip(category: row.issue.category)),
                    DataCell(
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 140),
                        child: Text(
                          row.issue.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        IssueConstants.formatTimestamp(row.issue.createdAt),
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    DataCell(
                      Text(
                        row.assignedAdminName ?? 'Unassigned',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: row.assignedAdminName == null
                              ? theme.colorScheme.error
                              : theme.colorScheme.onSurface,
                          fontWeight: row.assignedAdminName == null
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    DataCell(
                      StatusBadge(status: row.issue.status, compact: true),
                    ),
                    DataCell(
                      IconButton(
                        tooltip: 'Open complaint details',
                        onPressed: () => onIssueTap(row.issue),
                        icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      ),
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
