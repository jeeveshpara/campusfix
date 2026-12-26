// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/motion_widgets.dart';

/// Shared responsive scaffold for standalone authentication and onboarding
/// pages (`/login`, `/register`, `/forgot-password`, `/admin`, `/college/register`).
Widget buildAuthScaffold({
  required BuildContext context,
  required String title,
  required Widget child,
  VoidCallback? onBackToHome,
}) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final showHomeBack = !Navigator.of(context).canPop() && onBackToHome != null;

  return Scaffold(
    appBar: AppBar(
      leading: showHomeBack
          ? IconButton(
              tooltip: 'Back to CampusFix Home',
              onPressed: onBackToHome,
              icon: const Icon(Icons.arrow_back_rounded),
            )
          : null,
      title: Text(title),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(),
      ),
    ),
    body: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF0B1120), Color(0xFF111827)]
              : const [Color(0xFFF8FAFC), Color(0xFFEFF6FF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTheme.compactBreakpoint - 240,
              ),
              child: AnimatedEntrance(child: child),
            ),
          ),
        ),
      ),
    ),
  );
}
