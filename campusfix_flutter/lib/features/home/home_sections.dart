// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/brand_widgets.dart';

/// Shared responsive section shell keeping vertical rhythm and max width uniform.
class HomeSectionShell extends StatelessWidget {
  const HomeSectionShell({
    super.key,
    required this.child,
    this.alternateBackground = false,
    this.verticalPadding = 64,
  });

  final Widget child;
  final bool alternateBackground;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = alternateBackground
        ? (isDark ? const Color(0xFF0F172A) : Colors.white)
        : (isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC));

    return Container(
      width: double.infinity,
      color: bg,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final horizontal = constraints.maxWidth >= 900
                  ? AppSpacing.xl
                  : AppSpacing.lg;
              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontal,
                  vertical: constraints.maxWidth >= 720 ? verticalPadding : 44,
                ),
                child: child,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.description,
    this.centered = true,
  });

  final String title;
  final String? description;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final headingColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final mutedColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);

    return Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          title,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontSize: 30,
            fontWeight: FontWeight.w700,
            color: headingColor,
          ),
        ),
        if (description != null) ...[
          const SizedBox(height: AppSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(
              description!,
              textAlign: centered ? TextAlign.center : TextAlign.start,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 16,
                height: 1.55,
                color: mutedColor,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Subtle hover elevation card for Web/Desktop while staying crisp on mobile.
class _HoverSurfaceCard extends StatefulWidget {
  const _HoverSurfaceCard({required this.child});

  final Widget child;

  @override
  State<_HoverSurfaceCard> createState() => _HoverSurfaceCardState();
}

class _HoverSurfaceCardState extends State<_HoverSurfaceCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final baseBorder = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFE2E8F0);
    final surface = isDark ? const Color(0xFF1E293B) : Colors.white;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: _hovered
                ? AppTheme.primaryBlue.withValues(alpha: 0.45)
                : baseBorder,
          ),
          boxShadow: _hovered && !isDark
              ? const [
                  BoxShadow(
                    color: Color(0x140F172A),
                    blurRadius: 20,
                    offset: Offset(0, 8),
                  ),
                ]
              : AppShadows.card(theme.brightness),
        ),
        child: widget.child,
      ),
    );
  }
}

/// Section C: 4 Benefit / Value Proposition cards.
class HomeBenefitsSection extends StatelessWidget {
  const HomeBenefitsSection({super.key});

