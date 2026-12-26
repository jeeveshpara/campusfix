// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:campusfix_client/campusfix_client.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../data/auth_gateway.dart';

/// Public Connected Colleges Directory (`/colleges`) showing how many college
/// campuses are connected to CampusFix, with direct portal links and a link to
/// onboard a new college at `/college/register`.
class CollegesDirectoryScreen extends StatefulWidget {
  const CollegesDirectoryScreen({
    super.key,
    required this.authGateway,
    required this.onOpenCollegeRegister,
    required this.onOpenCampusPortal,
    required this.onOpenCampusStudentRegister,
    required this.onBackToHome,
  });

  final CampusAuthGateway authGateway;
  final VoidCallback onOpenCollegeRegister;
  final ValueChanged<String> onOpenCampusPortal;
  final ValueChanged<String> onOpenCampusStudentRegister;
  final VoidCallback onBackToHome;

  @override
  State<CollegesDirectoryScreen> createState() =>
      _CollegesDirectoryScreenState();
}

class _CollegesDirectoryScreenState extends State<CollegesDirectoryScreen> {
  final _searchController = TextEditingController();
  List<TenantPublicConfig> _campuses = const [];
  bool _loading = true;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadCampuses();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCampuses() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await widget.authGateway.listActiveCampuses();
      if (!mounted) return;
      setState(() {
        _campuses = list;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = widget.authGateway.friendlyAuthError(error);
        _loading = false;
      });
    }
  }

  List<TenantPublicConfig> get _filteredCampuses {
    final needle = _query.trim().toLowerCase();
    if (needle.isEmpty) return _campuses;
    return _campuses.where((c) {
      return c.name.toLowerCase().contains(needle) ||
          c.slug.toLowerCase().contains(needle) ||
          c.allowedEmailDomains.any((d) => d.toLowerCase().contains(needle));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final filtered = _filteredCampuses;
    final isNarrowScreen = MediaQuery.sizeOf(context).width < 520;
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to CampusFix Home',
          onPressed: widget.onBackToHome,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const CampusFixLogo(iconSize: 28),
        actions: [
          IconButton(
            tooltip: 'Refresh connected colleges',
            onPressed: _loading ? null : _loadCampuses,
            icon: const Icon(Icons.refresh_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: FilledButton.icon(
              key: const ValueKey('colleges-register-college-cta'),
              style: isNarrowScreen
                  ? FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    )
                  : null,
              onPressed: widget.onOpenCollegeRegister,
              icon: const Icon(Icons.add_business_rounded, size: 18),
              label: Text(
                isNarrowScreen ? 'Register' : 'Register Your College',
              ),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.maxContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Card(
                  color: scheme.primaryContainer.withValues(alpha: 0.35),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isNarrow = constraints.maxWidth < 640;
                        final summary = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CAMPUSFIX NETWORK',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.primary,
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Connected College Campuses',
                              style: theme.textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Browse every active college running CampusFix, open a campus portal, or onboard a new college.',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        );
                        final counter = Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surface,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            border: Border.all(color: scheme.outlineVariant),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (disableMotion)
                                Text(
                                  '${_campuses.length}',
                                  key: const ValueKey(
                                    'connected-colleges-count',
                                  ),
                                  style: theme.textTheme.displaySmall?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                )
                              else
                                TweenAnimationBuilder<double>(
                                  tween: Tween(
                                    begin: 0,
                                    end: _campuses.length.toDouble(),
                                  ),
                                  duration: const Duration(milliseconds: 340),
                                  curve: Curves.easeOutCubic,
                                  builder: (_, val, _) => Text(
                                    '${val.round()}',
                                    key: const ValueKey(
                                      'connected-colleges-count',
                                    ),
                                    style: theme.textTheme.displaySmall
                                        ?.copyWith(
                                          color: scheme.primary,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ),
                              Text(
                                _campuses.length == 1
                                    ? 'College Connected'
                                    : 'Colleges Connected',
                                style: theme.textTheme.labelLarge,
                              ),
                            ],
                          ),
                        );

                        if (isNarrow) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              summary,
                              const SizedBox(height: AppSpacing.md),
                              counter,
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: summary),
                            const SizedBox(width: AppSpacing.lg),
                            counter,
                          ],
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: const InputDecoration(
                    labelText: 'Search connected colleges',
                    hintText:
                        'Search by institution name, /c/slug, or email domain...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (_loading)
                  const LoadingView(message: 'Loading connected campuses...')
                else if (_error != null)
                  ErrorStateView(message: _error!, onRetry: _loadCampuses)
                else if (filtered.isEmpty)
                  EmptyStateView(
                    icon: Icons.school_outlined,
                    title: 'No matching college campuses',
                    message: _query.trim().isEmpty
                        ? 'No campuses have connected yet. Register your college to launch the first portal.'
                        : 'No active college matched "$_query".',
                    actionLabel: 'Register Your College',
                    onAction: widget.onOpenCollegeRegister,
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 920 ? 2 : 1;
                      final cardWidth = cols == 1
                          ? constraints.maxWidth
                          : (constraints.maxWidth - AppSpacing.md) / 2;
                      return Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.md,
                        children: [
                          for (final campus in filtered)
                            SizedBox(
                              width: cardWidth,
                              child: _CollegeCampusCard(
                                campus: campus,
                                onOpenPortal: () =>
                                    widget.onOpenCampusPortal(campus.slug),
                                onRegisterStudent: () =>
                                    widget.onOpenCampusStudentRegister(
                                      campus.slug,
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
        ),
      ),
    );
  }
}

class _CollegeCampusCard extends StatelessWidget {
  const _CollegeCampusCard({
    required this.campus,
    required this.onOpenPortal,
    required this.onRegisterStudent,
  });

  final TenantPublicConfig campus;
  final VoidCallback onOpenPortal;
  final VoidCallback onRegisterStudent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final restrictedDomains = campus.requireDomainMatch
        ? campus.allowedEmailDomains
        : const <String>[];

    return HoverLiftCard(
      onTap: onOpenPortal,
      accentColor: scheme.primary,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Icon(
                  Icons.apartment_rounded,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(campus.name, style: theme.textTheme.titleMedium),
                    Text(
                      '/c/${campus.slug}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Chip(
                avatar: Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: scheme.primary,
                ),
                label: const Text('Connected'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: Icon(
                  restrictedDomains.isNotEmpty
                      ? Icons.verified_user_outlined
                      : Icons.public_rounded,
                  size: 16,
                ),
                label: Text(
                  restrictedDomains.isNotEmpty
                      ? 'Domain: ${restrictedDomains.map((d) => '@$d').join(', ')}'
                      : 'Open student registration',
                ),
              ),
              Chip(
                avatar: const Icon(Icons.location_city_outlined, size: 16),
                label: Text('${campus.buildings.length} buildings'),
              ),
              Chip(
                avatar: const Icon(Icons.category_outlined, size: 16),
                label: Text('${campus.categories.length} categories'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: onOpenPortal,
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('Open Campus Portal'),
              ),
              OutlinedButton.icon(
                onPressed: onRegisterStudent,
                icon: const Icon(Icons.person_add_alt_1_outlined, size: 16),
                label: const Text('Student Signup'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
