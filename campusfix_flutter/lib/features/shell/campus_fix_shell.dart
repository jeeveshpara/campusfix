// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:campusfix_client/campusfix_client.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/motion_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../state/campus_issue_controller.dart';
import '../admin/admin_campuses_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import '../admin/admin_issues_screen.dart';
import '../admin/admin_reports_screen.dart';
import '../admin/admin_resolution_screen.dart';
import '../admin/admin_users_screen.dart';
import '../shared/issue_detail_screen.dart';
import '../shared/profile_screen.dart';
import '../shared/settings_screen.dart';
import '../student/complaint_tracking_screen.dart';
import '../student/student_dashboard_screen.dart';
import '../student/student_history_screen.dart';
import '../student/submit_issue_screen.dart';

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.section,
    this.showInBottomBar = false,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String section;
  final bool showInBottomBar;
}

/// Adaptive SaaS shell with fixed sidebar + top bar on desktop and
/// bottom NavigationBar + compact Drawer on mobile/tablet.
class CampusFixShell extends StatefulWidget {
  const CampusFixShell({
    super.key,
    required this.controller,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.onBackToLanding,
    this.initialStudentIndex = 0,
    this.initialSubmitCategory,
    this.onUpdateProfileName,
    this.onLogout,
    this.serverAddressLabel = 'Configured via assets/config.json / SERVER_URL',
  });

  final CampusIssueController controller;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final VoidCallback onBackToLanding;
  final int initialStudentIndex;
  final String? initialSubmitCategory;
  final Future<void> Function(String fullName)? onUpdateProfileName;
  final Future<void> Function({bool allDevices})? onLogout;
  final String serverAddressLabel;

  @override
  State<CampusFixShell> createState() => _CampusFixShellState();
}

class _CampusFixShellState extends State<CampusFixShell> {
  int _studentIndex = 0;
  int _adminIndex = 0;
  bool _isLoggingOut = false;

