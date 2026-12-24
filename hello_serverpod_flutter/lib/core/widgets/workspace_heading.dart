// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';

/// Consistent page introduction that stacks actions on narrow screens.
class WorkspaceHeading extends StatelessWidget {
  const WorkspaceHeading({
    super.key,
    required this.section,
    required this.title,
    required this.description,
    this.action,
  });

  final String section;
  final String title;
  final String description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          section.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.primary,
            letterSpacing: 1.1,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          header: true,
          child: Text(title, style: theme.textTheme.headlineMedium),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(description, style: theme.textTheme.bodyMedium),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (action == null) return heading;
        if (constraints.maxWidth < 520) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading,
              const SizedBox(height: AppSpacing.sm),
              action!,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: heading),
            const SizedBox(width: AppSpacing.md),
            action!,
          ],
        );
      },
    );
  }
}
