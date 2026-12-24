// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/brand_widgets.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// Role-based landing page introducing CampusFix portals and Auth UI screens.
class RoleLandingScreen extends StatelessWidget {
  const RoleLandingScreen({
    super.key,
    required this.onEnterWorkspace,
    required this.onToggleTheme,
    required this.isDark,
  });

  final ValueChanged<AppRole> onEnterWorkspace;
  final VoidCallback onToggleTheme;
  final bool isDark;

  void _openLogin(BuildContext context, AppRole initialRole) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(
          initialRole: initialRole,
          onContinuePreview: (role) {
            Navigator.of(context).pop();
            onEnterWorkspace(role);
          },
        ),
      ),
    );
  }

  void _openRegister(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RegisterScreen(
          onContinuePreview: () {
            Navigator.of(context).pop();
            onEnterWorkspace(AppRole.student);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 900;

            final brandPanel = Container(
              padding: EdgeInsets.all(isWide ? 48 : 28),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? const [Color(0xFF1E1B4B), Color(0xFF0E7490)]
                      : const [Color(0xFF3730A3), Color(0xFF0891B2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: isWide
                    ? MainAxisAlignment.spaceBetween
                    : MainAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const CampusFixLogo(
                        showSubtitle: true,
                        inverted: true,
                        iconSize: 40,
                      ),
                      IconButton(
                        tooltip: isDark
                            ? 'Switch to light mode'
                            : 'Switch to dark mode',
                        onPressed: onToggleTheme,
                        icon: Icon(
                          isDark
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: isWide ? 40 : 28),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          'Smart Campus Operations',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Report, track, and resolve campus issues — effortlessly.',
                        style:
                            (isWide
                                    ? theme.textTheme.displaySmall
                                    : theme.textTheme.headlineMedium)
                                ?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'One unified platform connecting students and campus '
                        'maintenance teams with real-time PostgreSQL persistence.',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      const _HeroFeatureRow(
                        icon: Icons.flash_on_rounded,
                        text: 'Fast reporting across 6 campus categories',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const _HeroFeatureRow(
                        icon: Icons.track_changes_rounded,
                        text:
                            'Visual Pending → In Progress → Resolved tracking',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const _HeroFeatureRow(
                        icon: Icons.analytics_outlined,
                        text:
                            'Actionable dashboards & location hotspot analytics',
                      ),
                    ],
                  ),
                  if (isWide) ...[
                    const SizedBox(height: 40),
                    Text(
                      'Powered by Flutter Material 3 & Serverpod 4.2',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ],
              ),
            );

            final portalPanel = Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isWide ? 48 : 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Choose your workspace',
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Jump straight into the live workspace or preview the '
                        'Milestone 3 authentication screens.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _PortalCard(
                        icon: Icons.school_rounded,
                        accentColor: scheme.primary,
                        title: 'Student Portal',
                        subtitle:
                            'Submit campus complaints, search history, and track status live.',
                        badgeLabel: 'Live Data',
                        onTap: () => onEnterWorkspace(AppRole.student),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _PortalCard(
                        icon: Icons.admin_panel_settings_rounded,
                        accentColor: scheme.secondary,
                        title: 'Admin Portal',
                        subtitle:
                            'Monitor all complaints, analytics, data tables, and M3 resolution workflows.',
                        badgeLabel: 'UI Preview',
                        onTap: () => onEnterWorkspace(AppRole.admin),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      const DependencyNoticeBanner(
                        title: 'Authentication arrives in Milestone 3',
                        message:
                            'Login, registration, and role-based access via '
                            'serverpod_auth_idp (email/password) are previewed here '
                            'as UI only.',
                        icon: Icons.verified_user_outlined,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () =>
                                  _openLogin(context, AppRole.student),
                              icon: const Icon(Icons.login_rounded, size: 18),
                              label: const Text('Sign In'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _openRegister(context),
                              icon: const Icon(
                                Icons.person_add_outlined,
                                size: 18,
                              ),
                              label: const Text('Register'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );

            if (isWide) {
              return Row(
                children: [
                  Expanded(flex: 5, child: brandPanel),
                  Expanded(flex: 6, child: portalPanel),
                ],
              );
            }

            return ListView(
              children: [
                brandPanel,
                portalPanel,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeroFeatureRow extends StatelessWidget {
  const _HeroFeatureRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: Colors.white),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.92),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _PortalCard extends StatelessWidget {
  const _PortalCard({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    required this.badgeLabel,
    required this.onTap,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final String subtitle;
  final String badgeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, color: accentColor, size: 24),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(
                              alpha: isDark ? 0.22 : 0.12,
                            ),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            badgeLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: accentColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(subtitle, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared max width container helper for standalone auth pages.
Widget buildAuthScaffold({
  required BuildContext context,
  required String title,
  required Widget child,
}) {
  return Scaffold(
    appBar: AppBar(
      title: Text(title),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(),
      ),
    ),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.compactBreakpoint - 240,
            ),
            child: child,
          ),
        ),
      ),
    ),
  );
}
