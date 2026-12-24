// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'client.dart';
import 'core/constants/issue_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/auth_gateway.dart';
import 'data/campus_issue_gateway.dart';
import 'features/auth/role_landing_screen.dart';
import 'features/shell/campus_fix_shell.dart';
import 'state/campus_issue_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppTheme.configureFonts();
  await initializeClient();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.gateway,
    this.authGateway,
    this.skipLanding = false,
  });

  final CampusIssueGateway? gateway;
  final CampusAuthGateway? authGateway;
  final bool skipLanding;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final CampusIssueController _controller;
  late final CampusAuthGateway _authGateway;
  late bool _showLanding;
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _controller = CampusIssueController(gateway: widget.gateway);
    _authGateway = widget.authGateway ?? ServerpodAuthGateway();
    _showLanding = !widget.skipLanding && !_authGateway.isAuthenticated;
    if (!_showLanding && _authGateway.isAuthenticated) {
      _syncRoleAfterSessionRestore();
    }
  }

  Future<void> _syncRoleAfterSessionRestore() async {
    await _controller.loadIssues();
    if (!mounted) return;
    if (_controller.isVerifiedAdmin) {
      _controller.setRole(AppRole.admin);
    } else if (_controller.isUnauthorized) {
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

  Future<void> _handleAuthenticated(AppRole requestedRole) async {
    setState(() => _showLanding = false);
    await _controller.loadIssues();
    if (!mounted) return;
    final targetRole =
        (requestedRole == AppRole.admin || _controller.isVerifiedAdmin) &&
            _controller.isVerifiedAdmin
        ? AppRole.admin
        : AppRole.student;
    _controller.setRole(targetRole);
  }

  void _enterWorkspace(AppRole role) {
    final targetRole = role == AppRole.admin && _controller.isVerifiedAdmin
        ? AppRole.admin
        : role == AppRole.admin && !_authGateway.isAuthenticated
        ? AppRole.admin
        : AppRole.student;
    _controller.setRole(targetRole);
    setState(() => _showLanding = false);
  }

  Future<void> _handleUpdateName(String fullName) async {
    final updated = await _authGateway.updateFullName(fullName);
    _controller.updateCurrentProfile(updated);
  }

  Future<void> _handleLogout({bool allDevices = false}) async {
    await _authGateway.logout(allDevices: allDevices);
    _controller.clearSession();
    if (!mounted) return;
    setState(() => _showLanding = true);
  }

  void _backToLanding() {
    setState(() => _showLanding = true);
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
          ? RoleLandingScreen(
              authGateway: _authGateway,
              isAuthenticated: _authGateway.isAuthenticated,
              onAuthenticated: _handleAuthenticated,
              onEnterWorkspace: _enterWorkspace,
              onToggleTheme: _toggleThemeQuick,
              isDark: isDark,
            )
          : CampusFixShell(
              controller: _controller,
              themeMode: _themeMode,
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
