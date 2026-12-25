// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:campusfix_client/campusfix_client.dart';
import 'package:campusfix_flutter/core/theme/app_theme.dart';
import 'package:campusfix_flutter/features/admin/admin_campuses_screen.dart';
import 'package:campusfix_flutter/features/student/submit_issue_screen.dart';
import 'package:campusfix_flutter/main.dart';
import 'package:campusfix_flutter/state/campus_issue_controller.dart';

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

  group('M11 Multi-Tenancy & Campus Onboarding UI', () {
    testWidgets(
      '/c/mit/register selects MIT campus and enforces domain-restricted signup client validation',
      (tester) async {
        final issueGateway = FakeCampusIssueGateway();
        final authGateway = FakeCampusAuthGateway(issueGateway: issueGateway)
          ..activeCampuses.add(
            TenantPublicConfig(
              organizationId: 2,
              name: 'MIT Engineering',
              slug: 'mit',
              allowedEmailDomains: const ['mit.edu'],
              requireDomainMatch: true,
              categories: const ['Wi-Fi', 'Other'],
              buildings: const ['Stata Center'],
            ),
          );

        await tester.pumpWidget(
          MyApp(
            gateway: issueGateway,
            authGateway: authGateway,
            initialRoutePath: '/c/mit/register',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('MIT Engineering'), findsOneWidget);
        expect(find.text('Requires campus email: @mit.edu'), findsOneWidget);

        await tester.enterText(
          find.byType(TextFormField).at(0),
          'Alex Student',
        );
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'alex@gmail.com',
        );
        await tester.enterText(
          find.byType(TextFormField).at(2),
          'Password123!',
        );
        await tester.enterText(
          find.byType(TextFormField).at(3),
          'Password123!',
        );

        final continueBtn = find.widgetWithText(
          FilledButton,
          'Create Account',
        );
        await tester.ensureVisible(continueBtn);
        await tester.pumpAndSettle();
        await tester.tap(continueBtn);
        await tester.pumpAndSettle();

        expect(
          find.text('Use your MIT Engineering email (@mit.edu).'),
          findsOneWidget,
        );
        expect(authGateway.lastRegisteredCampusSlug, isNull);

        await tester.enterText(
          find.byType(TextFormField).at(1),
          'alex@mit.edu',
        );
        await tester.tap(continueBtn);
        await tester.pumpAndSettle();
        expect(authGateway.lastRegisteredCampusSlug, 'mit');
      },
    );

    testWidgets(
      'AdminCampusesScreen loads campus settings and SuperAdmin provisions new campus',
      (tester) async {
        final superAdminId = UuidValue.fromString(
          '01900000-0000-7000-8000-000000000088',
        );
        final gateway = FakeCampusIssueGateway(
          profile: CampusUserProfile(
            authUserId: superAdminId,
            fullName: 'Jeevesh Para',
            email: 'jeeveshpara@gmail.com',
            role: 'SUPER_ADMIN',
            createdAt: DateTime.utc(2026, 12, 1),
            isBlocked: false,
            organizationId: 1,
            organizationName: 'CampusFix Main Campus',
            organizationSlug: 'default',
          ),
        );
        final controller = CampusIssueController(gateway: gateway);
        await controller.loadIssues();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(body: AdminCampusesScreen(controller: controller)),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Active Workspace: CampusFix Main Campus'),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const ValueKey('new-campus-button')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey('create-campus-name')),
          'IIT Delhi',
        );
        await tester.enterText(
          find.byKey(const ValueKey('create-campus-slug')),
          'iitd',
        );
        await tester.enterText(
          find.byKey(const ValueKey('create-campus-domains')),
          'iitd.ac.in',
        );
        await tester.tap(find.byKey(const ValueKey('confirm-create-campus')));
        await tester.pumpAndSettle();

        expect(controller.allOrganizations, hasLength(2));
        await tester.scrollUntilVisible(
          find.text('IIT Delhi'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('IIT Delhi'), findsOneWidget);
      },
    );

    testWidgets(
      'SubmitIssueScreen displays campus building quick-select chips',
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
            home: Scaffold(body: SubmitIssueScreen(controller: controller)),
          ),
        );
        await tester.pumpAndSettle();

        final libraryChip = find.widgetWithText(ActionChip, 'Central Library');
        expect(libraryChip, findsOneWidget);
        await tester.ensureVisible(libraryChip);
        await tester.pumpAndSettle();
        await tester.tap(libraryChip);
        await tester.pumpAndSettle();

        final buildingField = tester.widget<TextFormField>(
          find.byType(TextFormField).at(1),
        );
        expect(buildingField.controller?.text, 'Central Library');
      },
    );

    testWidgets(
      '/colleges directory shows connected campus count, search filtering, and opens /college/register',
      (tester) async {
        final issueGateway = FakeCampusIssueGateway();
        final authGateway = FakeCampusAuthGateway(issueGateway: issueGateway);

        await tester.pumpWidget(
          MyApp(
            key: const ValueKey('colleges-after-register'),
            gateway: issueGateway,
            authGateway: authGateway,
            initialRoutePath: '/colleges',
          ),
        );
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<Text>(
                find.byKey(const ValueKey('connected-colleges-count')),
              )
              .data,
          '1',
        );
        expect(find.text('CampusFix Main Campus'), findsOneWidget);

        await tester.enterText(find.byType(TextField).first, 'nonexistent');
        await tester.pumpAndSettle();
        expect(find.text('No matching college campuses'), findsOneWidget);

        await tester.enterText(find.byType(TextField).first, '');
        await tester.pumpAndSettle();
        expect(find.text('CampusFix Main Campus'), findsOneWidget);

        final cta = find.byKey(const ValueKey('colleges-register-college-cta'));
        await tester.ensureVisible(cta);
        await tester.pumpAndSettle();
        await tester.tap(cta);
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('college-reg-name')), findsOneWidget);
      },
    );

    testWidgets(
      '/college/register completes 2-step OTP onboarding, opens Admin workspace, and updates /colleges count',
      (tester) async {
        final issueGateway = FakeCampusIssueGateway();
        final authGateway = FakeCampusAuthGateway(issueGateway: issueGateway);

        await tester.pumpWidget(
          MyApp(
            gateway: issueGateway,
            authGateway: authGateway,
            initialRoutePath: '/college/register',
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey('college-reg-name')),
          'Delhi Tech',
        );
        await tester.enterText(
          find.byKey(const ValueKey('college-reg-slug')),
          'dtu',
        );
        await tester.enterText(
          find.byKey(const ValueKey('college-reg-domains')),
          'dtu.edu',
        );
        await tester.enterText(
          find.byKey(const ValueKey('college-reg-admin-name')),
          'Dr. Ananya',
        );
        await tester.enterText(
          find.byKey(const ValueKey('college-reg-admin-email')),
          'dean@dtu.edu',
        );
        await tester.enterText(
          find.byKey(const ValueKey('college-reg-password')),
          'Password123!',
        );
        await tester.enterText(
          find.byKey(const ValueKey('college-reg-confirm')),
          'Password123!',
        );

        final submitBtn = find.byKey(const ValueKey('college-reg-submit'));
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        final codeField = find.byKey(const ValueKey('college-reg-code'));
        expect(codeField, findsOneWidget);
        await tester.enterText(codeField, '12345678');

        final verifyBtn = find.byKey(const ValueKey('college-reg-verify'));
        await tester.ensureVisible(verifyBtn);
        await tester.pumpAndSettle();
        await tester.tap(verifyBtn);
        await tester.pumpAndSettle();

        expect(authGateway.lastOnboardedCollegeSlug, 'dtu');
        expect(authGateway.isAuthenticated, isTrue);
        expect(find.text('Admin Overview'), findsOneWidget);

        await tester.pumpWidget(
          MyApp(
            key: const ValueKey('colleges-after-register'),
            gateway: issueGateway,
            authGateway: authGateway,
            initialRoutePath: '/colleges',
          ),
        );
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<Text>(
                find.byKey(const ValueKey('connected-colleges-count')),
              )
              .data,
          '2',
        );
        expect(find.text('Delhi Tech'), findsOneWidget);
      },
    );

    testWidgets(
      'SubmitIssueScreen uses custom tenant categories without duplicating Priority/Hint UI and AppTheme parses brand hex',
      (tester) async {
        expect(AppTheme.parseHexColor('#2563EB'), const Color(0xFF2563EB));
        expect(AppTheme.parseHexColor('invalid'), isNull);

        final studentId = UuidValue.fromString(
          '01900000-0000-7000-8000-000000000002',
        );
        final gateway =
            FakeCampusIssueGateway(
                profile: CampusUserProfile(
                  authUserId: studentId,
                  fullName: 'Riya Sharma',
                  email: 'riya@nitt.edu',
                  role: 'STUDENT',
                  createdAt: DateTime.utc(2026, 12, 26),
                  isBlocked: false,
                  organizationId: 3,
                  organizationName: 'NIT Trichy',
                  organizationSlug: 'nitt',
                ),
              )
              ..customCampus = TenantPublicConfig(
                organizationId: 3,
                name: 'NIT Trichy',
                slug: 'nitt',
                allowedEmailDomains: const ['nitt.edu'],
                requireDomainMatch: true,
                categories: const ['Hostel Wi-Fi', 'Lab Power'],
                buildings: const ['Diamond Hostel', 'Orion Hall'],
                primaryColorHex: '#0F766E',
              );

        final controller = CampusIssueController(gateway: gateway);
        await controller.loadIssues();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(
              seedColorOverride: AppTheme.parseHexColor(
                controller.activeCampus?.primaryColorHex,
              ),
            ),
            home: Scaffold(body: SubmitIssueScreen(controller: controller)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Hostel Wi-Fi'), findsOneWidget);
        expect(find.text('Lab Power'), findsOneWidget);
        expect(find.text('Priority Level *'), findsOneWidget);
      },
    );
  });
}
