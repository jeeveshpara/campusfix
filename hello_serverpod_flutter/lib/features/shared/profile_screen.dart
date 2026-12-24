// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/stat_card.dart';
import '../../state/campus_issue_controller.dart';

/// Shared Profile screen displaying role overview and live workspace metrics.
/// Real identity fields load from `serverpod_auth_idp` once M3 is implemented.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.controller,
    required this.onBackToLanding,
  });

  final CampusIssueController controller;
  final VoidCallback onBackToLanding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final isAdmin = controller.role == AppRole.admin;
    final summary = controller.summary;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text('Profile', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Workspace identity and activity overview.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            const DependencyNoticeBanner(
              title: 'Account profile pending Milestone 3',
              message:
                  'Authenticated name, campus email, and role claims will load '
                  'from serverpod_auth_idp once authentication is enabled.',
              icon: Icons.badge_outlined,
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 520;
                    final avatar = CircleAvatar(
                      radius: 34,
                      backgroundColor: isAdmin
                          ? scheme.secondaryContainer
                          : scheme.primaryContainer,
                      child: Icon(
                        isAdmin
                            ? Icons.admin_panel_settings_rounded
                            : Icons.school_rounded,
                        size: 32,
                        color: isAdmin ? scheme.secondary : scheme.primary,
                      ),
                    );
                    final info = Column(
                      crossAxisAlignment: isNarrow
                          ? CrossAxisAlignment.center
                          : CrossAxisAlignment.start,
                      children: [
                        Text(
                          isAdmin
                              ? 'Admin Workspace (Preview)'
                              : 'Student Workspace (Preview)',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Not signed in — guest workspace session',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Chip(
                          avatar: Icon(
                            isAdmin
                                ? Icons.shield_outlined
                                : Icons.person_outline_rounded,
                            size: 16,
                          ),
                          label: Text(
                            isAdmin
                                ? 'Role: Admin (UI Preview)'
                                : 'Role: Student',
                          ),
                        ),
                      ],
                    );

                    final action = OutlinedButton.icon(
                      onPressed: onBackToLanding,
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Switch Portal / Auth UI'),
                    );

                    if (isNarrow) {
                      return Column(
                        children: [
                          avatar,
                          const SizedBox(height: AppSpacing.md),
                          info,
                          const SizedBox(height: AppSpacing.md),
                          SizedBox(width: double.infinity, child: action),
                        ],
                      );
                    }

                    return Row(
                      children: [
                        avatar,
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(child: info),
                        action,
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Workspace Activity (Live PostgreSQL Data)',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 680 ? 3 : 1;
                const spacing = 12.0;
                final width =
                    (constraints.maxWidth - (columns - 1) * spacing) / columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    SizedBox(
                      width: width,
                      child: StatCard(
                        label: 'Complaints Loaded',
                        value: '${summary.total}',
                        icon: Icons.assignment_outlined,
                        accentColor: scheme.primary,
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: StatCard(
                        label: 'Pending / Active',
                        value: '${summary.pending + summary.inProgress}',
                        icon: Icons.timelapse_rounded,
                        accentColor: IssueConstants.statusColor(
                          IssueConstants.statusPending,
                          brightness,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: StatCard(
                        label: 'Resolved',
                        value: '${summary.resolved}',
                        icon: Icons.check_circle_outline_rounded,
                        accentColor: IssueConstants.statusColor(
                          IssueConstants.statusResolved,
                          brightness,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
