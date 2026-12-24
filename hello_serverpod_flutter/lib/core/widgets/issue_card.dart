// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';

import '../constants/issue_constants.dart';
import 'category_chip.dart';
import 'status_badge.dart';

/// Reusable complaint summary card showing reference #ID, status, category,
/// location, submission date, and last updated date.
class IssueCard extends StatelessWidget {
  const IssueCard({
    super.key,
    required this.issue,
    required this.onTap,
    this.showId = true,
  });

  final CampusIssue issue;
  final VoidCallback onTap;
  final bool showId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lastUpdated = issue.updatedAt ?? issue.createdAt;
    final hasDistinctUpdate =
        issue.updatedAt != null &&
        issue.updatedAt!.difference(issue.createdAt).inMinutes.abs() >= 1;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (showId && issue.id != null)
                          Text(
                            '#${issue.id}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        CategoryChip(category: issue.category),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(status: issue.status, compact: true),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                issue.title,
                style: theme.textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                issue.description,
                style: theme.textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 14),
              const Divider(),
              const SizedBox(height: 10),
              Wrap(
                spacing: 16,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 260),
                        child: Text(
                          issue.location,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 14,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Submitted ${IssueConstants.formatTimestamp(issue.createdAt)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.update_rounded,
                        size: 15,
                        color: hasDistinctUpdate
                            ? scheme.secondary
                            : scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Updated ${IssueConstants.formatTimestamp(lastUpdated)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: hasDistinctUpdate ? scheme.secondary : null,
                          fontWeight: hasDistinctUpdate
                              ? FontWeight.w500
                              : FontWeight.w400,
                        ),
                      ),
                    ],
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
