import 'dart:io';
import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campusfix_flutter/core/theme/app_theme.dart';
import 'package:campusfix_flutter/features/student/student_history_screen.dart';
import 'package:campusfix_flutter/main.dart';
import 'package:campusfix_client/campusfix_client.dart';

import 'campus_issue_controller_test.dart' show FakeCampusIssueGateway;

/// Opt-in visual previews. All records are fictional test fixtures.
void main() {
  const capture = bool.fromEnvironment('CAPTURE_UI');
  testWidgets('capture CampusFix design previews', (tester) async {
    await tester.runAsync(() async {
      for (final entry in const {
        'Inter_regular': 'Inter-Regular.ttf',
        'Inter_500': 'Inter-Medium.ttf',
        'Inter_600': 'Inter-SemiBold.ttf',
        'Inter_700': 'Inter-Bold.ttf',
      }.entries) {
        final loader = FontLoader(entry.key)
          ..addFont(rootBundle.load('assets/google_fonts/${entry.value}'));
        await loader.load();
      }
      final icons = FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await icons.load();
    });
    final boundaryKey = GlobalKey();
    final issues = [
      CampusIssue(
        id: 101,
        studentId: UuidValue.fromString('01900000-0000-7000-8000-000000000001'),
        title: 'Wi-Fi outage in Library',
        description: 'Wireless connection is unavailable on the second floor.',
        category: 'Wi-Fi',
        location: 'Central Library, Room 204',
        status: 'Pending',
        createdAt: DateTime.utc(2026, 12, 20, 9, 30),
      ),
      CampusIssue(
        id: 102,
        studentId: UuidValue.fromString('01900000-0000-7000-8000-000000000001'),
        title: 'Projector needs repair',
        description: 'The classroom projector is not displaying an image.',
        category: 'Classroom',
        location: 'Academic Block A, Room 105',
        status: 'In Progress',
        createdAt: DateTime.utc(2026, 12, 19, 11, 15),
      ),
      CampusIssue(
        id: 103,
        studentId: UuidValue.fromString('01900000-0000-7000-8000-000000000001'),
        title: 'Water cooler leak',
        description: 'Water is leaking near the ground floor dispenser.',
        category: 'Water',
        location: 'Student Centre',
        status: 'Resolved',
        createdAt: DateTime.utc(2026, 12, 18, 8),
      ),
    ];
    final history = {
      for (final issue in issues)
        issue.id!: [
          ComplaintStatusHistory(
            issueId: issue.id!,
            newStatus: 'Pending',
            updatedByName: 'Jordan Lee',
            remarks: 'Complaint submitted.',
            changedAt: issue.createdAt,
          ),
        ],
    };
    CampusUserProfile profile(String role) => CampusUserProfile(
      authUserId: UuidValue.fromString(
        role == 'ADMIN'
            ? '01900000-0000-7000-8000-000000000099'
            : '01900000-0000-7000-8000-000000000001',
      ),
      fullName: 'Jordan Lee',
      email: 'jordan@example.test',
      role: role,
      createdAt: DateTime.utc(2026, 12, 1),
      isBlocked: false,
    );
    Future<void> save(String name) async {
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final boundary =
            boundaryKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 1);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final directory = Directory('../docs/screenshots');
        await directory.create(recursive: true);
        await File(
          '${directory.path}/preview_$name.png',
        ).writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    Future<void> render(String role) async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundaryKey,
          child: MyApp(
            key: ValueKey(role),
            skipLanding: true,
            gateway: FakeCampusIssueGateway(
              initialIssues: issues,
              historyByIssueId: history,
              profile: profile(role),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    AppTheme.configureFonts();
    await render('STUDENT');
    await save('student_dashboard');
    await tester.tap(find.byTooltip('Switch to dark mode'));
    await save('student_dashboard_dark');
    await tester.tap(find.byTooltip('Switch to light mode'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report').first);
    await save('submit_complaint');
    await tester.tap(find.text('My Complaints').first);
    await save('my_complaints');
    await tester.scrollUntilVisible(
      find.text('Wi-Fi outage in Library'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(StudentHistoryScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Wi-Fi outage in Library').first);
    await save('complaint_detail');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tracking').first);
    await save('complaint_tracking');
    await tester.tap(find.text('Profile').first);
    await save('profile');
    await tester.tap(find.text('Settings').first);
    await save('settings');
    await render('ADMIN');
    await save('admin_dashboard');
    await tester.tap(find.text('All Complaints').first);
    await save('admin_complaints');
    await tester.tap(find.text('Resolution').first);
    await save('admin_resolution');
    await tester.tap(find.text('Analytics').first);
    await save('admin_analytics');
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: MyApp(
          key: const ValueKey('landing'),
          gateway: FakeCampusIssueGateway(),
        ),
      ),
    );
    await save('homepage_desktop');
    await tester.tap(find.text('Sign In').first);
    await save('login');
    await tester.tap(find.text('Forgot password?'));
    await save('forgot_password');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started').first);
    await save('registration');
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: MyApp(
          key: const ValueKey('landing-mobile'),
          gateway: FakeCampusIssueGateway(),
        ),
      ),
    );
    await save('homepage_mobile');
    await render('STUDENT');
    await save('mobile_dashboard');
  }, skip: !capture);
}
