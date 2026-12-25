// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../state/campus_issue_controller.dart';

/// Shared application Settings screen with working light/dark/system theming
/// and backend-persisted Email, Push, and Live WebSocket notification toggles.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.serverAddressLabel,
    this.controller,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final String serverAddressLabel;
  final CampusIssueController? controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _fallbackEmailEnabled = true;
  bool _fallbackPushEnabled = true;
  bool _fallbackRealtimeEnabled = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctrl = widget.controller;
      if (mounted && ctrl != null && ctrl.notificationPreference == null) {
        ctrl.loadNotificationPreferences();
      }
    });
  }

  Future<void> _updatePrefs({
    required bool emailEnabled,
    required bool pushEnabled,
    required bool realtimeEnabled,
  }) async {
    final ctrl = widget.controller;
    if (ctrl == null) {
      setState(() {
        _fallbackEmailEnabled = emailEnabled;
        _fallbackPushEnabled = pushEnabled;
        _fallbackRealtimeEnabled = realtimeEnabled;
      });
      return;
    }

    try {
      await ctrl.saveNotificationPreferences(
        emailEnabled: emailEnabled,
        pushEnabled: pushEnabled,
        realtimeEnabled: realtimeEnabled,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notification preferences saved.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ctrl.friendlyErrorMessage(error)),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text('Settings', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Customize appearance and inspect environment details.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),

            // Appearance card (functional)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.palette_outlined, color: scheme.primary),
                        const SizedBox(width: AppSpacing.xs),
                        Text('Appearance', style: theme.textTheme.titleMedium),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Choose how CampusFix looks on this device.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_rounded, size: 16),
                          label: Text('System'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_rounded, size: 16),
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_rounded, size: 16),
                          label: Text('Dark'),
                        ),
                      ],
                      selected: {widget.themeMode},
                      onSelectionChanged: (selection) =>
                          widget.onThemeModeChanged(selection.first),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Notifications preferences (persisted on Serverpod backend)
            AnimatedBuilder(
              animation: widget.controller ?? Listenable.merge(const []),
              builder: (context, _) {
                final ctrl = widget.controller;
                final pref = ctrl?.notificationPreference;
                final emailEnabled =
                    pref?.emailEnabled ?? _fallbackEmailEnabled;
                final pushEnabled = pref?.pushEnabled ?? _fallbackPushEnabled;
                final realtimeEnabled =
                    pref?.realtimeEnabled ?? _fallbackRealtimeEnabled;
                final busy = ctrl?.isSavingPreferences ?? false;

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.notifications_outlined,
                              color: scheme.secondary,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                'Notifications & Live Updates',
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            if (busy)
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Configure real-time dashboard streaming, transactional email alerts, and Android/Web FCM push alerts.',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        SwitchListTile(
                          key: const ValueKey('pref-realtime-switch'),
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Live WebSocket updates'),
                          subtitle: const Text(
                            'Automatically refresh complaint statuses and counters in real time.',
                          ),
                          value: realtimeEnabled,
                          onChanged: busy
                              ? null
                              : (v) => _updatePrefs(
                                  emailEnabled: emailEnabled,
                                  pushEnabled: pushEnabled,
                                  realtimeEnabled: v,
                                ),
                        ),
                        const Divider(),
                        SwitchListTile(
                          key: const ValueKey('pref-email-switch'),
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Transactional email alerts'),
                          subtitle: const Text(
                            'Receive email updates on assignments, remarks, and resolutions.',
                          ),
                          value: emailEnabled,
                          onChanged: busy
                              ? null
                              : (v) => _updatePrefs(
                                  emailEnabled: v,
                                  pushEnabled: pushEnabled,
                                  realtimeEnabled: realtimeEnabled,
                                ),
                        ),
                        const Divider(),
                        SwitchListTile(
                          key: const ValueKey('pref-push-switch'),
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Push alerts preference (FCM)'),
                          subtitle: const Text(
                            'Opt in to push alerts once a Firebase messaging token is registered; live WebSocket alerts remain active.',
                          ),
                          value: pushEnabled,
                          onChanged: busy
                              ? null
                              : (v) => _updatePrefs(
                                  emailEnabled: emailEnabled,
                                  pushEnabled: v,
                                  realtimeEnabled: realtimeEnabled,
                                ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // System info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline_rounded, color: scheme.primary),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          'System & Offline Status',
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.font_download_outlined),
                      title: const Text('Typography'),
                      subtitle: const Text(
                        'Inter bundled locally (runtime fetching disabled — works offline).',
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.dns_outlined),
                      title: const Text('Backend Server'),
                      subtitle: Text(widget.serverAddressLabel),
                    ),
                    const Divider(),
                    const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.layers_outlined),
                      title: Text('Stack'),
                      subtitle: Text(
                        'Flutter Material 3 • Serverpod 4.2 • PostgreSQL',
                      ),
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
