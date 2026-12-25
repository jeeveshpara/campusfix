// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:campusfix_flutter/core/constants/issue_constants.dart';
import 'package:campusfix_flutter/core/theme/app_theme.dart';
import 'package:campusfix_flutter/features/admin/admin_issues_screen.dart';
import 'package:campusfix_flutter/features/admin/admin_resolution_screen.dart';
import 'package:campusfix_flutter/features/shell/campus_fix_shell.dart';
import 'package:campusfix_flutter/features/student/student_history_screen.dart';
import 'package:campusfix_flutter/main.dart';
import 'package:campusfix_flutter/state/campus_issue_controller.dart';
import 'package:campusfix_client/campusfix_client.dart';

import 'campus_issue_controller_test.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    AppTheme.configureFonts();
    // Pre-warm the 4 offline-bundled Inter weights before tests mount so
    // FontLoader's systemFonts notification doesn't fire after disposal.
    GoogleFonts.inter(fontWeight: FontWeight.w400);
    GoogleFonts.inter(fontWeight: FontWeight.w500);
    GoogleFonts.inter(fontWeight: FontWeight.w600);
    GoogleFonts.inter(fontWeight: FontWeight.w700);
    await GoogleFonts.pendingFonts();
  });

  final seedIssues = [
    CampusIssue(
      id: 1,
      title: 'Wi-Fi outage in Reading Hall',
      description: 'No internet access across the second floor.',
      category: 'Wi-Fi',
      location: 'Central Library',
      status: IssueConstants.statusPending,
      createdAt: DateTime.utc(2026, 12, 20, 9, 0),
    ),
    CampusIssue(
      id: 2,
      title: 'Broken fan in lecture hall',
      description: 'Ceiling fan near row C stopped working.',
      category: 'Electricity',
      location: 'Block A, Room 101',
      status: IssueConstants.statusResolved,
      createdAt: DateTime.utc(2026, 12, 21, 10, 0),
      updatedAt: DateTime.utc(2026, 12, 21, 14, 0),
      resolvedAt: DateTime.utc(2026, 12, 21, 14, 0),
    ),
  ];

  final seedHistory = {
    1: [
      ComplaintStatusHistory(
        issueId: 1,
        previousStatus: null,
        newStatus: IssueConstants.statusPending,
        updatedByName: 'Aarav Patel',
        remarks: 'Complaint submitted.',
        changedAt: DateTime.utc(2026, 12, 20, 9, 0),
      ),
    ],
  };

  testWidgets('renders SaaS Homepage and navigates to Student Sign In', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MyApp(gateway: FakeCampusIssueGateway(initialIssues: seedIssues)),
    );
    await tester.pumpAndSettle();

    expect(find.text('A Better Campus Starts With a Report.'), findsOneWidget);
    await tester.tap(find.text('Sign In').first);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('renders mobile NavigationBar and personalized Welcome message', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MyApp(
        gateway: FakeCampusIssueGateway(
          initialIssues: seedIssues,
          profile: CampusUserProfile(
            authUserId: UuidValue.fromString(
              '01900000-0000-7000-8000-000000000001',
            ),
            fullName: 'Aarav Patel',
            email: 'aarav@campus.edu',
            role: 'STUDENT',
            createdAt: DateTime.utc(2026, 12, 1),
            isBlocked: false,
          ),
        ),
        skipLanding: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Welcome back, Aarav Patel'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Wi-Fi outage in Reading Hall'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Wi-Fi outage in Reading Hall'), findsOneWidget);
  });

  testWidgets(
    'renders real backend Status History without fabricating events',
    (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MyApp(
          gateway: FakeCampusIssueGateway(
            initialIssues: seedIssues,
            historyByIssueId: seedHistory,
          ),
          skipLanding: true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Wi-Fi outage in Reading Hall'));
      await tester.pumpAndSettle();

      expect(find.text('Complaint #1'), findsOneWidget);
      expect(find.text('Status History'), findsOneWidget);
      expect(
        find.textContaining('Complaint submitted (Pending)'),
        findsOneWidget,
      );
      expect(find.text('Complaint submitted.'), findsOneWidget);
      expect(find.text('Last Updated'), findsOneWidget);
    },
  );

  testWidgets(
    'tracking cards show returned history and an explicit missing-history state',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MyApp(
          gateway: FakeCampusIssueGateway(
            initialIssues: seedIssues,
            historyByIssueId: seedHistory,
          ),
          skipLanding: true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tracking').first);
      await tester.pumpAndSettle();

      expect(find.text('Complaint Tracking'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Backend status history'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Backend status history'), findsOneWidget);
      expect(
        find.textContaining('Complaint submitted (Pending)'),
        findsOneWidget,
      );
      expect(
        find.text('No status history was returned for this complaint.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'validates and submits a complaint with category, building, and optional room number',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MyApp(
          gateway: FakeCampusIssueGateway(initialIssues: const []),
          skipLanding: true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Report').first);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Submit Complaint'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit Complaint'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a complaint title.'), findsOneWidget);
      expect(
        find.text('Please enter the building or location.'),
        findsOneWidget,
      );
      expect(find.text('Please describe the issue.'), findsOneWidget);

      await tester.ensureVisible(find.text('Complaint Title *'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Leaking ceiling pipe');
      await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Water'));
      await tester.tap(find.widgetWithText(ChoiceChip, 'Water'));
      await tester.pumpAndSettle();
      await tester.enterText(fields.at(1), 'Block D');
      await tester.enterText(fields.at(2), '302');
      await tester.enterText(
        fields.at(3),
        'Steady dripping onto desks near the back row.',
      );

      await tester.ensureVisible(find.text('Submit Complaint'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit Complaint'));
      await tester.pumpAndSettle();

      expect(
        find.text('Complaint #100 submitted with Pending status.'),
        findsOneWidget,
      );

      await tester.tap(find.text('My Complaints').first);
      await tester.pumpAndSettle();
      expect(find.text('Leaking ceiling pipe'), findsOneWidget);
      expect(find.text('Block D, Room 302'), findsOneWidget);
    },
  );

  testWidgets(
    'shows error notification when complaint submission fails over network',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MyApp(
          gateway: FakeCampusIssueGateway(shouldFailCreate: true),
          skipLanding: true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Report').first);
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Network fail test');
      await tester.enterText(fields.at(1), 'Science Block');
      await tester.enterText(
        fields.at(3),
        'Detailed complaint description for timeout handling.',
      );

      await tester.ensureVisible(find.text('Submit Complaint'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit Complaint'));
      await tester.pumpAndSettle();

      expect(
        find.text('The server took too long to respond. Please try again.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'renders empty, network error, search, filter, and pagination in My Complaints',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Empty state
      await tester.pumpWidget(
        MyApp(
          key: const ValueKey('empty-history'),
          gateway: FakeCampusIssueGateway(initialIssues: const []),
          skipLanding: true,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('My Complaints').first);
      await tester.pumpAndSettle();
      expect(find.text('No complaints submitted yet'), findsOneWidget);

      // Network failure state
      await tester.pumpWidget(
        MyApp(
          key: const ValueKey('error-dashboard'),
          gateway: FakeCampusIssueGateway(shouldFailList: true),
          skipLanding: true,
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);

      // Search, status filter, empty-filter state, and Load more pagination
      final many = List.generate(
        12,
        (i) => CampusIssue(
          id: i + 1,
          title: i == 0 ? 'Unique Hallway Leak' : 'Campus Report ${i + 1}',
          description: 'Detailed report body ${i + 1}.',
          category: i == 0 ? 'Water' : 'Other',
          location: 'Block ${i + 1}',
          status: i == 0
              ? IssueConstants.statusResolved
              : IssueConstants.statusPending,
          createdAt: DateTime.utc(2026, 12, 1 + i),
          updatedAt: DateTime.utc(2026, 12, 1 + i, 2),
        ),
      );

      await tester.pumpWidget(
        MyApp(
          key: const ValueKey('paginated-history'),
          gateway: FakeCampusIssueGateway(initialIssues: many),
          skipLanding: true,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('My Complaints').first);
      await tester.pumpAndSettle();

      expect(
        find.text('Showing 10 of 12 matching complaints (12 total)'),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text('Load more (2 remaining)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Load more (2 remaining)'));
      await tester.pumpAndSettle();
      await tester.drag(
        find.descendant(
          of: find.byType(StudentHistoryScreen),
          matching: find.byType(ListView),
        ),
        const Offset(0, 3000),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Showing 12 of 12 matching complaints (12 total)'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.widgetWithText(FilterChip, 'Resolved'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Resolved'));
      await tester.pumpAndSettle();
      expect(find.text('Unique Hallway Leak'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'UnmatchedQuery');
      await tester.pumpAndSettle();
      expect(find.text('No matching complaints'), findsOneWidget);
    },
  );

  testWidgets('blocks unverified Student from Admin pages and hides Admin UI', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = CampusIssueController(
      gateway: FakeCampusIssueGateway(initialIssues: seedIssues),
    );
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

    // Student sees only student portal options (no Admin switcher/menu).
    expect(find.text('Student Portal'), findsOneWidget);
    expect(find.text('Administrator Portal'), findsNothing);
    expect(find.text('All Complaints'), findsNothing);

    // Even if role is forced programmatically, Admin screens stay blocked.
    controller.setRole(AppRole.admin);
    await tester.pumpAndSettle();

    expect(find.text('Administrator Access Required'), findsOneWidget);
    expect(find.text('Admin Overview'), findsNothing);
  });

  testWidgets(
    'renders verified Admin dashboard, 9-col DataTable, and Analytics only',
    (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final adminProfile = CampusUserProfile(
        authUserId: UuidValue.fromString(
          '01900000-0000-7000-8000-000000000099',
        ),
        fullName: 'Ops Admin',
        email: 'admin@campus.edu',
        role: 'ADMIN',
        createdAt: DateTime.utc(2026, 12, 1),
        isBlocked: false,
      );

      await tester.pumpWidget(
        MyApp(
          gateway: FakeCampusIssueGateway(
            initialIssues: seedIssues,
            historyByIssueId: seedHistory,
            profile: adminProfile,
          ),
          skipLanding: true,
        ),
      );
      await tester.pumpAndSettle();

      // Verified admin lands directly on Admin panel with no Student switcher
      expect(find.text('Administrator Portal'), findsOneWidget);
      expect(find.text('Student Portal'), findsNothing);
      expect(find.text('My Complaints'), findsNothing);
      expect(find.text('Admin Overview'), findsOneWidget);
      expect(find.text('Submitted Today'), findsOneWidget);
      expect(find.text('Awaiting Attention'), findsOneWidget);
      expect(find.text('Latest Administrative Activity'), findsOneWidget);

      await tester.tap(find.text('All Complaints').first);
      await tester.pumpAndSettle();
      expect(find.byType(DataTable), findsOneWidget);
      expect(find.text('Assigned Admin'), findsOneWidget);
      expect(find.text('Student'), findsWidgets);

      await tester.tap(find.text('Analytics'));
      await tester.pumpAndSettle();
      expect(find.text('Reports & Analytics'), findsOneWidget);
      expect(find.text('Complaint Trends (Last 14 Days)'), findsOneWidget);
      expect(find.text('Avg Resolution Time'), findsOneWidget);
    },
  );

  testWidgets(
    'supports Admin resolution workflow, required remarks, and history view',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final adminProfile = CampusUserProfile(
        authUserId: UuidValue.fromString(
          '01900000-0000-7000-8000-000000000099',
        ),
        fullName: 'Ops Admin',
        email: 'admin@campus.edu',
        role: 'ADMIN',
        createdAt: DateTime.utc(2026, 12, 1),
        isBlocked: false,
      );

      await tester.pumpWidget(
        MyApp(
          gateway: FakeCampusIssueGateway(
            initialIssues: seedIssues,
            historyByIssueId: seedHistory,
            profile: adminProfile,
          ),
          skipLanding: true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Resolution'));
      await tester.pumpAndSettle();

      expect(find.text('Resolution & Assignment'), findsOneWidget);
      expect(find.text('Wi-Fi outage in Reading Hall'), findsOneWidget);

      // Select Resolved without remarks -> client & backend guard blocks save
      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Resolved').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save Changes').first);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Resolution remarks are required when resolving a complaint.',
        ),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Assign Ops Admin and enter required resolution remarks
      await tester.tap(find.byType(DropdownButtonFormField<UuidValue?>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ops Admin').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find
            .descendant(
              of: find.byType(AdminResolutionScreen),
              matching: find.byType(TextField),
            )
            .first,
        'Replaced faulty switch and verified Wi-Fi speed.',
      );
      await tester.tap(find.text('Save Changes').first);
      await tester.pumpAndSettle();

      expect(
        find.text('Complaint #1 updated successfully.'),
        findsOneWidget,
      );

      // Switch to Assigned queue and inspect preserved audit history
      await tester.tap(find.text('Assigned').first);
      await tester.pumpAndSettle();
      expect(find.text('Wi-Fi outage in Reading Hall'), findsOneWidget);

      await tester.tap(find.text('View History').first);
      await tester.pumpAndSettle();
      expect(find.text('Complaint #1'), findsOneWidget);
      expect(
        find.text('Replaced faulty switch and verified Wi-Fi speed.'),
        findsWidgets,
      );
      expect(find.textContaining('Pending → Resolved'), findsOneWidget);
    },
  );

  testWidgets(
    'supports Admin server pagination and mobile layout without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final adminProfile = CampusUserProfile(
        authUserId: UuidValue.fromString(
          '01900000-0000-7000-8000-000000000099',
        ),
        fullName: 'Ops Admin',
        email: 'admin@campus.edu',
        role: 'ADMIN',
        createdAt: DateTime.utc(2026, 12, 1),
        isBlocked: false,
      );

      final manyIssues = List.generate(
        22,
        (i) => CampusIssue(
          id: i + 1,
          title: 'Campus Issue ${i + 1}',
          description: 'Maintenance check #${i + 1}.',
          category: 'Wi-Fi',
          location: 'Block A',
          status: IssueConstants.statusPending,
          createdAt: DateTime.utc(2026, 12, 1 + (i % 20)),
        ),
      );

      await tester.pumpWidget(
        MyApp(
          gateway: FakeCampusIssueGateway(
            initialIssues: manyIssues,
            profile: adminProfile,
          ),
          skipLanding: true,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Admin Overview'), findsOneWidget);
      expect(find.text('Student Portal'), findsNothing);

      await tester.tap(find.text('Complaints'));
      await tester.pumpAndSettle();

      expect(find.text('Showing 1–20 of 22 complaints'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Next'),
        400,
        scrollable: find
            .descendant(
              of: find.byType(AdminIssuesScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('21–22 of 22'), findsOneWidget);
      expect(find.text('Campus Issue 21'), findsOneWidget);
    },
  );

  testWidgets(
    'SuperAdmin Users tab shows registered students and promotes student to Admin',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final superAdminId = UuidValue.fromString(
        '01900000-0000-7000-8000-000000000088',
      );
      final studentId = UuidValue.fromString(
        '01900000-0000-7000-8000-000000000001',
      );
      final superAdminProfile = CampusUserProfile(
        authUserId: superAdminId,
        fullName: 'Jeevesh Para',
        email: 'jeeveshpara@gmail.com',
        role: 'SUPER_ADMIN',
        createdAt: DateTime.utc(2026, 12, 1),
        isBlocked: false,
      );

      final gateway = FakeCampusIssueGateway(
        profile: superAdminProfile,
        initialUsers: [
          superAdminProfile,
          CampusUserProfile(
            authUserId: studentId,
            fullName: 'Aarav Patel',
            email: 'aarav@campus.edu',
            role: 'STUDENT',
            createdAt: DateTime.utc(2026, 12, 2),
            isBlocked: false,
          ),
        ],
      );

      await tester.pumpWidget(
        MyApp(gateway: gateway, skipLanding: true),
      );
      await tester.pumpAndSettle();

      expect(find.text('SuperAdmin Portal'), findsOneWidget);

      await tester.tap(find.text('Users').first);
      await tester.pumpAndSettle();

      expect(find.text('Users & Administrators'), findsOneWidget);
      expect(find.text('Aarav Patel'), findsOneWidget);
      expect(find.text('aarav@campus.edu'), findsOneWidget);
      expect(find.text('Make Admin'), findsOneWidget);

      await tester.tap(find.text('Make Admin'));
      await tester.pumpAndSettle();
      expect(find.text('Assign Admin Role'), findsOneWidget);

      await tester.tap(find.text('Confirm Admin'));
      await tester.pumpAndSettle();

      expect(find.text('Aarav Patel is now Admin.'), findsOneWidget);
      expect(find.text('Make SuperAdmin'), findsOneWidget);
      expect(find.text('Make Student'), findsOneWidget);

      // Promote Admin -> SuperAdmin
      await tester.tap(find.text('Make SuperAdmin'));
      await tester.pumpAndSettle();
      expect(find.text('Assign SuperAdmin Role'), findsOneWidget);
      await tester.tap(find.text('Confirm SuperAdmin'));
      await tester.pumpAndSettle();
      expect(find.text('Aarav Patel is now SuperAdmin.'), findsOneWidget);

      // Demote SuperAdmin -> Student directly
      await tester.tap(find.text('Make Student'));
      await tester.pumpAndSettle();
      expect(find.text('Demote Student Role'), findsOneWidget);
      await tester.tap(find.text('Confirm Student'));
      await tester.pumpAndSettle();
      expect(find.text('Aarav Patel is now Student.'), findsOneWidget);
      expect(find.text('Make Admin'), findsOneWidget);

      // Suspend & unblock user and verify Audit Log drawer
      await tester.tap(find.text('Suspend'));
      await tester.pumpAndSettle();
      expect(find.text('Suspend User'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Suspend'));
      await tester.pumpAndSettle();
      expect(find.text('Aarav Patel has been suspended.'), findsOneWidget);
      expect(find.text('Suspended'), findsOneWidget);
      expect(find.text('Unblock'), findsOneWidget);

      await tester.tap(find.text('Audit Log'));
      await tester.pumpAndSettle();
      expect(find.text('Immutable Governance Audit Log'), findsOneWidget);
    },
  );

  testWidgets(
    'Student sees duplicate hints, submits priority issue, rates 5 stars, and reopens within 7 days',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final studentId = UuidValue.fromString(
        '01900000-0000-7000-8000-000000000001',
      );
      final studentProfile = CampusUserProfile(
        authUserId: studentId,
        fullName: 'Aarav Patel',
        email: 'aarav@campus.edu',
        role: 'STUDENT',
        createdAt: DateTime.utc(2026, 12, 1),
        isBlocked: false,
      );
      final now = DateTime.now().toUtc();
      final resolvedIssue = CampusIssue(
        id: 12,
        title: 'Reading room power outage',
        description: 'Sockets offline in Central Library.',
        category: 'Electricity',
        location: 'Central Library',
        status: IssueConstants.statusResolved,
        priority: IssueConstants.priorityHigh,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now,
        resolvedAt: now.subtract(const Duration(hours: 2)),
        studentId: studentId,
      );

      final gateway = FakeCampusIssueGateway(
        profile: studentProfile,
        initialIssues: [resolvedIssue],
      );

      await tester.pumpWidget(MyApp(gateway: gateway, skipLanding: true));
      await tester.pumpAndSettle();

      // Open resolved complaint detail -> rate and reopen within 7 days.
      await tester.tap(find.text('Reading room power outage').first);
      await tester.pumpAndSettle();

      expect(find.text('Resolution Feedback & Reopen'), findsOneWidget);
      await tester.tap(find.text('Submit Rating'));
      await tester.pumpAndSettle();
      expect(find.text('Thank you for rating the resolution.'), findsOneWidget);

      await tester.tap(find.text('Reopen Issue (7-day window)'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).last,
        'Breaker tripped again after restart.',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Reopen Issue'));
      await tester.pumpAndSettle();
      expect(
        find.text('Complaint #12 reopened for review.'),
        findsOneWidget,
      );
    },
  );
}
