// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:campusfix_client/campusfix_client.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';

/// Responsive Hero section with fade/slide entrance animation and an
/// illustrative SaaS product preview showing complaint progression.
class HomeHeroSection extends StatelessWidget {
  const HomeHeroSection({
    super.key,
    required this.onReportIssue,
    required this.onExploreHowItWorks,
    this.onBrowseCampuses,
    this.activeCampus,
    this.isAuthenticated = false,
    this.isVerifiedAdmin = false,
  });

  final VoidCallback onReportIssue;
  final VoidCallback onExploreHowItWorks;
  final VoidCallback? onBrowseCampuses;
  final TenantPublicConfig? activeCampus;
  final bool isAuthenticated;
  final bool isVerifiedAdmin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final heroSurfaceTop = isDark
        ? const Color(0xFF0F172A)
        : const Color(0xFFF8FAFC);
    final heroSurfaceBottom = isDark
        ? const Color(0xFF111827)
        : const Color(0xFFEFF6FF);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [heroSurfaceTop, heroSurfaceBottom],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 900;
              final isCompact = constraints.maxWidth < 600;
              final content = Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? AppSpacing.xl : AppSpacing.lg,
                  vertical: isWide ? 56 : (isCompact ? 28 : 40),
                ),
                child: isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 6,
                            child: _HeroCopyColumn(
                              isWide: true,
                              activeCampus: activeCampus,
                              onReportIssue: onReportIssue,
                              onExploreHowItWorks: onExploreHowItWorks,
                              onBrowseCampuses: onBrowseCampuses,
                              isAuthenticated: isAuthenticated,
                              isVerifiedAdmin: isVerifiedAdmin,
                            ),
                          ),
                          const SizedBox(width: 48),
                          const Expanded(
                            flex: 5,
                            child: _HeroProductComposition(),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _HeroCopyColumn(
                            isWide: false,
                            activeCampus: activeCampus,
                            onReportIssue: onReportIssue,
                            onExploreHowItWorks: onExploreHowItWorks,
                            onBrowseCampuses: onBrowseCampuses,
                            isAuthenticated: isAuthenticated,
                            isVerifiedAdmin: isVerifiedAdmin,
                          ),
                          const SizedBox(height: 28),
                          const _HeroProductComposition(),
                        ],
                      ),
              );

              if (disableAnimations) return content;

              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 520),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) => Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, (1 - value) * 16),
                    child: child,
                  ),
                ),
                child: content,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HeroCopyColumn extends StatelessWidget {
  const _HeroCopyColumn({
    required this.isWide,
    required this.onReportIssue,
    required this.onExploreHowItWorks,
    this.onBrowseCampuses,
    this.activeCampus,
    required this.isAuthenticated,
    required this.isVerifiedAdmin,
  });

  final bool isWide;
  final VoidCallback onReportIssue;
  final VoidCallback onExploreHowItWorks;
  final VoidCallback? onBrowseCampuses;
  final TenantPublicConfig? activeCampus;
  final bool isAuthenticated;
  final bool isVerifiedAdmin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final headingColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final mutedColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);
    final campusName = activeCampus?.name.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withValues(
                  alpha: isDark ? 0.2 : 0.1,
                ),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(
                  color: AppTheme.primaryBlue.withValues(
                    alpha: isDark ? 0.4 : 0.22,
                  ),
                ),
              ),
              child: Text(
                'YOUR CAMPUS. YOUR VOICE. YOUR SOLUTION.',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isDark
                      ? const Color(0xFF93C5FD)
                      : AppTheme.primaryBlue,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                ),
              ),
            ),
            if (campusName != null && campusName.isNotEmpty)
              ActionChip(
                avatar: const Icon(Icons.apartment_rounded, size: 15),
                label: Text(campusName),
                visualDensity: VisualDensity.compact,
                onPressed: onBrowseCampuses,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'A Better Campus Starts With a Report.',
          style:
              (isWide
                      ? theme.textTheme.displaySmall?.copyWith(
                          fontSize: 44,
                          height: 1.12,
                          letterSpacing: -0.9,
                        )
                      : theme.textTheme.displaySmall?.copyWith(
                          fontSize: 30,
                          height: 1.16,
                          letterSpacing: -0.6,
                        ))
                  ?.copyWith(
                    color: headingColor,
                    fontWeight: FontWeight.w700,
                  ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'From broken classroom equipment to Wi-Fi disruptions and maintenance '
          'issues, report campus problems in one place. Track every update and '
          'help make your campus a better place to learn.',
          style: theme.textTheme.bodyLarge?.copyWith(
            fontSize: 16,
            height: 1.6,
            color: mutedColor,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 16,
                ),
              ),
              onPressed: onReportIssue,
              icon: Icon(
                isAuthenticated && isVerifiedAdmin
                    ? Icons.admin_panel_settings_outlined
                    : Icons.add_circle_outline_rounded,
                size: 20,
              ),
              label: Text(
                isAuthenticated && isVerifiedAdmin
                    ? 'Open Admin Dashboard'
                    : 'Report an Issue',
              ),
            ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 16,
                ),
              ),
              onPressed: onExploreHowItWorks,
              icon: const Icon(Icons.south_rounded, size: 18),
              label: const Text('Explore How It Works'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _HeroTrustBadge(
          icon: Icons.verified_rounded,
          color: const Color(0xFF22C55E),
          label:
              'Simple reporting. Transparent tracking. Better campus experiences.',
          mutedColor: mutedColor,
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _HeroMiniSpecChip(
              icon: Icons.bolt_rounded,
              label: 'Live Status Updates',
            ),
            _HeroMiniSpecChip(
              icon: Icons.photo_camera_outlined,
              label: 'Photo & Video Proof',
            ),
            _HeroMiniSpecChip(
              icon: Icons.apartment_rounded,
              label: 'Multi-Campus Ready',
            ),
            _HeroMiniSpecChip(
              icon: Icons.schedule_rounded,
              label: 'Priority & SLA Targets',
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroTrustBadge extends StatelessWidget {
  const _HeroTrustBadge({
    required this.icon,
    required this.color,
    required this.label,
    required this.mutedColor,
  });

  final IconData icon;
  final Color color;
  final String label;
  final Color mutedColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: mutedColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroMiniSpecChip extends StatelessWidget {
  const _HeroMiniSpecChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E293B).withValues(alpha: 0.85)
            : Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: isDark ? const Color(0xFF93C5FD) : AppTheme.primaryBlue,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroProductComposition extends StatelessWidget {
  const _HeroProductComposition();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardSurface = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFE2E8F0);
    final headingColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final mutedColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);

    const stages = [
      ('Submitted', true, Icons.upload_file_rounded),
      ('Reviewed', true, Icons.visibility_outlined),
      ('In Progress', true, Icons.build_rounded),
      ('Resolved', false, Icons.check_circle_outline_rounded),
    ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF1E293B), Color(0xFF0F172A)]
              : const [Color(0xFFE0ECFF), Color(0xFFF0FDF4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: borderColor),
        boxShadow: AppShadows.card(theme.brightness),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top floating student submission pill
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: cardSurface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: const Icon(
                    Icons.school_outlined,
                    color: AppTheme.primaryBlue,
                    size: 18,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Student Report Submitted',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: headingColor,
                        ),
                      ),
                      Text(
                        'Wi-Fi • Central Library • Sample UI Preview',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF22C55E).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: const Text(
                    'Pending',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF15803D),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Main complaint status card with 4-stage progression
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: cardSurface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: borderColor),
              boxShadow: AppShadows.card(theme.brightness),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: const Text(
                        'Sample Preview',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: IssueConstants.statusContainerColor(
                          IssueConstants.statusInProgress,
                          theme.brightness,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        'In Progress',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: IssueConstants.statusColor(
                            IssueConstants.statusInProgress,
                            theme.brightness,
                          ),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Classroom Projector Not Working',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: headingColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ref: CF-2026-001 • Academic Block',
                  style: theme.textTheme.bodySmall?.copyWith(color: mutedColor),
                ),
                const SizedBox(height: AppSpacing.md),
                const Divider(),
                const SizedBox(height: AppSpacing.md),
                for (var i = 0; i < stages.length; i++) ...[
                  Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: stages[i].$2
                              ? (i == 2
                                    ? AppTheme.primaryBlue
                                    : const Color(0xFF22C55E))
                              : (isDark
                                    ? const Color(0xFF334155)
                                    : const Color(0xFFE2E8F0)),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          stages[i].$3,
                          size: 15,
                          color: stages[i].$2 ? Colors.white : mutedColor,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          stages[i].$1,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: stages[i].$2 ? headingColor : mutedColor,
                            fontWeight: i == 2
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                      Icon(
                        stages[i].$2
                            ? Icons.check_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 16,
                        color: stages[i].$2
                            ? const Color(0xFF22C55E)
                            : mutedColor,
                      ),
                    ],
                  ),
                  if (i < stages.length - 1)
                    Padding(
                      padding: const EdgeInsets.only(left: 13),
                      child: Container(
                        width: 2,
                        height: 14,
                        color: stages[i + 1].$2
                            ? const Color(0xFF22C55E).withValues(alpha: 0.45)
                            : borderColor,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
