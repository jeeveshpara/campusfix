// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:campusfix_client/campusfix_client.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../data/auth_gateway.dart';
import '../auth/admin_login_screen.dart';
import '../auth/login_screen.dart';
import '../auth/register_screen.dart';
import 'college_register_screen.dart';
import 'colleges_directory_screen.dart';
import 'home_hero_section.dart';
import 'home_sections.dart';

/// Polished, responsive CampusFix SaaS homepage with sticky navigation,
/// smooth section scrolling, and direct integration into Student & Admin
/// Serverpod auth flows.
class CampusFixHomePage extends StatefulWidget {
  const CampusFixHomePage({
    super.key,
    required this.authGateway,
    required this.isAuthenticated,
    this.isVerifiedAdmin = false,
    this.isOperationsStaff = false,
    this.activeCampus,
    required this.onAuthenticated,
    required this.onEnterWorkspace,
    required this.onOpenSubmitIssue,
    this.onLogout,
    this.onOpenStudentLogin,
    this.onOpenRegister,
    this.onOpenAdminLogin,
    this.onOpenCollegesDirectory,
    this.onOpenCollegeRegister,
    required this.onToggleTheme,
    required this.isDark,
  });

  final CampusAuthGateway authGateway;
  final bool isAuthenticated;
  final bool isVerifiedAdmin;
  final bool isOperationsStaff;
  final TenantPublicConfig? activeCampus;
  final Future<void> Function(AppRole requestedRole, {bool openSubmit})
  onAuthenticated;
  final ValueChanged<AppRole> onEnterWorkspace;
  final VoidCallback onOpenSubmitIssue;
  final Future<void> Function()? onLogout;
  final VoidCallback? onOpenStudentLogin;
  final VoidCallback? onOpenRegister;
  final VoidCallback? onOpenAdminLogin;
  final VoidCallback? onOpenCollegesDirectory;
  final VoidCallback? onOpenCollegeRegister;
  final VoidCallback onToggleTheme;
  final bool isDark;

  @override
  State<CampusFixHomePage> createState() => _CampusFixHomePageState();
}

class _CampusFixHomePageState extends State<CampusFixHomePage> {
  final _scrollController = ScrollController();
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  final _howItWorksKey = GlobalKey();
  final _featuresKey = GlobalKey();
  final _aboutKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _scrollToTop() async {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (!_scrollController.hasClients) return;
    if (reducedMotion) {
      _scrollController.jumpTo(0);
    } else {
      await _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _scrollToSection(GlobalKey key) async {
    final targetContext = key.currentContext;
    if (targetContext == null) return;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    await Scrollable.ensureVisible(
      targetContext,
      duration: reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      alignment: 0.04,
    );
  }

  bool get _isStaff => widget.isOperationsStaff || widget.isVerifiedAdmin;

  void _openStudentLogin({bool openSubmitAfterAuth = false}) {
    if (!openSubmitAfterAuth && widget.onOpenStudentLogin != null) {
      widget.onOpenStudentLogin!();
      return;
    }
    SystemNavigator.routeInformationUpdated(uri: Uri(path: '/login'));
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: '/login'),
            builder: (_) => LoginScreen(
              authGateway: widget.authGateway,
              onAuthenticated: (role) async {
                await widget.onAuthenticated(
                  role,
                  openSubmit: openSubmitAfterAuth,
                );
                if (mounted && Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
              },
            ),
          ),
        )
        .then((_) {
          if (mounted) {
            SystemNavigator.routeInformationUpdated(
              uri: Uri(path: '/'),
              replace: true,
            );
          }
        });
  }