  static const List<_NavItem> _studentItems = [
    _NavItem(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard_rounded,
      section: 'Workspace',
      showInBottomBar: true,
    ),
    _NavItem(
      label: 'Report',
      icon: Icons.add_circle_outline_rounded,
      selectedIcon: Icons.add_circle_rounded,
      section: 'Workspace',
      showInBottomBar: true,
    ),
    _NavItem(
      label: 'My Complaints',
      icon: Icons.history_outlined,
      selectedIcon: Icons.history_rounded,
      section: 'Workspace',
      showInBottomBar: true,
    ),
    _NavItem(
      label: 'Tracking',
      icon: Icons.track_changes_outlined,
      selectedIcon: Icons.track_changes_rounded,
      section: 'Workspace',
      showInBottomBar: true,
    ),
    _NavItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      section: 'Account',
    ),
    _NavItem(
      label: 'Settings',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
      section: 'Account',
    ),
  ];

  static const List<_NavItem> _adminItems = [
    _NavItem(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard_rounded,
      section: 'Management',
      showInBottomBar: true,
    ),
    _NavItem(
      label: 'All Complaints',
      icon: Icons.list_alt_outlined,
      selectedIcon: Icons.list_alt_rounded,
      section: 'Management',
      showInBottomBar: true,
    ),
    _NavItem(
      label: 'Resolution',
      icon: Icons.assignment_turned_in_outlined,
      selectedIcon: Icons.assignment_turned_in_rounded,
      section: 'Management',
      showInBottomBar: true,
    ),
    _NavItem(
      label: 'Analytics',
      icon: Icons.analytics_outlined,
      selectedIcon: Icons.analytics_rounded,
      section: 'Management',
      showInBottomBar: true,
    ),
    _NavItem(
      label: 'Users',
      icon: Icons.group_outlined,
      selectedIcon: Icons.group_rounded,
      section: 'Management',
      showInBottomBar: true,
    ),
    _NavItem(
      label: 'Campuses',
      icon: Icons.apartment_outlined,
      selectedIcon: Icons.apartment_rounded,
      section: 'Management',
    ),
    _NavItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      section: 'Account',
    ),
    _NavItem(
      label: 'Settings',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
      section: 'Account',
    ),
  ];

  static const List<_NavItem> _technicianItems = [
    _NavItem(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard_rounded,
      section: 'Department Queue',
      showInBottomBar: true,
    ),
    _NavItem(
      label: 'All Complaints',
      icon: Icons.list_alt_outlined,
      selectedIcon: Icons.list_alt_rounded,
      section: 'Department Queue',
      showInBottomBar: true,
    ),
    _NavItem(
      label: 'Resolution',
      icon: Icons.assignment_turned_in_outlined,
      selectedIcon: Icons.assignment_turned_in_rounded,
      section: 'Department Queue',
      showInBottomBar: true,
    ),
    _NavItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      section: 'Account',
    ),
    _NavItem(
      label: 'Settings',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
      section: 'Account',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _studentIndex = widget.initialStudentIndex;
    widget.controller.addListener(_onControllerRealtimeEvent);
    if (!widget.controller.isLoading && !widget.controller.hasLoaded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            !widget.controller.isLoading &&
            !widget.controller.hasLoaded) {
          widget.controller.loadIssues();
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant CampusFixShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerRealtimeEvent);
      widget.controller.addListener(_onControllerRealtimeEvent);
    }
    if (oldWidget.initialStudentIndex != widget.initialStudentIndex) {
      _studentIndex = widget.initialStudentIndex;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerRealtimeEvent);
    super.dispose();
  }

  void _onControllerRealtimeEvent() {
    final event = widget.controller.latestRealtimeEvent;
    if (event == null || !mounted) return;
    final myId = widget.controller.currentProfile?.authUserId;
    widget.controller.clearLatestRealtimeEvent(notify: false);
    if (event.actorUserId != null && event.actorUserId == myId) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      if (messenger == null) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(event.summary),
          action: event.issue.id != null
              ? SnackBarAction(
                  label: 'View',
                  onPressed: () => _openIssueDetail(event.issue),
                )
              : null,
        ),
      );
    });
  }

  Future<void> _showLiveFeedSheet() async {
    final events = widget.controller.recentRealtimeEvents;
    final connected = widget.controller.isRealtimeConnected;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final scheme = theme.colorScheme;
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    connected
                        ? Icons.wifi_tethering_rounded
                        : Icons.wifi_tethering_off_rounded,
                    color: connected ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      connected
                          ? 'Live Updates Connected'
                          : 'Live Updates Paused',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    '${events.length} recent',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (events.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Text(
                    'No live updates received yet in this session.',
                    style: theme.textTheme.bodyMedium,
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: events.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final e = events[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: scheme.primaryContainer,
                          child: Icon(
                            Icons.bolt_rounded,
                            color: scheme.onPrimaryContainer,
                            size: 18,
                          ),
                        ),
                        title: Text(e.summary),
                        subtitle: Text(
                          '${e.eventType} • ${IssueConstants.formatTimestamp(e.timestamp)}',
                        ),
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          _openIssueDetail(e.issue);
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openIssueById(int issueId) async {
    try {
      final detail = await widget.controller.fetchIssueDetail(issueId);
      if (mounted) _openIssueDetail(detail.issue);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.controller.friendlyErrorMessage(error))),
      );
    }
  }

  void _openIssueDetail(CampusIssue issue) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => IssueDetailScreen(
          issue: issue,
          role: widget.controller.role,
          controller: widget.controller,
        ),
      ),
    );
  }

  void _switchRole(AppRole role) {
    if (widget.controller.role == role) return;
    widget.controller.setRole(role);
    setState(() {
      _studentIndex = 0;
      _adminIndex = 0;
    });
  }

  void _selectIndex(int index) {
    setState(() {
      if (widget.controller.role == AppRole.admin) {
        _adminIndex = index;
      } else {
        _studentIndex = index;
      }
    });
  }

  void _toggleLightDark() {
    final isCurrentlyDark = Theme.of(context).brightness == Brightness.dark;
    widget.onThemeModeChanged(
      isCurrentlyDark ? ThemeMode.light : ThemeMode.dark,
    );
  }

  Future<void> _triggerLogout() async {
    final logout = widget.onLogout;
    if (logout == null || _isLoggingOut) return;
    setState(() => _isLoggingOut = true);
    try {
      await logout();
    } finally {
      if (mounted) setState(() => _isLoggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final isAdmin = widget.controller.role == AppRole.admin;
        final isVerifiedAdmin = widget.controller.isVerifiedAdmin;
        final isTechnician = widget.controller.isTechnician;
        final isOperationsStaff = widget.controller.isOperationsStaff;
        final isSuperAdmin = widget.controller.isSuperAdmin;
        final items = isAdmin
            ? (isTechnician && !isVerifiedAdmin
                  ? _technicianItems
                  : _adminItems)
            : _studentItems;
        final rawIndex = isAdmin ? _adminIndex : _studentIndex;
        final currentIndex = rawIndex < items.length ? rawIndex : 0;
        final currentTitle = items[currentIndex].label;
        final isDark = Theme.of(context).brightness == Brightness.dark;

        final isInitialSessionLoading =
            !widget.controller.hasLoaded &&
            widget.controller.isLoading &&
            widget.controller.currentProfile == null &&
            widget.controller.errorMessage == null;
        if (isInitialSessionLoading) {
          return const Scaffold(
            body: SafeArea(
              child: LoadingView(message: 'Loading CampusFix workspace...'),
            ),
          );
        }

        final isInitialSessionError =
            !widget.controller.hasLoaded &&
            !widget.controller.isLoading &&
            widget.controller.currentProfile == null &&
            widget.controller.errorMessage != null &&
            !widget.controller.isUnauthorized;
        if (isInitialSessionError) {
          return Scaffold(
            body: SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ErrorStateView(
                    message: widget.controller.errorMessage!,
                    onRetry: () => widget.controller.loadIssues(
                      targetRoleWhenVerified: AppRole.admin,
                    ),
                  ),
                  if (widget.onLogout != null)
                    TextButton.icon(
                      onPressed: _isLoggingOut ? null : _triggerLogout,
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Sign Out'),
                    ),
                ],
              ),
            ),
          );
        }

        final body = isAdmin
            ? (!isOperationsStaff
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.xl),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.gpp_maybe_outlined,
                                    size: 48,
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  Text(
                                    'Administrator Access Required',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    'Only authenticated accounts with verified '
                                    'ADMIN authorization can view admin dashboards, '
                                    'assign complaints, or change statuses.',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 8,
                                    alignment: WrapAlignment.center,
                                    children: [
                                      FilledButton.icon(
                                        onPressed: () =>
                                            _switchRole(AppRole.student),
                                        icon: const Icon(
                                          Icons.school_outlined,
                                          size: 18,
                                        ),
                                        label: const Text('Return to Student'),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: widget.onBackToLanding,
                                        icon: const Icon(
                                          Icons.login_rounded,
                                          size: 18,
                                        ),
                                        label: const Text('Sign In'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  : AnimatedFadeIndexedStack(
                      index: currentIndex,
                      children: isTechnician && !isVerifiedAdmin
                          ? [
                              AdminDashboardScreen(
                                controller: widget.controller,
                                onOpenQueue: () => _selectIndex(1),
                                onIssueTap: _openIssueDetail,
                                onOpenIssueById: _openIssueById,
                              ),
                              AdminIssuesScreen(
                                controller: widget.controller,
                                onIssueTap: _openIssueDetail,
                              ),
                              AdminResolutionScreen(
                                controller: widget.controller,
                                onIssueTap: _openIssueDetail,
                              ),
                              ProfileScreen(
                                controller: widget.controller,
                                onBackToLanding: widget.onBackToLanding,
                                onUpdateName: widget.onUpdateProfileName,
                                onLogout: widget.onLogout,
                              ),
                              SettingsScreen(
                                themeMode: widget.themeMode,
                                onThemeModeChanged: widget.onThemeModeChanged,
                                serverAddressLabel: widget.serverAddressLabel,
                                controller: widget.controller,
                              ),
                            ]
                          : [
                              AdminDashboardScreen(
                                controller: widget.controller,
                                onOpenQueue: () => _selectIndex(1),
                                onIssueTap: _openIssueDetail,
                                onOpenIssueById: _openIssueById,
                              ),
                              AdminIssuesScreen(
                                controller: widget.controller,
                                onIssueTap: _openIssueDetail,
                              ),
                              AdminResolutionScreen(
                                controller: widget.controller,
                                onIssueTap: _openIssueDetail,
                              ),
                              AdminReportsScreen(
                                controller: widget.controller,
                                onOpenQueue: () => _selectIndex(1),
                              ),
                              AdminUsersScreen(controller: widget.controller),
                              AdminCampusesScreen(
                                controller: widget.controller,
                              ),
                              ProfileScreen(
                                controller: widget.controller,
                                onBackToLanding: widget.onBackToLanding,
                                onUpdateName: widget.onUpdateProfileName,
                                onLogout: widget.onLogout,
                              ),
                              SettingsScreen(
                                themeMode: widget.themeMode,
                                onThemeModeChanged: widget.onThemeModeChanged,
                                serverAddressLabel: widget.serverAddressLabel,
                                controller: widget.controller,
                              ),
                            ],
                    ))
            : (widget.controller.isUnauthorized
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.xl),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.lock_outline_rounded,
                                    size: 48,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  Text(
                                    'Sign In Required',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    widget.controller.errorMessage ??
                                        'Your session has expired or you are not signed in. Sign in to view and submit campus complaints.',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  FilledButton.icon(
                                    onPressed: widget.onBackToLanding,
                                    icon: const Icon(
                                      Icons.login_rounded,
                                      size: 18,
                                    ),
                                    label: const Text('Sign In'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  : AnimatedFadeIndexedStack(
                      index: _studentIndex,
                      children: [
                        StudentDashboardScreen(
                          controller: widget.controller,
                          onSubmitTap: () => _selectIndex(1),
                          onViewHistoryTap: () => _selectIndex(2),
                          onIssueTap: _openIssueDetail,
                        ),
                        SubmitIssueScreen(
                          controller: widget.controller,
                          initialCategory: widget.initialSubmitCategory,
                          onSubmitted: _openIssueDetail,
                        ),
                        StudentHistoryScreen(
                          controller: widget.controller,
                          onIssueTap: _openIssueDetail,
                          onSubmitTap: () => _selectIndex(1),
                        ),
                        ComplaintTrackingScreen(
                          controller: widget.controller,
                          onIssueTap: _openIssueDetail,
                        ),
                        ProfileScreen(
                          controller: widget.controller,
                          onBackToLanding: widget.onBackToLanding,
                          onUpdateName: widget.onUpdateProfileName,
                          onLogout: widget.onLogout,
                        ),
                        SettingsScreen(
                          themeMode: widget.themeMode,
                          onThemeModeChanged: widget.onThemeModeChanged,
                          serverAddressLabel: widget.serverAddressLabel,
                          controller: widget.controller,
                        ),
                      ],
                    ));

        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop =
                constraints.maxWidth >= AppTheme.desktopSidebarBreakpoint;

            if (isDesktop) {
              return Scaffold(
                body: Row(
                  children: [
                    if (!isAdmin || isOperationsStaff) ...[
                      _Sidebar(
                        items: items,
                        currentIndex: currentIndex,
                        role: widget.controller.role,
                        isVerifiedAdmin: isOperationsStaff,
                        isTechnician: isTechnician && !isVerifiedAdmin,
                        isSuperAdmin: isSuperAdmin,
                        isLoggingOut: _isLoggingOut,
                        onSelect: _selectIndex,
                        onBackToLanding: widget.onBackToLanding,
                        onLogout: widget.onLogout != null
                            ? _triggerLogout
                            : null,
                      ),
                      const VerticalDivider(width: 1, thickness: 1),
                    ],
                    Expanded(
                      child: Column(
                        children: [
                          _DesktopTopBar(
                            title: currentTitle,
                            role: widget.controller.role,
                            isLoading: widget.controller.isLoading,
                            isLoggingOut: _isLoggingOut,
                            isDark: isDark,
                            isRealtimeConnected:
                                widget.controller.isRealtimeConnected,
                            liveEventCount:
                                widget.controller.recentRealtimeEvents.length,
                            onOpenLiveFeed: _showLiveFeedSheet,
                            onRefresh: () => widget.controller.loadIssues(),
                            onToggleTheme: _toggleLightDark,
                            onQuickReport: isAdmin
                                ? null
                                : () => _selectIndex(1),
                            onLogout: widget.onLogout != null
                                ? _triggerLogout
                                : null,
                          ),
                          const Divider(),
                          Expanded(child: body),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            // Mobile / Tablet shell with compact Drawer + Bottom NavigationBar
            final bottomItems = items.where((i) => i.showInBottomBar).toList();
            final bottomIndex = currentIndex < bottomItems.length
                ? currentIndex
                : 0;

            return Scaffold(
              appBar: AppBar(
                title: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CampusFixLogo(iconSize: 30),
                    const SizedBox(width: 8),
                    if (constraints.maxWidth >= 460)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isAdmin
                              ? Theme.of(context).colorScheme.secondaryContainer
                              : Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          isAdmin
                              ? (isSuperAdmin
                                    ? 'SuperAdmin'
                                    : (isTechnician ? 'Technician' : 'Admin'))
                              : 'Student',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                  ],
                ),
                actions: [
                  IconButton(
                    tooltip: widget.controller.isRealtimeConnected
                        ? 'Live updates connected'
                        : 'Live notifications',
                    onPressed: _showLiveFeedSheet,
                    icon: Badge(
                      isLabelVisible:
                          widget.controller.recentRealtimeEvents.isNotEmpty,
                      label: Text(
                        '${widget.controller.recentRealtimeEvents.length}',
                      ),
                      child: Icon(
                        widget.controller.isRealtimeConnected
                            ? Icons.notifications_active_outlined
                            : Icons.notifications_none_rounded,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: isDark
                        ? 'Switch to light mode'
                        : 'Switch to dark mode',
                    onPressed: _toggleLightDark,
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh complaints',
                    onPressed: widget.controller.isLoading
                        ? null
                        : () => widget.controller.loadIssues(),
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                  if (widget.onLogout != null)
                    IconButton(
                      tooltip: 'Logout',
                      onPressed: _isLoggingOut ? null : _triggerLogout,
                      icon: const Icon(Icons.logout_rounded),
                    ),
                ],
                bottom: const PreferredSize(
                  preferredSize: Size.fromHeight(1),
                  child: Divider(),
                ),
              ),
              drawer: Drawer(
                child: SafeArea(
                  child: _SidebarContent(
                    items: items,
                    currentIndex: currentIndex,
                    role: widget.controller.role,
                    isVerifiedAdmin: isOperationsStaff,
                    isTechnician: isTechnician && !isVerifiedAdmin,
                    isSuperAdmin: isSuperAdmin,
                    isLoggingOut: _isLoggingOut,
                    onSelect: (idx) {
                      Navigator.of(context).pop();
                      _selectIndex(idx);
                    },
                    onBackToLanding: () {
                      Navigator.of(context).pop();
                      widget.onBackToLanding();
                    },
                    onLogout: widget.onLogout != null
                        ? () {
                            Navigator.of(context).pop();
                            _triggerLogout();
                          }
                        : null,
                  ),
                ),
              ),
              body: SafeArea(child: body),
              bottomNavigationBar: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color:
                          Theme.of(context).dividerTheme.color ??
                          Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                ),
                child: NavigationBarTheme(
                  data: currentIndex >= bottomItems.length
                      ? const NavigationBarThemeData(
                          indicatorColor: Colors.transparent,
                        )
                      : const NavigationBarThemeData(),
                  child: NavigationBar(
                    selectedIndex: bottomIndex,
                    onDestinationSelected: _selectIndex,
                    destinations: [
                      for (final item in bottomItems)
                        NavigationDestination(
                          icon: Icon(item.icon),
                          selectedIcon: Icon(
                            currentIndex >= bottomItems.length
                                ? item.icon
                                : item.selectedIcon,
                          ),
                          label: item.label == 'All Complaints'
                              ? 'Complaints'
                              : item.label == 'My Complaints'
                              ? 'History'
                              : item.label,
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.items,
    required this.currentIndex,
    required this.role,
    required this.isVerifiedAdmin,
    this.isTechnician = false,
    required this.isSuperAdmin,
    required this.isLoggingOut,
    required this.onSelect,
    required this.onBackToLanding,
    this.onLogout,
  });

  final List<_NavItem> items;
  final int currentIndex;
  final AppRole role;
  final bool isVerifiedAdmin;
  final bool isTechnician;
  final bool isSuperAdmin;
  final bool isLoggingOut;
  final ValueChanged<int> onSelect;
  final VoidCallback onBackToLanding;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: 256,
      child: Material(
        color: isDark ? const Color(0xFF111827) : Colors.white,
        child: SafeArea(
          child: _SidebarContent(
            items: items,
            currentIndex: currentIndex,
            role: role,
            isVerifiedAdmin: isVerifiedAdmin,
            isTechnician: isTechnician,
            isSuperAdmin: isSuperAdmin,
            isLoggingOut: isLoggingOut,
            onSelect: onSelect,
            onBackToLanding: onBackToLanding,
            onLogout: onLogout,
          ),
        ),
      ),
    );
  }
}

class _SidebarContent extends StatelessWidget {
  const _SidebarContent({
    required this.items,
    required this.currentIndex,
    required this.role,
    required this.isVerifiedAdmin,
    this.isTechnician = false,
    required this.isSuperAdmin,
    required this.isLoggingOut,
    required this.onSelect,
    required this.onBackToLanding,
    this.onLogout,
  });

  final List<_NavItem> items;
  final int currentIndex;
  final AppRole role;
  final bool isVerifiedAdmin;
  final bool isTechnician;
  final bool isSuperAdmin;
  final bool isLoggingOut;
  final ValueChanged<int> onSelect;
  final VoidCallback onBackToLanding;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isAdminMode = role == AppRole.admin && isVerifiedAdmin;
    final sections = <String>[];
    for (final item in items) {
      if (!sections.contains(item.section)) sections.add(item.section);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 14),
          child: CampusFixLogo(showSubtitle: true, iconSize: 36),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isAdminMode
                  ? scheme.secondaryContainer.withValues(alpha: 0.6)
                  : scheme.primaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                Icon(
                  isAdminMode
                      ? (isSuperAdmin
                            ? Icons.workspace_premium_rounded
                            : (isTechnician
                                  ? Icons.engineering_rounded
                                  : Icons.admin_panel_settings_rounded))
                      : Icons.school_rounded,
                  size: 18,
                  color: isAdminMode ? scheme.secondary : scheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isAdminMode
                        ? (isSuperAdmin
                              ? 'SuperAdmin Portal'
                              : (isTechnician
                                    ? 'Technician Portal'
                                    : 'Administrator Portal'))
                        : 'Student Portal',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: isAdminMode ? scheme.secondary : scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const Divider(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            children: [
              for (final section in sections) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                  child: Text(
                    section.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                for (var i = 0; i < items.length; i++)
                  if (items[i].section == section)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: _SidebarTile(
                        item: items[i],
                        selected: i == currentIndex,
                        onTap: () => onSelect(i),
                      ),
                    ),
              ],
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                leading: const Icon(Icons.home_outlined, size: 20),
                title: const Text('CampusFix Home'),
                subtitle: const Text('Return to homepage'),
                onTap: onBackToLanding,
              ),
              if (onLogout != null) ...[
                const SizedBox(height: 2),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  enabled: !isLoggingOut,
                  leading: Icon(
                    Icons.logout_rounded,
                    size: 20,
                    color: scheme.error,
                  ),
                  title: Text(
                    isLoggingOut ? 'Logging out...' : 'Logout',
                    style: TextStyle(
                      color: scheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text('End current session'),
                  onTap: isLoggingOut ? null : onLogout,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return AnimatedContainer(
      duration: disableMotion
          ? Duration.zero
          : const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: selected
            ? scheme.primaryContainer.withValues(alpha: 0.75)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Icon(
                  selected ? item.selectedIcon : item.icon,
                  size: 20,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? scheme.primary : scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopTopBar extends StatelessWidget {
  const _DesktopTopBar({
    required this.title,
    required this.role,
    required this.isLoading,
    required this.isLoggingOut,
    required this.isDark,
    required this.isRealtimeConnected,
    required this.liveEventCount,
    required this.onOpenLiveFeed,
    required this.onRefresh,
    required this.onToggleTheme,
    this.onQuickReport,
    this.onLogout,
  });

  final String title;
  final AppRole role;
  final bool isLoading;
  final bool isLoggingOut;
  final bool isDark;
  final bool isRealtimeConnected;
  final int liveEventCount;
  final VoidCallback onOpenLiveFeed;
  final VoidCallback onRefresh;
  final VoidCallback onToggleTheme;
  final VoidCallback? onQuickReport;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isAdmin = role == AppRole.admin;
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      color: isDark ? const Color(0xFF111827) : Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedSwitcher(
                  duration: disableMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  child: Text(
                    title,
                    key: ValueKey(title),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                Text(
                  isAdmin ? 'Operations workspace' : 'Student workspace',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            key: const ValueKey('desktop-live-feed-button'),
            tooltip: isRealtimeConnected
                ? 'Live updates connected'
                : 'Live updates feed',
            onPressed: onOpenLiveFeed,
            icon: Badge(
              isLabelVisible: liveEventCount > 0,
              label: Text('$liveEventCount'),
              child: Icon(
                isRealtimeConnected
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_none_rounded,
              ),
            ),
          ),
          IconButton(
            tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
            onPressed: onToggleTheme,
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
          IconButton(
            tooltip: 'Refresh complaints',
            onPressed: isLoading ? null : onRefresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
          if (onQuickReport != null) ...[
            const SizedBox(width: AppSpacing.xs),
            FilledButton.icon(
              onPressed: onQuickReport,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Report Issue'),
            ),
          ] else ...[
            const SizedBox(width: AppSpacing.xs),
            Chip(
              avatar: Icon(
                Icons.shield_outlined,
                size: 16,
                color: scheme.secondary,
              ),
              label: const Text('Operations'),
            ),
          ],
          if (onLogout != null) ...[
            const SizedBox(width: AppSpacing.xs),
            OutlinedButton.icon(
              onPressed: isLoggingOut ? null : onLogout,
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: Text(isLoggingOut ? 'Logging out...' : 'Logout'),
            ),
          ],
        ],
      ),
    );
  }
}
