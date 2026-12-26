// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:campusfix_client/campusfix_client.dart';

import '../constants/issue_constants.dart';

/// Visual 4-milestone complaint tracking stepper driven strictly by real
/// backend status and actual [ComplaintStatusHistory] records.
///
/// Never fabricates timestamps or intermediate events.
class StatusStepper extends StatelessWidget {
  const StatusStepper({
    super.key,
    required this.currentStatus,
    this.history = const [],
    this.assignedAdminId,
  });

  final String currentStatus;
  final List<ComplaintStatusHistory> history;
  final UuidValue? assignedAdminId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final hasReviewSignal =
        assignedAdminId != null ||
        history.any(
          (entry) =>
              entry.previousStatus != null ||
              (entry.remarks?.toLowerCase().contains('assigned') ?? false),
        ) ||
        currentStatus == IssueConstants.statusInProgress ||
        currentStatus == IssueConstants.statusResolved;

    final isInProgress =
        currentStatus == IssueConstants.statusInProgress ||
        currentStatus == IssueConstants.statusResolved;
    final isResolved = currentStatus == IssueConstants.statusResolved;

    final activeStage = isResolved
        ? 3
        : isInProgress
        ? 2
        : hasReviewSignal
        ? 1
        : 0;

    final stages = [
      (
        label: 'Submitted',
        icon: Icons.send_rounded,
        color: scheme.primary,
      ),
      (
        label: 'Reviewed',
        icon: Icons.rate_review_outlined,
        color: scheme.secondary,
      ),
      (
        label: 'In Progress',
        icon: Icons.autorenew_rounded,
        color: IssueConstants.statusColor(
          IssueConstants.statusInProgress,
          theme.brightness,
        ),
      ),
      (
        label: 'Resolved',
        icon: Icons.check_circle_rounded,
        color: IssueConstants.statusColor(
          IssueConstants.statusResolved,
          theme.brightness,
        ),
      ),
    ];

    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final isNarrow = MediaQuery.sizeOf(context).width < 400;

    return Row(
      children: [
        for (var i = 0; i < stages.length; i++) ...[
          Expanded(
            child: _StepNode(
              label: stages[i].label,
              icon: stages[i].icon,
              isCompleted: i < activeStage || (i == 3 && isResolved),
              isCurrent: i == activeStage && !isResolved,
              accentColor: stages[i].color,
              compact: isNarrow,
              disableMotion: disableMotion,
            ),
          ),
          if (i < stages.length - 1)
            Expanded(
              child: AnimatedContainer(
                duration: disableMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                height: 3,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: i < activeStage
                      ? stages[i + 1].color
                      : scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _StepNode extends StatelessWidget {
  const _StepNode({
    required this.label,
    required this.icon,
    required this.isCompleted,
    required this.isCurrent,
    required this.accentColor,
    this.compact = false,
    this.disableMotion = false,
  });

  final String label;
  final IconData icon;
  final bool isCompleted;
  final bool isCurrent;
  final Color accentColor;
  final bool compact;
  final bool disableMotion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final highlighted = isCompleted || isCurrent;
    final nodeSize = compact ? 30.0 : 34.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: disableMotion
              ? Duration.zero
              : const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          width: nodeSize,
          height: nodeSize,
          decoration: BoxDecoration(
            color: highlighted
                ? accentColor.withValues(alpha: isCurrent ? 1 : 0.16)
                : scheme.surfaceContainerHighest,
            shape: BoxShape.circle,
            border: isCurrent
                ? Border.all(
                    color: accentColor.withValues(alpha: 0.35),
                    width: compact ? 3 : 4,
                  )
                : null,
          ),
          child: Icon(
            isCompleted ? Icons.check_rounded : icon,
            size: compact ? 14 : 16,
            color: isCurrent
                ? Colors.white
                : isCompleted
                ? accentColor
                : scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
            color: highlighted ? scheme.onSurface : scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