  static const _benefits = [
    (
      icon: Icons.edit_note_rounded,
      color: AppTheme.primaryBlue,
      title: 'Easy Reporting',
      description:
          'Report campus issues through a simple and structured submission process.',
    ),
    (
      icon: Icons.track_changes_rounded,
      color: Color(0xFF0891B2),
      title: 'Real-Time Tracking',
      description:
          'Follow your complaint status and stay informed about its progress.',
    ),
    (
      icon: Icons.mark_chat_read_outlined,
      color: Color(0xFF22C55E),
      title: 'Transparent Updates',
      description:
          'View status changes, remarks, and important complaint updates.',
    ),
    (
      icon: Icons.assignment_turned_in_outlined,
      color: Color(0xFF4338CA),
      title: 'Organized Resolution',
      description:
          'Help campus administrators prioritize, assign, and resolve issues efficiently.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final headingColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final mutedColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);

    return HomeSectionShell(
      alternateBackground: true,
      child: Column(
        children: [
          const _SectionHeader(
            title: 'Your Campus Issues Deserve Attention.',
            description:
                'CampusFix brings students and campus administration together '
                'through one transparent and organized issue-management system.',
          ),
          const SizedBox(height: AppSpacing.xxl),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 960
                  ? 4
                  : constraints.maxWidth >= 600
                  ? 2
                  : 1;
              const spacing = 16.0;
              final itemWidth =
                  (constraints.maxWidth - (columns - 1) * spacing) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final item in _benefits)
                    SizedBox(
                      width: itemWidth,
                      child: _HoverSurfaceCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: item.color.withValues(
                                  alpha: isDark ? 0.2 : 0.1,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                              ),
                              child: Icon(
                                item.icon,
                                color: item.color,
                                size: 22,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              item.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: headingColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              item.description,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: mutedColor,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Section D: 4-step How It Works (horizontal timeline on desktop, vertical on mobile).
class HomeHowItWorksSection extends StatelessWidget {
  const HomeHowItWorksSection({super.key});

  static const _steps = [
    (
      number: 'Step 1',
      title: 'Report',
      description:
          'Submit your campus issue with its category, location, and description.',
      icon: Icons.report_gmailerrorred_outlined,
    ),
    (
      number: 'Step 2',
      title: 'Review',
      description: 'The administration reviews the submitted complaint.',
      icon: Icons.fact_check_outlined,
    ),
    (
      number: 'Step 3',
      title: 'Track',
      description:
          'Monitor status changes and follow updates through your dashboard.',
      icon: Icons.timeline_rounded,
    ),
    (
      number: 'Step 4',
      title: 'Resolve',
      description: 'The issue is addressed, and its resolution is recorded.',
      icon: Icons.task_alt_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final headingColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final mutedColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);
    final borderColor = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFE2E8F0);
    final surface = isDark ? const Color(0xFF1E293B) : Colors.white;

    return HomeSectionShell(
      child: Column(
        children: [
          const _SectionHeader(
            title: 'From Problem to Solution in Four Simple Steps.',
          ),
          const SizedBox(height: AppSpacing.xxl),
          LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 860;
              if (isDesktop) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < _steps.length; i++) ...[
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: surface,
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
                                    width: 36,
                                    height: 36,
                                    decoration: const BoxDecoration(
                                      color: AppTheme.primaryBlue,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      _steps[i].icon,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Text(
                                    _steps[i].number,
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: AppTheme.primaryBlue,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                _steps[i].title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: headingColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                _steps[i].description,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: mutedColor,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (i < _steps.length - 1)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: 32,
                            left: 6,
                            right: 6,
                          ),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: 20,
                            color: mutedColor,
                          ),
                        ),
                    ],
                  ],
                );
              }

              // Vertical step layout on mobile/tablet
              return Column(
                children: [
                  for (var i = 0; i < _steps.length; i++) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                color: AppTheme.primaryBlue,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _steps[i].icon,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            if (i < _steps.length - 1)
                              Container(
                                width: 2,
                                height: 32,
                                color: borderColor,
                              ),
                          ],
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: surface,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(color: borderColor),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_steps[i].number} — ${_steps[i].title}',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: headingColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _steps[i].description,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: mutedColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Section E: 10 implemented feature cards (only live capabilities).
class HomeFeaturesSection extends StatelessWidget {
  const HomeFeaturesSection({super.key});

  static const _features = [
    (
      icon: Icons.description_outlined,
      title: 'Structured Issue Reporting',
      description:
          'Submit complaints with validated titles, descriptions, categories, building names, and optional room numbers.',
    ),
    (
      icon: Icons.history_rounded,
      title: 'Complaint History',
      description:
          'Browse your personal submissions with search, status/category/location/date filters, sorting, and pagination.',
    ),
    (
      icon: Icons.track_changes_rounded,
      title: 'Status Tracking',
      description:
          'Follow every report across Pending, In Progress, and Resolved states or look up complaints directly by ID.',
    ),
    (
      icon: Icons.category_outlined,
      title: 'Issue Categories',
      description:
          'Classify problems cleanly under Wi-Fi, Electricity, Classroom, Water, Cleanliness, or Other.',
    ),
    (
      icon: Icons.location_on_outlined,
      title: 'Location-Based Reporting',
      description:
          'Pinpoint the exact campus building and room so operations staff know where to inspect.',
    ),
    (
      icon: Icons.dashboard_outlined,
      title: 'Administrative Dashboard',
      description:
          'Role-protected operations view displaying live queue counts, today’s intake, and awaiting attention totals.',
    ),
    (
      icon: Icons.assignment_ind_outlined,
      title: 'Complaint Assignment',
      description:
          'Assign, reassign, or unassign issues across verified campus administrators.',
    ),
    (
      icon: Icons.comment_outlined,
      title: 'Resolution Remarks',
      description:
          'Add progress notes and enforce mandatory resolution remarks when closing an issue.',
    ),
    (
      icon: Icons.receipt_long_outlined,
      title: 'Activity History',
      description:
          'Review timestamped status changes and administrative audit trails recorded in PostgreSQL.',
    ),
    (
      icon: Icons.analytics_outlined,
      title: 'Issue Analytics',
      description:
          'Inspect 14-day submission trends, category breakdowns, resolution rates, and location hotspots.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final headingColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final mutedColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);

    return HomeSectionShell(
      alternateBackground: true,
      child: Column(
        children: [
          const _SectionHeader(
            title: 'Everything You Need to Improve Campus Experiences.',
          ),
          const SizedBox(height: AppSpacing.xxl),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 960
                  ? 3
                  : constraints.maxWidth >= 600
                  ? 2
                  : 1;
              const spacing = 16.0;
              final itemWidth =
                  (constraints.maxWidth - (columns - 1) * spacing) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final feature in _features)
                    SizedBox(
                      width: itemWidth,
                      child: _HoverSurfaceCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppTheme.primaryBlue.withValues(
                                  alpha: isDark ? 0.2 : 0.08,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm + 2,
                                ),
                              ),
                              child: Icon(
                                feature.icon,
                                color: isDark
                                    ? const Color(0xFF93C5FD)
                                    : AppTheme.primaryBlue,
                                size: 20,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              feature.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: headingColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              feature.description,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: mutedColor,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Section F: Illustrative Complaint Tracking Preview (explicitly non-live).
class HomeTrackingPreviewSection extends StatelessWidget {
  const HomeTrackingPreviewSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final headingColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final mutedColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);
    final surface = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFE2E8F0);

    const timeline = [
      ('Submitted', 'Complaint logged with category and location.', true),
      ('Reviewed', 'Reviewed by campus operations team.', true),
      ('In Progress', 'Technician assigned for hardware inspection.', true),
      ('Resolved', 'Awaiting verification and closure remarks.', false),
    ];

    return HomeSectionShell(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 860;
          final copy = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: const Text(
                  'Illustrative Sample Preview',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF15803D),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const _SectionHeader(
                title: 'Stay Updated. Stay Informed.',
                description:
                    'Every submitted complaint has a trackable record. Check its '
                    'current status, review previous updates, and understand what '
                    'is happening with your report.',
                centered: false,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Note: The card shown here is a static illustrative preview only. '
                'Live complaints and audit history appear once you sign in.',
                style: theme.textTheme.bodySmall?.copyWith(color: mutedColor),
              ),
            ],
          );

          final previewCard = Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: borderColor),
              boxShadow: AppShadows.card(theme.brightness),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: const Text(
                        'CF-2026-001',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ),
                    Chip(
                      label: const Text('Infrastructure'),
                      visualDensity: VisualDensity.compact,
                    ),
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
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Classroom Projector Not Working',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: headingColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Location: Academic Block • Sample Preview',
                  style: theme.textTheme.bodySmall?.copyWith(color: mutedColor),
                ),
                const SizedBox(height: AppSpacing.lg),
                for (var i = 0; i < timeline.length; i++) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 14,
                            height: 14,
                            margin: const EdgeInsets.only(top: 3),
                            decoration: BoxDecoration(
                              color: timeline[i].$3
                                  ? (i == 2
                                        ? AppTheme.primaryBlue
                                        : const Color(0xFF22C55E))
                                  : borderColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          if (i < timeline.length - 1)
                            Container(
                              width: 2,
                              height: 28,
                              color: timeline[i + 1].$3
                                  ? const Color(0xFF22C55E).withValues(
                                      alpha: 0.4,
                                    )
                                  : borderColor,
                            ),
                        ],
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              timeline[i].$1,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: timeline[i].$3
                                    ? headingColor
                                    : mutedColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              timeline[i].$2,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: mutedColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          );

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 5, child: copy),
                const SizedBox(width: 40),
                Expanded(flex: 6, child: previewCard),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              copy,
              const SizedBox(height: AppSpacing.xl),
              previewCard,
            ],
          );
        },
      ),
    );
  }
}

