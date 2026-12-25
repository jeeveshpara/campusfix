// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../state/campus_issue_controller.dart';
import '../constants/issue_constants.dart';

/// Responsive search bar and Status / Category / Location / Date / Sort controls.
class IssueFilterBar extends StatefulWidget {
  const IssueFilterBar({
    super.key,
    required this.controller,
    this.showSortControl = true,
    this.showDateFilter = true,
  });

  final CampusIssueController controller;
  final bool showSortControl;
  final bool showDateFilter;

  @override
  State<IssueFilterBar> createState() => _IssueFilterBarState();
}

class _IssueFilterBarState extends State<IssueFilterBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.controller.searchQuery,
    );
    widget.controller.addListener(_syncSearchText);
  }

  void _syncSearchText() {
    if (_searchController.text != widget.controller.searchQuery) {
      _searchController.value = TextEditingValue(
        text: widget.controller.searchQuery,
        selection: TextSelection.collapsed(
          offset: widget.controller.searchQuery.length,
        ),
      );
    }
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final firstDate = DateTime(2024);
    final lastDate = DateTime(now.year + 1, 12, 31);
    final current = widget.controller.selectedDateRange;
    final initialRange = current == null
        ? null
        : DateTimeRange(
            start:
                DateTime(
                  current.start.year,
                  current.start.month,
                  current.start.day,
                ).isBefore(firstDate)
                ? firstDate
                : DateTime(
                    current.start.year,
                    current.start.month,
                    current.start.day,
                  ),
            end:
                DateTime(
                  current.end.year,
                  current.end.month,
                  current.end.day,
                ).isAfter(lastDate)
                ? lastDate
                : DateTime(
                    current.end.year,
                    current.end.month,
                    current.end.day,
                  ),
          );
    final picked = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: initialRange,
      helpText: 'Filter by submission date',
    );
    if (mounted && picked != null) {
      widget.controller.setDateRangeFilter(picked);
    }
  }

  String _formatDateShort(DateTime dt) {
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$month-$day';
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncSearchText);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final theme = Theme.of(context);
    final locations = c.availableLocations;
    final dateRange = c.selectedDateRange;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchController,
              onChanged: c.setSearchQuery,
              onSubmitted: (_) {
                if (c.role == AppRole.admin && c.isOperationsStaff) {
                  c.loadAdminPage(offset: 0);
                }
              },
              decoration: InputDecoration(
                hintText: 'Search complaint title, location, or #ID...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: c.searchQuery.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        onPressed: () => c.setSearchQuery(''),
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            // Status + Submission Date quick filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All statuses'),
                    selected: c.selectedStatus == null,
                    onSelected: (_) => c.setStatusFilter(null),
                  ),
                  const SizedBox(width: 8),
                  for (final status in IssueConstants.statuses) ...[
                    FilterChip(
                      avatar: Icon(
                        IssueConstants.statusIcon(status),
                        size: 16,
                        color: IssueConstants.statusColor(
                          status,
                          theme.brightness,
                        ),
                      ),
                      label: Text(status),
                      selected: c.selectedStatus == status,
                      onSelected: (selected) =>
                          c.setStatusFilter(selected ? status : null),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (widget.showDateFilter)
                    InputChip(
                      avatar: Icon(
                        Icons.date_range_outlined,
                        size: 16,
                        color: dateRange != null
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      label: Text(
                        dateRange == null
                            ? 'Submission date'
                            : '${_formatDateShort(dateRange.start)} → ${_formatDateShort(dateRange.end)}',
                      ),
                      selected: dateRange != null,
                      onPressed: _pickDateRange,
                      onDeleted: dateRange != null
                          ? () => c.setDateRangeFilter(null)
                          : null,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 560;
                final categoryItems = [
                  ...c.activeCategories,
                  if (c.selectedCategory != null &&
                      !c.activeCategories.contains(c.selectedCategory))
                    c.selectedCategory!,
                ];
                final categoryDropdown = DropdownButtonFormField<String?>(
                  key: ValueKey(
                    'cat-${c.selectedCategory}-${categoryItems.length}',
                  ),
                  initialValue: c.selectedCategory,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    prefixIcon: Icon(Icons.category_outlined, size: 18),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All categories'),
                    ),
                    for (final category in categoryItems)
                      DropdownMenuItem<String?>(
                        value: category,
                        child: Text(category),
                      ),
                  ],
                  onChanged: c.setCategoryFilter,
                );

                final locationItems = [
                  ...locations,
                  if (c.selectedLocation != null &&
                      !locations.contains(c.selectedLocation))
                    c.selectedLocation!,
                ];
                final locationDropdown = DropdownButtonFormField<String?>(
                  key: ValueKey(
                    'loc-${c.selectedLocation}-${locationItems.length}',
                  ),
                  initialValue: c.selectedLocation,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    prefixIcon: Icon(Icons.location_on_outlined, size: 18),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All locations'),
                    ),
                    for (final loc in locationItems)
                      DropdownMenuItem<String?>(
                        value: loc,
                        child: Text(
                          loc,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: c.setLocationFilter,
                );

                final sortDropdown = DropdownButtonFormField<IssueSortOrder>(
                  key: ValueKey('sort-${c.sortOrder}'),
                  initialValue: c.sortOrder,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Sort by',
                    prefixIcon: Icon(Icons.sort_rounded, size: 18),
                  ),
                  items: [
                    for (final order in IssueSortOrder.values)
                      DropdownMenuItem<IssueSortOrder>(
                        value: order,
                        child: Text(order.label),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) c.setSortOrder(value);
                  },
                );

                if (isNarrow) {
                  return Column(
                    children: [
                      categoryDropdown,
                      const SizedBox(height: 10),
                      locationDropdown,
                      if (widget.showSortControl) ...[
                        const SizedBox(height: 10),
                        sortDropdown,
                      ],
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: categoryDropdown),
                    const SizedBox(width: 12),
                    Expanded(child: locationDropdown),
                    if (widget.showSortControl) ...[
                      const SizedBox(width: 12),
                      Expanded(child: sortDropdown),
                    ],
                  ],
                );
              },
            ),
            if (c.hasActiveFilters) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${c.activeFilterCount} active filter${c.activeFilterCount == 1 ? '' : 's'}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: c.clearFilters,
                    icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                    label: const Text('Clear filters'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