  void _openAdminLogin() {
    if (widget.isAuthenticated) {
      widget.onEnterWorkspace(AppRole.admin);
      return;
    }
    if (widget.onOpenAdminLogin != null) {
      widget.onOpenAdminLogin!();
      return;
    }
    SystemNavigator.routeInformationUpdated(uri: Uri(path: '/admin'));
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: '/admin'),
            builder: (_) => AdminLoginScreen(
              authGateway: widget.authGateway,
              onAdminAuthenticated: () async {
                await widget.onAuthenticated(AppRole.admin);
                if (mounted && Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
              },
              onSwitchToStudentLogin: () {
                SystemNavigator.routeInformationUpdated(
                  uri: Uri(path: '/login'),
                  replace: true,
                );
                Navigator.of(context).pushReplacement(
                  buildStudentLoginRoute(
                    authGateway: widget.authGateway,
                    settings: const RouteSettings(name: '/login'),
                    onStudentAuthenticated: () async {
                      await widget.onAuthenticated(AppRole.student);
                      if (mounted && Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                );
              },
            ),
          ),
        )
        .then((_) {
          if (mounted) {
            SystemNavigator.routeInformationUpdated(
              uri: Uri(path: '/'),
              replace: true,
            );
          }
        });
  }

  void _openCollegesDirectory() {
    if (widget.onOpenCollegesDirectory != null) {
      widget.onOpenCollegesDirectory!();
      return;
    }
    SystemNavigator.routeInformationUpdated(uri: Uri(path: '/colleges'));
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/colleges'),
        builder: (_) => CollegesDirectoryScreen(
          authGateway: widget.authGateway,
          onOpenCollegeRegister: _openCollegeRegister,
          onOpenCampusPortal: (_) => Navigator.of(context).pop(),
          onOpenCampusStudentRegister: (_) {
            Navigator.of(context).pop();
            _openRegister();
          },
          onBackToHome: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  void _openCollegeRegister() {
    if (widget.onOpenCollegeRegister != null) {
      widget.onOpenCollegeRegister!();
      return;
    }
    SystemNavigator.routeInformationUpdated(
      uri: Uri(path: '/college/register'),
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/college/register'),
        builder: (_) => CollegeRegisterScreen(
          authGateway: widget.authGateway,
          onCollegeProvisioned: () async {
            await widget.onAuthenticated(AppRole.admin);
            if (mounted && Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
          },
          onOpenCollegesDirectory: _openCollegesDirectory,
          onBackToHome: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  void _openRegister() {
    if (widget.isAuthenticated) {
      widget.onEnterWorkspace(AppRole.student);
      return;
    }
    if (widget.onOpenRegister != null) {
      widget.onOpenRegister!();
      return;
    }
    SystemNavigator.routeInformationUpdated(uri: Uri(path: '/register'));
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: '/register'),
            builder: (_) => RegisterScreen(
              authGateway: widget.authGateway,
              onAuthenticated: () async {
                await widget.onAuthenticated(AppRole.student);
                if (mounted && Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
              },
              onSwitchToSignIn: () {
                SystemNavigator.routeInformationUpdated(
                  uri: Uri(path: '/login'),
                  replace: true,
                );
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    settings: const RouteSettings(name: '/login'),
                    builder: (_) => LoginScreen(
                      authGateway: widget.authGateway,
                      onAuthenticated: (role) async {
                        await widget.onAuthenticated(role);
                        if (mounted && Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        }
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        )
        .then((_) {
          if (mounted) {
            SystemNavigator.routeInformationUpdated(
              uri: Uri(path: '/'),
              replace: true,
            );
          }
        });
  }

  void _handlePrimaryWorkspaceAction() {
    if (widget.isAuthenticated) {
      if (_isStaff) {
        widget.onEnterWorkspace(AppRole.admin);
      } else {
        widget.onOpenSubmitIssue();
      }
      return;
    }
    _openStudentLogin(openSubmitAfterAuth: true);
  }

  void _handleDashboardAction() {
    widget.onEnterWorkspace(_isStaff ? AppRole.admin : AppRole.student);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final navBg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFE2E8F0);

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: _HomeMobileDrawer(
        isAuthenticated: widget.isAuthenticated,
        isVerifiedAdmin: _isStaff,
        onHomeTap: () {
          Navigator.of(context).pop();
          _scrollToTop();
        },
        onHowItWorksTap: () {
          Navigator.of(context).pop();
          _scrollToSection(_howItWorksKey);
        },
        onFeaturesTap: () {
          Navigator.of(context).pop();
          _scrollToSection(_featuresKey);
        },
        onAboutTap: () {
          Navigator.of(context).pop();
          _scrollToSection(_aboutKey);
        },
        onCollegesTap: () {
          Navigator.of(context).pop();
          _openCollegesDirectory();
        },
        onRegisterCollegeTap: () {
          Navigator.of(context).pop();
          _openCollegeRegister();
        },
        onSignInTap: () {
          Navigator.of(context).pop();
          widget.isAuthenticated
              ? _handleDashboardAction()
              : _openStudentLogin();
        },
        onGetStartedTap: () {
          Navigator.of(context).pop();
          widget.isAuthenticated
              ? _handlePrimaryWorkspaceAction()
              : _openRegister();
        },
        onAdminSignInTap: () {
          Navigator.of(context).pop();
          _openAdminLogin();
        },
        onLogoutTap: widget.onLogout == null
            ? null
            : () {
                Navigator.of(context).pop();
                widget.onLogout!();
              },
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Sticky top SaaS navigation bar
            Container(
              height: 68,
              decoration: BoxDecoration(
                color: navBg,
                border: Border(bottom: BorderSide(color: borderColor)),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppTheme.maxContentWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isDesktopNav = constraints.maxWidth >= 860;
                        return Row(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              onTap: _scrollToTop,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: 4,
                                  horizontal: 2,
                                ),
                                child: CampusFixLogo(iconSize: 34),
                              ),
                            ),
                            if (isDesktopNav) ...[
                              const SizedBox(width: AppSpacing.xl),
                              _NavLinkButton(
                                label: 'Home',
                                onPressed: _scrollToTop,
                              ),
                              _NavLinkButton(
                                label: 'How It Works',
                                onPressed: () =>
                                    _scrollToSection(_howItWorksKey),
                              ),
                              _NavLinkButton(
                                label: 'Features',
                                onPressed: () => _scrollToSection(_featuresKey),
                              ),
                              _NavLinkButton(
                                label: 'About',
                                onPressed: () => _scrollToSection(_aboutKey),
                              ),
                              _NavLinkButton(
                                label: 'Colleges',
                                onPressed: _openCollegesDirectory,
                              ),
                              const Spacer(),
                              IconButton(
                                tooltip: widget.isDark
                                    ? 'Switch to light mode'
                                    : 'Switch to dark mode',
                                onPressed: widget.onToggleTheme,
                                icon: Icon(
                                  widget.isDark
                                      ? Icons.light_mode_rounded
                                      : Icons.dark_mode_rounded,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              if (!widget.isAuthenticated) ...[
                                TextButton(
                                  onPressed: () => _openStudentLogin(),
                                  child: const Text('Sign In'),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                              ] else if (widget.onLogout != null) ...[
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 42),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                  ),
                                  onPressed: () => widget.onLogout!(),
                                  icon: const Icon(
                                    Icons.logout_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Logout'),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                              ],
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppTheme.primaryBlue,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(0, 42),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                  ),
                                ),
                                onPressed: widget.isAuthenticated
                                    ? _handleDashboardAction
                                    : _openRegister,
                                child: Text(
                                  widget.isAuthenticated
                                      ? (_isStaff
                                            ? 'Admin Dashboard'
                                            : 'Dashboard')
                                      : 'Get Started',
                                ),
                              ),
                            ] else ...[
                              const Spacer(),
                              IconButton(
                                tooltip: widget.isDark
                                    ? 'Switch to light mode'
                                    : 'Switch to dark mode',
                                onPressed: widget.onToggleTheme,
                                icon: Icon(
                                  widget.isDark
                                      ? Icons.light_mode_rounded
                                      : Icons.dark_mode_rounded,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Open homepage menu',
                                onPressed: () =>
                                    _scaffoldKey.currentState?.openEndDrawer(),
                                icon: const Icon(Icons.menu_rounded),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),

            // Scrollable landing sections
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HomeHeroSection(
                      onReportIssue: _handlePrimaryWorkspaceAction,
                      onExploreHowItWorks: () =>
                          _scrollToSection(_howItWorksKey),
                      isAuthenticated: widget.isAuthenticated,
                      isVerifiedAdmin: _isStaff,
                    ),
                    const HomeBenefitsSection(),
                    KeyedSubtree(
                      key: _howItWorksKey,
                      child: const HomeHowItWorksSection(),
                    ),
                    KeyedSubtree(
                      key: _featuresKey,
                      child: const HomeFeaturesSection(),
                    ),
                    const HomeTrackingPreviewSection(),
                    HomeRolesSection(
                      isAuthenticated: widget.isAuthenticated,
                      isVerifiedAdmin: _isStaff,
                      onGetStarted: _openRegister,
                      onAdminSignIn: _openAdminLogin,
                    ),
                    KeyedSubtree(
                      key: _aboutKey,
                      child: const HomeAboutSection(),
                    ),
                    HomeFinalCtaSection(
                      onReportFirstIssue: _handlePrimaryWorkspaceAction,
                      onSignIn: widget.isAuthenticated
                          ? _handleDashboardAction
                          : () => _openStudentLogin(),
                      isAuthenticated: widget.isAuthenticated,
                      isVerifiedAdmin: _isStaff,
                    ),
                    HomeFooterSection(
                      onHomeTap: _scrollToTop,
                      onFeaturesTap: () => _scrollToSection(_featuresKey),
                      onHowItWorksTap: () => _scrollToSection(_howItWorksKey),
                      onAboutTap: () => _scrollToSection(_aboutKey),
                      onCollegesTap: _openCollegesDirectory,
                      onRegisterCollegeTap: _openCollegeRegister,
                      onSignInTap: widget.isAuthenticated
                          ? _handleDashboardAction
                          : () => _openStudentLogin(),
                      onGetStartedTap: widget.isAuthenticated
                          ? _handlePrimaryWorkspaceAction
                          : _openRegister,
                      isAuthenticated: widget.isAuthenticated,
                      isVerifiedAdmin: _isStaff,
                      onLogoutTap: widget.onLogout == null
                          ? null
                          : () => widget.onLogout!(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavLinkButton extends StatelessWidget {
  const _NavLinkButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: theme.colorScheme.onSurfaceVariant,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        textStyle: theme.textTheme.labelLarge,
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}

class _HomeMobileDrawer extends StatelessWidget {
  const _HomeMobileDrawer({
    required this.isAuthenticated,
    required this.isVerifiedAdmin,
    required this.onHomeTap,
    required this.onHowItWorksTap,
    required this.onFeaturesTap,
    required this.onAboutTap,
    this.onCollegesTap,
    this.onRegisterCollegeTap,
    required this.onSignInTap,
    required this.onGetStartedTap,
    required this.onAdminSignInTap,
    this.onLogoutTap,
  });

  final bool isAuthenticated;
  final bool isVerifiedAdmin;
  final VoidCallback onHomeTap;
  final VoidCallback onHowItWorksTap;
  final VoidCallback onFeaturesTap;
  final VoidCallback onAboutTap;
  final VoidCallback? onCollegesTap;
  final VoidCallback? onRegisterCollegeTap;
  final VoidCallback onSignInTap;
  final VoidCallback onGetStartedTap;
  final VoidCallback onAdminSignInTap;
  final VoidCallback? onLogoutTap;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            const Padding(
              padding: EdgeInsets.all(AppSpacing.sm),
              child: CampusFixLogo(showSubtitle: true, iconSize: 34),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Home'),
              onTap: onHomeTap,
            ),
            ListTile(
              leading: const Icon(Icons.timeline_rounded),
              title: const Text('How It Works'),
              onTap: onHowItWorksTap,
            ),
            ListTile(
              leading: const Icon(Icons.widgets_outlined),
              title: const Text('Features'),
              onTap: onFeaturesTap,
            ),
            ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: const Text('About'),
              onTap: onAboutTap,
            ),
            if (onCollegesTap != null)
              ListTile(
                leading: const Icon(Icons.apartment_rounded),
                title: const Text('Connected Colleges'),
                onTap: onCollegesTap,
              ),
            if (onRegisterCollegeTap != null)
              ListTile(
                leading: const Icon(Icons.add_business_rounded),
                title: const Text('Register College'),
                onTap: onRegisterCollegeTap,
              ),
            const Divider(),
            const SizedBox(height: AppSpacing.sm),
            if (!isAuthenticated) ...[
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                ),
                onPressed: onGetStartedTap,
                icon: const Icon(Icons.rocket_launch_outlined, size: 18),
                label: const Text('Get Started'),
              ),
              const SizedBox(height: AppSpacing.xs),
              OutlinedButton.icon(
                onPressed: onSignInTap,
                icon: const Icon(Icons.login_rounded, size: 18),
                label: const Text('Sign In'),
              ),
              const SizedBox(height: AppSpacing.xs),
              TextButton.icon(
                onPressed: onAdminSignInTap,
                icon: const Icon(Icons.admin_panel_settings_outlined, size: 18),
                label: const Text('Administrator Sign In'),
              ),
            ] else ...[
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                ),
                onPressed: onSignInTap,
                icon: Icon(
                  isVerifiedAdmin
                      ? Icons.admin_panel_settings_rounded
                      : Icons.dashboard_rounded,
                  size: 18,
                ),
                label: Text(
                  isVerifiedAdmin ? 'Admin Dashboard' : 'Student Dashboard',
                ),
              ),
              if (onLogoutTap != null) ...[
                const SizedBox(height: AppSpacing.xs),
                OutlinedButton.icon(
                  onPressed: onLogoutTap,
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: const Text('Logout'),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