/// Section G: Student & Administrator role showcase cards.
class HomeRolesSection extends StatelessWidget {
  const HomeRolesSection({
    super.key,
    required this.onGetStarted,
    required this.onAdminSignIn,
    this.isAuthenticated = false,
    this.isVerifiedAdmin = false,
  });

  final VoidCallback onGetStarted;
  final VoidCallback onAdminSignIn;
  final bool isAuthenticated;
  final bool isVerifiedAdmin;

  @override
  Widget build(BuildContext context) {
    const studentPoints = [
      'Report campus problems.',
      'View submitted complaints.',
      'Track complaint progress.',
      'Access complaint history.',
      'Receive transparent status updates.',
    ];
    const adminPoints = [
      'Review submitted complaints.',
      'Assign complaints to administrators.',
      'Update complaint statuses.',
      'Record resolution remarks.',
      'Monitor campus issue trends.',
    ];

    final showStudent = !isAuthenticated || !isVerifiedAdmin;
    final showAdmin = !isAuthenticated || isVerifiedAdmin;

    return HomeSectionShell(
      alternateBackground: true,
      child: Column(
        children: [
          const _SectionHeader(
            title: 'One Platform. Two Connected Experiences.',
          ),
          const SizedBox(height: AppSpacing.xxl),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 780;
              final studentCard = _RoleFeatureCard(
                icon: Icons.school_rounded,
                accentColor: AppTheme.primaryBlue,
                title: 'For Students',
                points: studentPoints,
                ctaLabel: isAuthenticated
                    ? 'Open Student Workspace'
                    : 'Get Started',
                onPressed: onGetStarted,
                primaryStyle: true,
              );
              final adminCard = _RoleFeatureCard(
                icon: Icons.admin_panel_settings_rounded,
                accentColor: const Color(0xFF0F172A),
                title: 'For Administrators',
                points: adminPoints,
                ctaLabel: isAuthenticated && isVerifiedAdmin
                    ? 'Open Admin Dashboard'
                    : 'Administrator Sign In',
                onPressed: onAdminSignIn,
                primaryStyle: isAuthenticated && isVerifiedAdmin,
              );

              if (showStudent && showAdmin) {
                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: studentCard),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(child: adminCard),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    studentCard,
                    const SizedBox(height: AppSpacing.md),
                    adminCard,
                  ],
                );
              }

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: showAdmin ? adminCard : studentCard,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RoleFeatureCard extends StatelessWidget {
  const _RoleFeatureCard({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.points,
    required this.ctaLabel,
    required this.onPressed,
    required this.primaryStyle,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final List<String> points;
  final String ctaLabel;
  final VoidCallback onPressed;
  final bool primaryStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final headingColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final effectiveAccent = isDark && !primaryStyle
        ? const Color(0xFF38BDF8)
        : accentColor;

    return _HoverSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: effectiveAccent.withValues(alpha: isDark ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, color: effectiveAccent, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: headingColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final point in points) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: Color(0xFF22C55E),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    point,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: headingColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          const SizedBox(height: AppSpacing.md),
          if (primaryStyle)
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
              ),
              onPressed: onPressed,
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: Text(ctaLabel),
            )
          else
            OutlinedButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.shield_outlined, size: 18),
              label: Text(ctaLabel),
            ),
        ],
      ),
    );
  }
}

