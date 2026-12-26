import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'auth/persistent_auth_storage.dart';
import 'client.dart';
import 'core/constants/issue_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/auth_gateway.dart';
import 'data/campus_issue_gateway.dart';
import 'features/auth/admin_login_screen.dart';
import 'features/auth/forgot_password_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/home/campus_fix_home_page.dart';
import 'features/home/college_register_screen.dart';
import 'features/home/colleges_directory_screen.dart';
import 'features/shell/campus_fix_shell.dart';
import 'state/campus_issue_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  AppTheme.configureFonts();
  await initializeClient();
  runApp(const MyApp());
}

enum _LandingRoute {
  home,
  studentLogin,
  register,
  forgotPassword,
  adminLogin,
  collegesDirectory,
  collegeRegister,
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.gateway,
    this.authGateway,
    this.skipLanding = false,
    this.initialAdminPortal,
    this.initialRoutePath,
  });

  final CampusIssueGateway? gateway;
  final CampusAuthGateway? authGateway;
  final bool skipLanding;
  final bool? initialAdminPortal;
  final String? initialRoutePath;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  static const _themeStorageKey = 'campusfix.theme_mode';

  late final CampusIssueController _controller;
  late final CampusAuthGateway _authGateway;
  final SecureKeyValueStorage _preferencesStorage = SecureKeyValueStorage();
  late bool _showLanding;
  late _LandingRoute _landingRoute;
  String? _campusSlug;
  int _initialStudentIndex = 0;
  String? _initialSubmitCategory;
  String? _pendingSubmitCategory;
  String? _resolvedServerUrl;
  ThemeMode _themeMode = ThemeMode.system;
  Color? _campusSeedColor;
  bool _isStaffCache = false;

  @override
  void initState() {
    super.initState();
    _controller = CampusIssueController(gateway: widget.gateway);
    _controller.addListener(_onControllerHeaderChange);
    _authGateway = widget.authGateway ?? ServerpodAuthGateway();
    _loadSavedThemeMode();
    if (isClientInitialized) {
      unawaited(_loadResolvedServerUrl());
    }
    final rawPath = widget.initialRoutePath ?? (kIsWeb ? Uri.base.path : '');
    final segments = rawPath
        .split('/')
        .map((s) => s.trim().toLowerCase())
        .where((s) => s.isNotEmpty)
        .toList();
    var routeSegment = segments.join('/');
    if (segments.length >= 2 && segments.first == 'c') {
      _campusSlug = segments[1];
      routeSegment = segments.length >= 3 ? segments.sublist(2).join('/') : '';
    }

    if (widget.initialAdminPortal == true ||
        (widget.initialAdminPortal == null && routeSegment == 'admin')) {
      _landingRoute = _LandingRoute.adminLogin;
    } else if (widget.initialAdminPortal == null &&
        routeSegment == 'colleges') {
      _landingRoute = _LandingRoute.collegesDirectory;
    } else if (widget.initialAdminPortal == null &&
        routeSegment == 'college/register') {
      _landingRoute = _LandingRoute.collegeRegister;
    } else if (widget.initialAdminPortal == null && routeSegment == 'login') {
      _landingRoute = _LandingRoute.studentLogin;
    } else if (widget.initialAdminPortal == null &&
        (routeSegment == 'register' || routeSegment == 'create-account')) {
      _landingRoute = _LandingRoute.register;
    } else if (widget.initialAdminPortal == null &&
        routeSegment == 'forgot-password') {
      _landingRoute = _LandingRoute.forgotPassword;
    } else {
      _landingRoute = _LandingRoute.home;
    }
    final forcePublicDirectory =
        _landingRoute == _LandingRoute.collegesDirectory ||
        _landingRoute == _LandingRoute.collegeRegister;
    _showLanding =
        forcePublicDirectory ||
        (!widget.skipLanding && !_authGateway.isAuthenticated);
    if (_campusSlug != null && _campusSlug!.isNotEmpty) {
      unawaited(_controller.resolveActiveCampus(slug: _campusSlug));
    } else if (widget.gateway != null || isClientInitialized) {
      unawaited(_controller.resolveActiveCampus());
    }
    if (_authGateway.isAuthenticated) {
      _syncRoleAfterSessionRestore();
    }
    if (_showLanding && _landingRoute != _LandingRoute.home) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _updateWebUrl(_pathForLandingRoute(_landingRoute), replace: true);
      });
    } else if (!_showLanding &&
        _authGateway.isAuthenticated &&
        !forcePublicDirectory) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _updateWebUrl('/', replace: true);
      });
    }
  }

  Future<void> _loadSavedThemeMode() async {
    final saved = await _preferencesStorage.get(_themeStorageKey);
    if (!mounted || saved == null) return;
    final parsed = switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    if (parsed != _themeMode) {
      setState(() => _themeMode = parsed);
    }
  }

  Future<void> _loadResolvedServerUrl() async {
    try {
      final url = await serverUrl;
      if (mounted && url.trim().isNotEmpty) {
        setState(() => _resolvedServerUrl = url.trim());
      }
    } catch (_) {}
  }

  void _openCampusFromDirectory(String slug, _LandingRoute route) {
    final normalized = slug.trim().toLowerCase();
    _campusSlug = normalized.isEmpty ? null : normalized;
    if (_campusSlug != null) {
      unawaited(_controller.resolveActiveCampus(slug: _campusSlug));
    }
    if (_authGateway.isAuthenticated &&
        route == _LandingRoute.studentLogin &&
        _controller.currentProfile?.organizationSlug?.toLowerCase() ==
            _campusSlug) {
      _enterWorkspace(
        _controller.isOperationsStaff ? AppRole.admin : AppRole.student,
      );
      return;
    }
    _setLandingRoute(route);
  }

  void _updateWebUrl(String path, {bool replace = false}) {
    SystemNavigator.routeInformationUpdated(
      uri: Uri(path: path),
      replace: replace,
    );
  }

  void _setLandingRoute(_LandingRoute route) {
    _updateWebUrl(_pathForLandingRoute(route), replace: true);
    setState(() => _landingRoute = route);
  }

  void _switchToStudentLoginFromAdmin() =>
      _setLandingRoute(_LandingRoute.studentLogin);

  void _backToHomeFromAuth() => _setLandingRoute(_LandingRoute.home);

  String _pathForLandingRoute(_LandingRoute route) {
    if (route == _LandingRoute.collegesDirectory) return '/colleges';
    if (route == _LandingRoute.collegeRegister) return '/college/register';
    final base = switch (route) {
      _LandingRoute.home => '/',
      _LandingRoute.studentLogin => '/login',
      _LandingRoute.register => '/register',
      _LandingRoute.forgotPassword => '/forgot-password',
      _LandingRoute.adminLogin => '/admin',
      _LandingRoute.collegesDirectory => '/colleges',
      _LandingRoute.collegeRegister => '/college/register',
    };
    final slug = _campusSlug;
    if (slug == null || slug.isEmpty) return base;
    return base == '/' ? '/c/$slug' : '/c/$slug$base';
  }

  Future<void> _syncRoleAfterSessionRestore() async {
    await _controller.loadIssues(targetRoleWhenVerified: AppRole.admin);
    if (!mounted) return;
    if (_controller.isUnauthorized) {
      await _authGateway.logout();
      _controller.clearSession();
      if (!mounted) return;
      setState(() => _showLanding = true);
    }
  }

  void _onControllerHeaderChange() {
    if (!mounted) return;
    final nextColor = AppTheme.parseHexColor(
      _controller.activeCampus?.primaryColorHex,
    );
    final nextStaff = _controller.isOperationsStaff;
    if (nextColor != _campusSeedColor || nextStaff != _isStaffCache) {
      setState(() {
        _campusSeedColor = nextColor;
        _isStaffCache = nextStaff;
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerHeaderChange);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleAuthenticated(
    AppRole requestedRole, {
    bool openSubmit = false,
  }) async {
    final pendingCategory = _pendingSubmitCategory;
    _pendingSubmitCategory = null;
    _controller.stopRealtimeUpdates();
    await _controller.loadIssues(targetRoleWhenVerified: requestedRole);
    if (!mounted) return;
    _updateWebUrl('/', replace: true);
    setState(() {
      _initialSubmitCategory = pendingCategory;
      _initialStudentIndex =
          (openSubmit || pendingCategory != null) &&
              !_controller.isOperationsStaff
          ? 1
          : 0;
      _landingRoute = _LandingRoute.home;
      _showLanding = false;
    });
  }

  void _enterWorkspace(
    AppRole role, {
    int studentIndex = 0,
    String? submitCategory,
  }) {
    final targetRole = (role == AppRole.admin || _controller.isOperationsStaff)
        ? AppRole.admin
        : AppRole.student;
    _controller.setRole(targetRole);
    _updateWebUrl('/', replace: true);
    setState(() {
      _initialSubmitCategory = submitCategory;
      _initialStudentIndex = targetRole == AppRole.student ? studentIndex : 0;
      _landingRoute = _LandingRoute.home;
      _showLanding = false;
    });
  }

  void _handleOpenSubmitFromHome({String? category}) {
    if (_authGateway.isAuthenticated) {
      _enterWorkspace(
        AppRole.student,
        studentIndex: 1,
        submitCategory: category,
      );
      return;
    }
    _pendingSubmitCategory = category;
    _setLandingRoute(_LandingRoute.studentLogin);
  }

  void _handleOpenAdminCategoryFromHome(String category) {
    _controller.applyQuickFilter(category: category);
    _enterWorkspace(AppRole.admin);
  }

  Future<void> _handleUpdateName(String fullName) async {
    final updated = await _authGateway.updateFullName(fullName);
    _controller.updateCurrentProfile(updated);
  }

  Future<void> _handleLogout({bool allDevices = false}) async {
    await _authGateway.logout(allDevices: allDevices);
    _controller.clearSession();
    if (!mounted) return;
    _campusSlug = null;
    _pendingSubmitCategory = null;
    _initialSubmitCategory = null;
    _updateWebUrl('/', replace: true);
    setState(() {
      _initialStudentIndex = 0;
      _landingRoute = _LandingRoute.home;
      _showLanding = true;
    });
  }

  void _backToLanding() {
    _campusSlug = _controller.currentProfile?.organizationSlug;
    _updateWebUrl('/', replace: true);
    setState(() {
      _initialStudentIndex = 0;
      _landingRoute = _LandingRoute.home;
      _showLanding = true;
    });
  }

  void _setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
    unawaited(
      _preferencesStorage.set(_themeStorageKey, switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      }),
    );
  }

  void _toggleThemeQuick() {
    _setThemeMode(
      _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _themeMode == ThemeMode.dark;

    return MaterialApp(
      title: 'CampusFix',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(seedColorOverride: _campusSeedColor),
      darkTheme: AppTheme.dark(seedColorOverride: _campusSeedColor),
      themeMode: _themeMode,
      home: _showLanding
          ? switch (_landingRoute) {
              _LandingRoute.adminLogin => AdminLoginScreen(
                authGateway: _authGateway,
                onAdminAuthenticated: () => _handleAuthenticated(AppRole.admin),
                onSwitchToStudentLogin: _switchToStudentLoginFromAdmin,
                onBackToHome: _backToHomeFromAuth,
              ),
              _LandingRoute.studentLogin => LoginScreen(
                authGateway: _authGateway,
                onAuthenticated: (role) => _handleAuthenticated(role),
                onOpenRegister: () => _setLandingRoute(_LandingRoute.register),
                onOpenForgotPassword: () =>
                    _setLandingRoute(_LandingRoute.forgotPassword),
                onBackToHome: _backToHomeFromAuth,
              ),
              _LandingRoute.register => RegisterScreen(
                authGateway: _authGateway,
                initialCampusSlug: _campusSlug,
                onAuthenticated: () => _handleAuthenticated(AppRole.student),
                onSwitchToSignIn: () =>
                    _setLandingRoute(_LandingRoute.studentLogin),
                onBackToHome: _backToHomeFromAuth,
              ),
              _LandingRoute.forgotPassword => ForgotPasswordScreen(
                authGateway: _authGateway,
                onBackToSignIn: () =>
                    _setLandingRoute(_LandingRoute.studentLogin),
                onBackToHome: _backToHomeFromAuth,
              ),
              _LandingRoute.collegesDirectory => CollegesDirectoryScreen(
                authGateway: _authGateway,
                onOpenCollegeRegister: () =>
                    _setLandingRoute(_LandingRoute.collegeRegister),
                onOpenCampusPortal: (slug) => _openCampusFromDirectory(
                  slug,
                  _LandingRoute.studentLogin,
                ),
                onOpenCampusStudentRegister: (slug) => _openCampusFromDirectory(
                  slug,
                  _LandingRoute.register,
                ),
                onBackToHome: _backToHomeFromAuth,
              ),
              _LandingRoute.collegeRegister => CollegeRegisterScreen(
                authGateway: _authGateway,
                onCollegeProvisioned: () => _handleAuthenticated(AppRole.admin),
                onOpenCollegesDirectory: () =>
                    _setLandingRoute(_LandingRoute.collegesDirectory),
                onBackToHome: _backToHomeFromAuth,
              ),
              _LandingRoute.home => CampusFixHomePage(
                authGateway: _authGateway,
                isAuthenticated: _authGateway.isAuthenticated,
                isVerifiedAdmin: _controller.isVerifiedAdmin,
                isOperationsStaff: _controller.isOperationsStaff,
                activeCampus: _controller.activeCampus,
                onAuthenticated: _handleAuthenticated,
                onEnterWorkspace: (role) => _enterWorkspace(role),
                onOpenSubmitIssue: ({category}) =>
                    _handleOpenSubmitFromHome(category: category),
                onOpenAdminCategory: _handleOpenAdminCategoryFromHome,
                onOpenStudentLogin: () {
                  _pendingSubmitCategory = null;
                  _setLandingRoute(_LandingRoute.studentLogin);
                },
                onOpenRegister: () => _setLandingRoute(_LandingRoute.register),
                onOpenForgotPassword: () =>
                    _setLandingRoute(_LandingRoute.forgotPassword),
                onOpenAdminLogin: () =>
                    _setLandingRoute(_LandingRoute.adminLogin),
                onOpenCollegesDirectory: () =>
                    _setLandingRoute(_LandingRoute.collegesDirectory),
                onOpenCollegeRegister: () =>
                    _setLandingRoute(_LandingRoute.collegeRegister),
                onLogout: () => _handleLogout(),
                onToggleTheme: _toggleThemeQuick,
                isDark: isDark,
              ),
            }
          : CampusFixShell(
              controller: _controller,
              themeMode: _themeMode,
              initialStudentIndex: _initialStudentIndex,
              initialSubmitCategory: _initialSubmitCategory,
              serverAddressLabel:
                  _resolvedServerUrl ??
                  'Configured via assets/config.json / SERVER_URL',
              onThemeModeChanged: _setThemeMode,
              onBackToLanding: _backToLanding,
              onUpdateProfileName: _authGateway.isAuthenticated
                  ? _handleUpdateName
                  : null,
              onLogout: _handleLogout,
            ),
    );
  }
}
