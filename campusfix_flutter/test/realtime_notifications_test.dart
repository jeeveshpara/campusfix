// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:campusfix_client/campusfix_client.dart';
import 'package:campusfix_flutter/core/constants/issue_constants.dart';
import 'package:campusfix_flutter/core/theme/app_theme.dart';
import 'package:campusfix_flutter/features/shared/settings_screen.dart';
import 'package:campusfix_flutter/features/shell/campus_fix_shell.dart';
import 'package:campusfix_flutter/state/campus_issue_controller.dart';

import 'campus_issue_controller_test.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    AppTheme.configureFonts();
    GoogleFonts.inter(fontWeight: FontWeight.w400);
    GoogleFonts.inter(fontWeight: FontWeight.w500);
    GoogleFonts.inter(fontWeight: FontWeight.w600);
    GoogleFonts.inter(fontWeight: FontWeight.w700);
    await GoogleFonts.pendingFonts();
  });

  group('M10 Real-time WebSocket stream & notification preferences', () {
    test(
      'CampusIssueController applies live issue events and respects preference toggles',
      () async {
        final studentId = UuidValue.fromString(
          '01900000-0000-7000-8000-000000000001',
        );
        final adminId = UuidValue.fromString(
          '01900000-0000-7000-8000-000000000099',
        );
        final issue = CampusIssue(
          id: 101,
          title: 'Lab Ethernet dropped',
          description: 'Wired network ports down across Lab 4.',
          category: 'Wi-Fi',
          location: 'CS Block',
          status: IssueConstants.statusPending,
          createdAt: DateTime.utc(2026, 12, 24),
          studentId: studentId,
        );
        final gateway = FakeCampusIssueGateway(
          initialIssues: [issue],
          profile: CampusUserProfile(
            authUserId: studentId,
            fullName: 'Aarav Patel',
            email: 'aarav@campus.edu',
            role: 'STUDENT',
            createdAt: DateTime.utc(2026, 12, 2),
            isBlocked: false,
          ),
        );
        final controller = CampusIssueController(gateway: gateway);
        addTearDown(controller.dispose);

        await controller.loadIssues();
        expect(controller.isRealtimeConnected, isTrue);
        expect(
          controller.allIssues.single.status,
          IssueConstants.statusPending,
        );

        final resolved = issue.copyWith(
          status: IssueConstants.statusResolved,
          resolutionRemarks: 'Replaced core switch uplink.',
          resolvedAt: DateTime.utc(2026, 12, 25),
        );
        gateway.emitRealtimeEvent(
          CampusIssueEvent(
            eventType: 'RESOLVED',
            issue: resolved,
            summary: 'Complaint #101 resolved by Ops Admin.',
            actorUserId: adminId,
            actorDisplayName: 'Ops Admin',
            timestamp: DateTime.utc(2026, 12, 25),
          ),
        );
        await Future<void>.delayed(Duration.zero);

        expect(
          controller.allIssues.single.status,
          IssueConstants.statusResolved,
        );
        expect(controller.recentRealtimeEvents, hasLength(1));

        // Disabling realtime disconnects stream immediately.
        await controller.saveNotificationPreferences(
          emailEnabled: false,
          pushEnabled: true,
          realtimeEnabled: false,
        );
        expect(controller.isRealtimeConnected, isFalse);
        expect(controller.notificationPreference?.emailEnabled, isFalse);

        // Re-enabling realtime reconnects cleanly.
        await controller.saveNotificationPreferences(
          emailEnabled: true,
          pushEnabled: true,
          realtimeEnabled: true,
        );
        expect(controller.isRealtimeConnected, isTrue);
      },
    );

    testWidgets(
      'SettingsScreen persists email, push, and live stream switches',
      (tester) async {
        final studentId = UuidValue.fromString(
          '01900000-0000-7000-8000-000000000001',
        );
        final gateway = FakeCampusIssueGateway(
          profile: CampusUserProfile(
            authUserId: studentId,
            fullName: 'Aarav Patel',
            email: 'aarav@campus.edu',
            role: 'STUDENT',
            createdAt: DateTime.utc(2026, 12, 2),
            isBlocked: false,
          ),
        );
        final controller = CampusIssueController(gateway: gateway);
        await controller.loadIssues();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: SettingsScreen(
                themeMode: ThemeMode.light,
                onThemeModeChanged: (_) {},
                serverAddressLabel: 'https://campusfix.test',
                controller: controller,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final emailSwitch = find.byKey(const ValueKey('pref-email-switch'));
        await tester.ensureVisible(emailSwitch);
        await tester.pumpAndSettle();
        await tester.tap(emailSwitch);
        await tester.pumpAndSettle();

        expect(controller.notificationPreference?.emailEnabled, isFalse);
        expect(find.text('Notification preferences saved.'), findsOneWidget);
      },
    );

    testWidgets(
      'CampusFixShell surfaces live WebSocket toast and notifications feed sheet',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final studentId = UuidValue.fromString(
          '01900000-0000-7000-8000-000000000001',
        );
        final adminId = UuidValue.fromString(
          '01900000-0000-7000-8000-000000000099',
        );
        final issue = CampusIssue(
          id: 202,
          title: 'Water cooler leaking',
          description: 'Floor flooded near library entrance.',
          category: 'Water',
          location: 'Library',
          status: IssueConstants.statusPending,
          createdAt: DateTime.utc(2026, 12, 24),
          studentId: studentId,
        );
        final gateway = FakeCampusIssueGateway(
          initialIssues: [issue],
          profile: CampusUserProfile(
            authUserId: studentId,
            fullName: 'Aarav Patel',
            email: 'aarav@campus.edu',
            role: 'STUDENT',
            createdAt: DateTime.utc(2026, 12, 2),
            isBlocked: false,
          ),
        );
        final controller = CampusIssueController(gateway: gateway);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: CampusFixShell(
              controller: controller,
              themeMode: ThemeMode.light,
              onThemeModeChanged: (_) {},
              onBackToLanding: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        gateway.emitRealtimeEvent(
          CampusIssueEvent(
            eventType: 'ASSIGNED',
            issue: issue.copyWith(assignedAdminId: adminId),
            summary: 'Complaint #202 assigned to Ops Admin.',
            actorUserId: adminId,
            actorDisplayName: 'Ops Admin',
            timestamp: DateTime.utc(2026, 12, 25),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Complaint #202 assigned to Ops Admin.'),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const ValueKey('desktop-live-feed-button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Live Updates Connected'), findsOneWidget);
      },
    );
  });
}