/// Section H: About CampusFix.
class HomeAboutSection extends StatelessWidget {
  const HomeAboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final mutedColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);

    return HomeSectionShell(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Column(
            children: [
              const _SectionHeader(
                title: 'Making Campus Problem-Solving More Organized.',
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'CampusFix is designed to simplify communication between students '
                'and campus administration. By bringing issue reporting, tracking, '
                'and resolution management into one platform, it helps create a '
                'more transparent and accountable campus environment.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontSize: 16,
                  height: 1.65,
                  color: mutedColor,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Our goal is simple: make it easier to raise concerns, easier to '
                'track progress, and easier to work toward better campus facilities.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontSize: 16,
                  height: 1.65,
                  color: mutedColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Section I: Final Call to Action banner.
class HomeFinalCtaSection extends StatelessWidget {
  const HomeFinalCtaSection({
    super.key,
    required this.onReportFirstIssue,
    required this.onSignIn,
    this.isAuthenticated = false,
    this.isVerifiedAdmin = false,
  });

  final VoidCallback onReportFirstIssue;
  final VoidCallback onSignIn;
  final bool isAuthenticated;
  final bool isVerifiedAdmin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return HomeSectionShell(
      alternateBackground: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 44),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF1D4ED8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: Column(
          children: [
            Text(
              'See a Problem? Be Part of the Solution.',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Text(
                'Your feedback can help make campus life better. Report an issue, '
                'follow its progress, and contribute to a more responsive campus community.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.88),
                  height: 1.55,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF22C55E),
                    foregroundColor: const Color(0xFF052E16),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 16,
                    ),
                  ),
                  onPressed: onReportFirstIssue,
                  icon: Icon(
                    isAuthenticated && isVerifiedAdmin
                        ? Icons.admin_panel_settings_outlined
                        : Icons.add_circle_outline_rounded,
                    size: 20,
                  ),
                  label: Text(
                    isAuthenticated && isVerifiedAdmin
                        ? 'Open Admin Dashboard'
                        : isAuthenticated
                        ? 'Report an Issue'
                        : 'Report Your First Issue',
                  ),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 16,
                    ),
                  ),
                  onPressed: onSignIn,
                  icon: Icon(
                    isAuthenticated
                        ? Icons.dashboard_rounded
                        : Icons.login_rounded,
                    size: 18,
                  ),
                  label: Text(
                    isAuthenticated && isVerifiedAdmin
                        ? 'Operations Workspace'
                        : isAuthenticated
                        ? 'Student Dashboard'
                        : 'Sign In to CampusFix',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Section J: Clean footer with brand, quick section links, and account actions.
class HomeFooterSection extends StatelessWidget {
  const HomeFooterSection({
    super.key,
    required this.onHomeTap,
    required this.onFeaturesTap,
    required this.onHowItWorksTap,
    required this.onAboutTap,
    required this.onSignInTap,
    required this.onGetStartedTap,
    this.isAuthenticated = false,
    this.isVerifiedAdmin = false,
    this.onLogoutTap,
    this.onCollegesTap,
    this.onRegisterCollegeTap,
  });

  final VoidCallback onHomeTap;
  final VoidCallback onFeaturesTap;
  final VoidCallback onHowItWorksTap;
  final VoidCallback onAboutTap;
  final VoidCallback onSignInTap;
  final VoidCallback onGetStartedTap;
  final bool isAuthenticated;
  final bool isVerifiedAdmin;
  final VoidCallback? onLogoutTap;
  final VoidCallback? onCollegesTap;
  final VoidCallback? onRegisterCollegeTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final mutedColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);
    final headingColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final borderColor = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFE2E8F0);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF090E1A) : Colors.white,
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: 40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 720;
                    final brandCol = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CampusFixLogo(iconSize: 34),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'CampusFix — Report. Track. Resolve.',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: headingColor,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 360),
                          child: Text(
                            'Centralized campus issue reporting and transparent '
                            'resolution management for students and administrators.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: mutedColor,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    );

                    final linksCol = _FooterLinkColumn(
                      title: 'Quick Links',
                      links: [
                        ('Home', onHomeTap),
                        ('Features', onFeaturesTap),
                        ('How It Works', onHowItWorksTap),
                        ('About', onAboutTap),
                        if (onCollegesTap != null)
                          ('Connected Colleges', onCollegesTap!),
                        if (onRegisterCollegeTap != null)
                          ('Register Your College', onRegisterCollegeTap!),
                      ],
                    );

                    final accountCol = _FooterLinkColumn(
                      title: 'Account',
                      links: [
                        if (isAuthenticated && isVerifiedAdmin) ...[
                          ('Admin Dashboard', onSignInTap),
                          if (onLogoutTap != null) ('Logout', onLogoutTap!),
                        ] else if (isAuthenticated) ...[
                          ('Student Dashboard', onSignInTap),
                          ('Report an Issue', onGetStartedTap),
                          if (onLogoutTap != null) ('Logout', onLogoutTap!),
                        ] else ...[
                          ('Student Sign In', onSignInTap),
                          ('Create Account', onGetStartedTap),
                        ],
                      ],
                    );

                    if (isWide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: brandCol),
                          const SizedBox(width: AppSpacing.xl),
                          Expanded(child: linksCol),
                          const SizedBox(width: AppSpacing.xl),
                          Expanded(child: accountCol),
                        ],
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        brandCol,
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: linksCol),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(child: accountCol),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xl),
                const Divider(),
                const SizedBox(height: AppSpacing.md),
                Text(
                  '© 2026 CampusFix. All rights reserved.',
                  style: theme.textTheme.bodySmall?.copyWith(color: mutedColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterLinkColumn extends StatelessWidget {
  const _FooterLinkColumn({
    required this.title,
    required this.links,
  });

  final String title;
  final List<(String, VoidCallback)> links;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final headingColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            color: headingColor,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final link in links)
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 4),
              minimumSize: const Size(0, 36),
              alignment: Alignment.centerLeft,
            ),
            onPressed: link.$2,
            child: Text(link.$1),
          ),
      ],
    );
  }
}
