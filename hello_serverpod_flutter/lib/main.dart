// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'client.dart';
import 'core/constants/issue_constants.dart';
import 'core/theme/app_theme.dart';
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
    this.skipLanding = false,
  });

  final CampusIssueGateway? gateway;
  final bool skipLanding;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final CampusIssueController _controller;
  late bool _showLanding;
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _controller = CampusIssueController(gateway: widget.gateway);
    _showLanding = !widget.skipLanding;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _enterWorkspace(AppRole role) {
    _controller.setRole(role);
    setState(() => _showLanding = false);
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
              onEnterWorkspace: _enterWorkspace,
              onToggleTheme: _toggleThemeQuick,
              isDark: isDark,
            )
          : CampusFixShell(
              controller: _controller,
              themeMode: _themeMode,
              onThemeModeChanged: _setThemeMode,
              onBackToLanding: _backToLanding,
            ),
    );
  }
}
