// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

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
  late final CampusIssueController _controller;
  late final CampusAuthGateway _authGateway;
  late bool _showLanding;
  late _LandingRoute _landingRoute;
  int _initialStudentIndex = 0;
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _controller = CampusIssueController(gateway: widget.gateway);
    _authGateway = widget.authGateway ?? ServerpodAuthGateway();
    final rawPath = widget.initialRoutePath ?? (kIsWeb ? Uri.base.path : '');
    final initialPath = rawPath.replaceAll('/', '').toLowerCase();
    if (widget.initialAdminPortal == true ||
        (widget.initialAdminPortal == null && initialPath == 'admin')) {
      _landingRoute = _LandingRoute.adminLogin;
    } else if (widget.initialAdminPortal == null && initialPath == 'login') {
      _landingRoute = _LandingRoute.studentLogin;
    } else if (widget.initialAdminPortal == null &&
        (initialPath == 'register' || initialPath == 'create-account')) {
      _landingRoute = _LandingRoute.register;
    } else if (widget.initialAdminPortal == null &&
        initialPath == 'forgot-password') {
      _landingRoute = _LandingRoute.forgotPassword;
    } else {
      _landingRoute = _LandingRoute.home;
    }
    _showLanding = !widget.skipLanding && !_authGateway.isAuthenticated;
    if (!_showLanding && _authGateway.isAuthenticated) {
      _syncRoleAfterSessionRestore();
    } else if (_showLanding && _landingRoute != _LandingRoute.home) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _updateWebUrl(_pathForLandingRoute(_landingRoute), replace: true);
      });
    }
  }

  String _pathForLandingRoute(_LandingRoute route) {
    return switch (route) {
      _LandingRoute.home => '/',
      _LandingRoute.studentLogin => '/login',
      _LandingRoute.register => '/register',
      _LandingRoute.forgotPassword => '/forgot-password',
      _LandingRoute.adminLogin => '/admin',
    };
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

  Future<void> _syncRoleAfterSessionRestore() async {
    await _controller.loadIssues(targetRoleWhenVerified: AppRole.admin);
    if (!mounted) return;
    if (_controller.isUnauthorized) {
      await _authGateway.logout();
      if (!mounted) return;
      setState(() => _showLanding = true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleAuthenticated(
    AppRole requestedRole, {
    bool openSubmit = false,
  }) async {
    await _controller.loadIssues(targetRoleWhenVerified: requestedRole);
    if (!mounted) return;
    _updateWebUrl('/', replace: true);
    setState(() {
      _initialStudentIndex = openSubmit && requestedRole == AppRole.student
          ? 1
          : 0;
      _landingRoute = _LandingRoute.home;
      _showLanding = false;
    });
  }

  void _enterWorkspace(AppRole role, {int studentIndex = 0}) {
    final targetRole = role == AppRole.admin ? AppRole.admin : AppRole.student;
    _controller.setRole(targetRole);
    _updateWebUrl('/', replace: true);
    setState(() {
      _initialStudentIndex = studentIndex;
      _landingRoute = _LandingRoute.home;
      _showLanding = false;
    });
  }

  Future<void> _handleUpdateName(String fullName) async {
    final updated = await _authGateway.updateFullName(fullName);
    _controller.updateCurrentProfile(updated);
  }

  Future<void> _handleLogout({bool allDevices = false}) async {
    await _authGateway.logout(allDevices: allDevices);
    _controller.clearSession();
    if (!mounted) return;
    _updateWebUrl('/', replace: true);
    setState(() {
      _initialStudentIndex = 0;
      _landingRoute = _LandingRoute.home;
      _showLanding = true;
    });
  }

  void _backToLanding() {
    _updateWebUrl('/', replace: true);
    setState(() {
      _initialStudentIndex = 0;
      _landingRoute = _LandingRoute.home;
      _showLanding = true;
    });
  }

  void _setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
  }

  void _toggleThemeQuick() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _themeMode == ThemeMode.dark;

    return MaterialApp(
      title: 'CampusFix',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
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
              _LandingRoute.home => CampusFixHomePage(
                authGateway: _authGateway,
                isAuthenticated: _authGateway.isAuthenticated,
                isVerifiedAdmin: _controller.isVerifiedAdmin,
                onAuthenticated: _handleAuthenticated,
                onEnterWorkspace: (role) => _enterWorkspace(role),
                onOpenSubmitIssue: () =>
                    _enterWorkspace(AppRole.student, studentIndex: 1),
                onLogout: () => _handleLogout(),
                onToggleTheme: _toggleThemeQuick,
                isDark: isDark,
              ),
            }
          : CampusFixShell(
              controller: _controller,
              themeMode: _themeMode,
              initialStudentIndex: _initialStudentIndex,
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
