// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';

/// Reusable CampusFix brand mark (icon badge + optional wordmark).
class CampusFixLogo extends StatelessWidget {
  const CampusFixLogo({
    super.key,
    this.showSubtitle = false,
    this.inverted = false,
    this.iconSize = 36,
  });

  final bool showSubtitle;
  final bool inverted;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: inverted
                  ? [Colors.white, const Color(0xFFE0F2FE)]
                  : [scheme.primary, scheme.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.sm + 2),
          ),
          child: Icon(
            Icons.build_circle_outlined,
            color: inverted ? const Color(0xFF312E81) : Colors.white,
            size: iconSize * 0.58,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'CampusFix',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: inverted ? Colors.white : scheme.onSurface,
                height: 1.15,
              ),
            ),
            if (showSubtitle)
              Text(
                'Issue Management',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: inverted
                      ? Colors.white.withValues(alpha: 0.8)
                      : scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Reusable banner clearly indicating a Milestone 3 backend dependency.
class DependencyNoticeBanner extends StatelessWidget {
  const DependencyNoticeBanner({
    super.key,
    required this.message,
    this.title,
    this.icon = Icons.schedule_rounded,
  });

  final String? title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: scheme.secondary.withValues(alpha: 0.30),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: scheme.secondary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurface,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
