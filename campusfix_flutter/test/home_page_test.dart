// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:campusfix_flutter/core/theme/app_theme.dart';
import 'package:campusfix_flutter/main.dart';

import 'auth_flow_test.dart';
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

  testWidgets('Desktop homepage renders all sections and scrolls cleanly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MyApp(
        gateway: FakeCampusIssueGateway(),
        authGateway: FakeCampusAuthGateway(),
      ),
    );
    await tester.pumpAndSettle();

    // Navigation & Hero
    expect(
      find.text('YOUR CAMPUS. YOUR VOICE. YOUR SOLUTION.'),
      findsOneWidget,
    );
    expect(find.text('A Better Campus Starts With a Report.'), findsOneWidget);
    expect(find.text('Report an Issue'), findsOneWidget);
    expect(find.text('Explore How It Works'), findsOneWidget);
    expect(find.text('CF-2026-001'), findsWidgets);

    // Scroll navigation links work smoothly
    await tester.tap(find.text('Explore How It Works'));
    await tester.pumpAndSettle();
    expect(
      find.text('From Problem to Solution in Four Simple Steps.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Features').first);
    await tester.pumpAndSettle();
    expect(
      find.text('Everything You Need to Improve Campus Experiences.'),
      findsOneWidget,
    );
    expect(find.text('Structured Issue Reporting'), findsOneWidget);
    expect(find.text('Issue Analytics'), findsOneWidget);

    await tester.ensureVisible(find.text('Stay Updated. Stay Informed.'));
    await tester.pumpAndSettle();
    expect(find.text('Classroom Projector Not Working'), findsWidgets);
    expect(find.text('Illustrative Sample Preview'), findsOneWidget);

    await tester.tap(find.text('About').first);
    await tester.pumpAndSettle();
    expect(
      find.text('Making Campus Problem-Solving More Organized.'),
      findsOneWidget,
    );

    await tester.ensureVisible(
      find.text('© 2026 CampusFix. All rights reserved.'),
    );
    await tester.pumpAndSettle();
    expect(find.text('© 2026 CampusFix. All rights reserved.'), findsOneWidget);
  });

  testWidgets(
    'Report an Issue CTA routes unauthenticated user through Sign In to Submit screen',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final issueGateway = FakeCampusIssueGateway();
      final authGateway = FakeCampusAuthGateway(
        onSignedInRole: 'STUDENT',
        issueGateway: issueGateway,
      );

      await tester.pumpWidget(
        MyApp(gateway: issueGateway, authGateway: authGateway),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Report an Issue'));
      await tester.pumpAndSettle();

      // Routes to LoginScreen first
      expect(find.text('Student Sign In'), findsOneWidget);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'student@campus.test');
      await tester.enterText(fields.at(1), 'Password123!');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
      await tester.pumpAndSettle();

      // After login, opens directly on SubmitIssueScreen
      expect(find.text('Report a Campus Issue'), findsOneWidget);
    },
  );

  testWidgets(
    'Mobile homepage renders without overflow and opens responsive menu drawer',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MyApp(
          gateway: FakeCampusIssueGateway(),
          authGateway: FakeCampusAuthGateway(),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('A Better Campus Starts With a Report.'),
        findsOneWidget,
      );
      // Mobile App Homepage shows bottom NavigationBar and App Hub quick actions
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('CampusFix App Hub'), findsOneWidget);
      expect(find.text('Submit Complaint'), findsOneWidget);

      // Tapping Account tab opens CampusFix Account & Portals bottom sheet
      await tester.tap(find.text('Account').last);
      await tester.pumpAndSettle();
      expect(find.text('CampusFix Account & Portals'), findsOneWidget);
      expect(find.text('Create Student Account'), findsWidgets);
      expect(find.text('Reset Password'), findsWidgets);

      // Dismiss bottom sheet, then open top-right drawer menu
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Open homepage menu'));
      await tester.pumpAndSettle();

      expect(find.text('App Hub'), findsWidgets);
      expect(find.text('How It Works'), findsWidgets);
      expect(find.text('Features'), findsWidgets);
      expect(find.text('About'), findsWidgets);
      expect(find.text('Administrator Sign In'), findsWidgets);
    },
  );

  testWidgets(
    'App Hub opens Connected Campuses, Register College, and Category Directory',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MyApp(
          gateway: FakeCampusIssueGateway(),
          authGateway: FakeCampusAuthGateway(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('CampusFix App Hub'), findsOneWidget);
      expect(
        find.text('Supported Categories & Campus Locations'),
        findsOneWidget,
      );
      expect(find.text('Wi-Fi'), findsWidgets);
      expect(find.text('Central Library'), findsWidgets);

      await tester.ensureVisible(find.text('Reset Password'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset Password'));
      await tester.pumpAndSettle();
      expect(find.text('Reset Password'), findsWidgets);

      // Navigate back to homepage and open Connected Campuses
      await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Connected Campuses'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Connected Campuses'));
      await tester.pumpAndSettle();
      expect(find.text('CampusFix Main Campus'), findsWidgets);
    },
  );

  testWidgets(
    'Category directory tap pre-selects that category in SubmitIssueScreen after sign in',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final issueGateway = FakeCampusIssueGateway();
      final authGateway = FakeCampusAuthGateway(
        onSignedInRole: 'STUDENT',
        issueGateway: issueGateway,
      );

      await tester.pumpWidget(
        MyApp(gateway: issueGateway, authGateway: authGateway),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Tap to start Electricity report'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tap to start Electricity report'));
      await tester.pumpAndSettle();

      expect(find.text('Student Sign In'), findsOneWidget);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'student@campus.test');
      await tester.enterText(fields.at(1), 'Password123!');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Report a Campus Issue'), findsOneWidget);
      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Electricity'),
      );
      expect(chip.selected, isTrue);
    },
  );
}
