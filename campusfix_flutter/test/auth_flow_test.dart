// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:campusfix_flutter/auth/persistent_auth_storage.dart';
import 'package:campusfix_flutter/core/theme/app_theme.dart';
import 'package:campusfix_flutter/main.dart';
import 'package:campusfix_flutter/data/auth_gateway.dart';
import 'package:campusfix_client/campusfix_client.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';

import 'campus_issue_controller_test.dart';

class _InMemoryKeyValueStore implements KeyValueStorage {
  final Map<String, String> data = {};

  @override
  Future<String?> get(String key) async => data[key];

  @override
  Future<void> set(String key, String? value) async {
    if (value == null) {
      data.remove(key);
    } else {
      data[key] = value;
    }
  }
}

class FakeCampusAuthGateway implements CampusAuthGateway {
  FakeCampusAuthGateway({
    this.authenticated = false,
    this.loginShouldFailInvalid = false,
    this.onSignedInRole = 'STUDENT',
    this.issueGateway,
  });

  bool authenticated;
  bool loginShouldFailInvalid;
  String onSignedInRole;
  final FakeCampusIssueGateway? issueGateway;

  String? lastLoginEmail;
  bool? lastRememberMe;
  String? lastRegisteredName;
  bool loggedOutAllDevices = false;

  static final _studentId = UuidValue.fromString(
    '01900000-0000-7000-8000-000000000011',
  );
  static final _adminId = UuidValue.fromString(
    '01900000-0000-7000-8000-000000000099',
  );
  static final _reqId = UuidValue.fromString(
    '01900000-0000-7000-8000-000000000123',
  );

  @override
  bool get isAuthenticated => authenticated;

  AuthSuccess _authSuccessForRole(String role) => AuthSuccess(
    authStrategy: 'jwt',
    token: 'test-jwt-token',
    tokenExpiresAt: DateTime.utc(2027, 1, 1),
    refreshToken: 'test-refresh-token',
    authUserId: role == 'ADMIN' ? _adminId : _studentId,
    scopeNames: role == 'ADMIN' ? {'student', 'admin'} : {'student'},
  );

  @override
  Future<AuthSuccess> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    if (loginShouldFailInvalid) {
      throw EmailAccountLoginException(
        reason: EmailAccountLoginExceptionReason.invalidCredentials,
      );
    }
    lastLoginEmail = email;
    lastRememberMe = rememberMe;
    authenticated = true;
    final role = onSignedInRole.toUpperCase();
    issueGateway?.profile = CampusUserProfile(
      authUserId: role == 'ADMIN' ? _adminId : _studentId,
      fullName: role == 'ADMIN' ? 'Ops Admin' : 'Aarav Patel',
      email: email,
      role: role,
      createdAt: DateTime.utc(2026, 12, 1),
      isBlocked: false,
    );
    return _authSuccessForRole(role);
  }

  String? lastRegisteredCampusSlug;
  final List<TenantPublicConfig> activeCampuses = [
    TenantPublicConfig(
      organizationId: 1,
      name: 'CampusFix Main Campus',
      slug: 'default',
      allowedEmailDomains: const [],
      requireDomainMatch: false,
      categories: const [
        'Wi-Fi',
        'Electricity',
        'Classroom',
        'Water',
        'Cleanliness',
        'Other',
      ],
      buildings: const ['Central Library', 'Block A'],
    ),
  ];

  @override
  Future<UuidValue> startRegistration({
    required String email,
    String? campusSlug,
  }) async {
    lastRegisteredCampusSlug = campusSlug;
    return _reqId;
  }

  @override
  Future<UuidValue> startCollegeOnboarding({
    required String email,
    required String collegeName,
    required String slug,
  }) async {
    lastOnboardedCollegeSlug = slug;
    return _reqId;
  }

  @override
  Future<AuthSuccess> finishCollegeRegistration({
    required String registrationToken,
    required String password,
    required String fullName,
    required String collegeName,
    required String slug,
    String? allowedEmailDomains,
    bool requireDomainMatch = false,
    List<String>? buildings,
  }) async {
    lastRegisteredName = fullName;
    lastOnboardedCollegeSlug = slug;
    authenticated = true;
    activeCampuses.add(
      TenantPublicConfig(
        organizationId: activeCampuses.length + 1,
        name: collegeName,
        slug: slug,
        allowedEmailDomains:
            allowedEmailDomains != null && allowedEmailDomains.trim().isNotEmpty
            ? allowedEmailDomains.split(',').map((e) => e.trim()).toList()
            : const [],
        requireDomainMatch: requireDomainMatch,
        categories: const [
          'Wi-Fi',
          'Electricity',
          'Classroom',
          'Water',
          'Cleanliness',
          'Other',
        ],
        buildings: buildings != null && buildings.isNotEmpty
            ? buildings
            : const ['Central Library', 'Block A'],
      ),
    );
    issueGateway?.profile = CampusUserProfile(
      authUserId: _adminId,
      fullName: fullName,
      email: 'admin@$slug.edu',
      role: 'ADMIN',
      createdAt: DateTime.utc(2026, 12, 26),
      isBlocked: false,
      organizationId: activeCampuses.length,
      organizationName: collegeName,
      organizationSlug: slug,
    );
    return _authSuccessForRole('ADMIN');
  }

  String? lastOnboardedCollegeSlug;

  @override
  Future<TenantPublicConfig> resolveCampus({String? host, String? slug}) async {
    final target = slug?.trim().toLowerCase();
    return activeCampuses.where((c) => c.slug == target).firstOrNull ??
        activeCampuses.first;
  }

  @override
  Future<List<TenantPublicConfig>> listActiveCampuses() async => activeCampuses;

  @override
  Future<String> verifyRegistrationCode({
    required UuidValue accountRequestId,
    required String verificationCode,
  }) async {
    if (verificationCode != '12345678') {
      throw EmailAccountRequestException(
        reason: EmailAccountRequestExceptionReason.invalid,
      );
    }
    return 'reg-token';
  }

  @override
  Future<AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
    required String fullName,
  }) async {
    lastRegisteredName = fullName;
    authenticated = true;
    issueGateway?.profile = CampusUserProfile(
      authUserId: _studentId,
      fullName: fullName,
      email: 'newstudent@campus.test',
      role: 'STUDENT',
      createdAt: DateTime.utc(2026, 12, 24),
      isBlocked: false,
    );
    return _authSuccessForRole('STUDENT');
  }

  @override
  Future<UuidValue> startPasswordReset({required String email}) async => _reqId;

  @override
  Future<String> verifyPasswordResetCode({
    required UuidValue passwordResetRequestId,
    required String verificationCode,
  }) async {
    if (verificationCode != '87654321') {
      throw EmailAccountPasswordResetException(
        reason: EmailAccountPasswordResetExceptionReason.invalid,
      );
    }
    return 'reset-token';
  }

  @override
  Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) async {}

  @override
  Future<CampusUserProfile> updateFullName(String fullName) async {
    final current = issueGateway?.profile;
    final updated = CampusUserProfile(
      authUserId: current?.authUserId ?? _studentId,
      fullName: fullName,
      email: current?.email ?? 'student@campus.test',
      role: current?.role ?? 'STUDENT',
      createdAt: current?.createdAt ?? DateTime.utc(2026, 12, 1),
      isBlocked: false,
    );
    issueGateway?.profile = updated;
    return updated;
  }

  @override
  Future<bool> verifyIsAdmin() async => onSignedInRole.toUpperCase() == 'ADMIN';

  @override
  Future<void> logout({bool allDevices = false}) async {
    authenticated = false;
    loggedOutAllDevices = allDevices;
    issueGateway?.profile = null;
  }

  @override
  String friendlyAuthError(Object error) =>
      ServerpodAuthGateway().friendlyAuthError(error);
}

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

  group('CampusFixAuthStorage persistence', () {
    test(
      'persists AuthSuccess across restarts when rememberMe is enabled',
      () async {
        final backingStore = _InMemoryKeyValueStore();
        final storage1 = CampusFixAuthStorage(keyValueStorage: backingStore);
        final sample = AuthSuccess(
          authStrategy: 'jwt',
          token: 'jwt-abc',
          tokenExpiresAt: DateTime.utc(2027, 1, 1),
          refreshToken: 'refresh-xyz',
          authUserId: UuidValue.fromString(
            '01900000-0000-7000-8000-000000000011',
          ),
          scopeNames: {'student'},
        );

        await storage1.setPersistenceEnabled(true);
        await storage1.set(sample);
        expect(backingStore.data, isNotEmpty);

        // Simulate browser refresh / app cold restart with a fresh storage instance.
        final storage2 = CampusFixAuthStorage(keyValueStorage: backingStore);
        final manager2 = ClientAuthSessionManager(storage: storage2);
        await manager2.restore();
        expect(manager2.isAuthenticated, isTrue);
        expect(manager2.authInfo?.token, 'jwt-abc');

        // Disabling persistence removes stored credentials on restart.
        await storage2.setPersistenceEnabled(false);
        final storage3 = CampusFixAuthStorage(keyValueStorage: backingStore);
        expect(await storage3.get(), isNull);
      },
    );
  });

  group('Milestone 6 Auth UI wiring', () {
    testWidgets(
      'LoginScreen serves student login only without Admin toggle',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final issueGateway = FakeCampusIssueGateway();
        final authGateway = FakeCampusAuthGateway(
          loginShouldFailInvalid: true,
          onSignedInRole: 'STUDENT',
          issueGateway: issueGateway,
        );

        await tester.pumpWidget(
          MyApp(gateway: issueGateway, authGateway: authGateway),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Sign In'));
        await tester.pumpAndSettle();

        expect(find.text('Student Sign In'), findsOneWidget);
        expect(find.text('Admin'), findsNothing);

        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'student@campus.test');
        await tester.enterText(fields.at(1), 'Password123!');
        await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
        await tester.pumpAndSettle();

        expect(find.text('Incorrect email or password.'), findsOneWidget);

        authGateway.loginShouldFailInvalid = false;
        await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
        await tester.pumpAndSettle();

        expect(find.text('Welcome back, Aarav Patel'), findsOneWidget);
        expect(authGateway.lastRememberMe, isTrue);
      },
    );

    testWidgets(
      'Dedicated AdminLoginScreen rejects students and admits verified admins',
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

        // Scroll to and open separate Admin Portal login screen
        final adminCta = find.text('Administrator Sign In');
        await tester.ensureVisible(adminCta);
        await tester.pumpAndSettle();
        await tester.tap(adminCta);
        await tester.pumpAndSettle();
        expect(find.text('Administrator Sign In'), findsOneWidget);
        expect(find.text('Create account'), findsNothing);

        // Non-admin student account is denied and logged out immediately
        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'student@campus.test');
        await tester.enterText(fields.at(1), 'Password123!');
        await tester.ensureVisible(
          find.widgetWithText(FilledButton, 'Sign In to Admin Portal'),
        );
        await tester.tap(
          find.widgetWithText(FilledButton, 'Sign In to Admin Portal'),
        );
        await tester.pumpAndSettle();

        expect(
          find.textContaining(
            'Access denied: this account does not have administrator',
          ),
          findsOneWidget,
        );
        expect(authGateway.authenticated, isFalse);

        // Verified admin account logs cleanly into Admin Overview
        authGateway.onSignedInRole = 'ADMIN';
        await tester.enterText(fields.at(0), 'admin@campus.test');
        await tester.enterText(fields.at(1), 'AdminPass123!');
        await tester.tap(
          find.widgetWithText(FilledButton, 'Sign In to Admin Portal'),
        );
        await tester.pumpAndSettle();

        expect(authGateway.authenticated, isTrue);
        expect(find.text('Admin Overview'), findsOneWidget);
        expect(find.text('Administrator Portal'), findsOneWidget);
        expect(find.text('Student Portal'), findsNothing);
        expect(find.text('My Complaints'), findsNothing);
      },
    );

    testWidgets(
      'Direct initialAdminPortal route launches AdminLoginScreen and switches URL/screen cleanly',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final recordedRoutes = <String>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.navigation, (call) async {
              if (call.method == 'routeInformationUpdated') {
                final args = call.arguments as Map<Object?, Object?>?;
                final uri = args?['uri']?.toString();
                if (uri != null) recordedRoutes.add(uri);
              }
              return null;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.navigation, null);
        });

        final issueGateway = FakeCampusIssueGateway();
        final authGateway = FakeCampusAuthGateway(
          onSignedInRole: 'ADMIN',
          issueGateway: issueGateway,
        );

        await tester.pumpWidget(
          MyApp(
            gateway: issueGateway,
            authGateway: authGateway,
            initialAdminPortal: true,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Administrator Sign In'), findsOneWidget);
        expect(recordedRoutes.last, '/admin');

        await tester.tap(find.text('Not an administrator? Student Sign In'));
        await tester.pumpAndSettle();
        expect(find.text('Student Sign In'), findsOneWidget);
        expect(recordedRoutes.last, '/login');

        await tester.tap(find.byTooltip('Back to CampusFix Home'));
        await tester.pumpAndSettle();
        expect(
          find.text('A Better Campus Starts With a Report.'),
          findsOneWidget,
        );
        expect(recordedRoutes.last, '/');
      },
    );

    testWidgets(
      'Direct /register and /forgot-password routes open dedicated pages and switch routes cleanly',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final recordedRoutes = <String>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.navigation, (call) async {
              if (call.method == 'routeInformationUpdated') {
                final args = call.arguments as Map<Object?, Object?>?;
                final uri = args?['uri']?.toString();
                if (uri != null) recordedRoutes.add(uri);
              }
              return null;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.navigation, null);
        });

        final issueGateway = FakeCampusIssueGateway();
        final authGateway = FakeCampusAuthGateway(issueGateway: issueGateway);

        await tester.pumpWidget(
          MyApp(
            key: const ValueKey('direct-register'),
            gateway: issueGateway,
            authGateway: authGateway,
            initialRoutePath: '/register',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Create your CampusFix account'), findsOneWidget);
        expect(recordedRoutes.last, '/register');

        await tester.tap(find.text('Sign In'));
        await tester.pumpAndSettle();
        expect(find.text('Student Sign In'), findsOneWidget);
        expect(recordedRoutes.last, '/login');

        await tester.tap(find.text('Forgot password?'));
        await tester.pumpAndSettle();
        expect(find.text('Forgot your password?'), findsOneWidget);
        expect(recordedRoutes.last, '/forgot-password');

        await tester.pumpWidget(
          MyApp(
            key: const ValueKey('direct-forgot'),
            gateway: issueGateway,
            authGateway: authGateway,
            initialRoutePath: '/forgot-password',
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Forgot your password?'), findsOneWidget);
        expect(recordedRoutes.last, '/forgot-password');

        await tester.tap(find.text('Sign In'));
        await tester.pumpAndSettle();
        expect(find.text('Student Sign In'), findsOneWidget);
        expect(recordedRoutes.last, '/login');
      },
    );

    testWidgets(
      'RegisterScreen completes 2-step verification and signs user in',
      (
        tester,
      ) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final issueGateway = FakeCampusIssueGateway();
        final authGateway = FakeCampusAuthGateway(issueGateway: issueGateway);

        await tester.pumpWidget(
          MyApp(gateway: issueGateway, authGateway: authGateway),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Get Started').first);
        await tester.pumpAndSettle();

        final step1Fields = find.byType(TextFormField);
        await tester.enterText(step1Fields.at(0), 'Maya Verma');
        await tester.enterText(step1Fields.at(1), 'maya@campus.test');
        await tester.enterText(step1Fields.at(2), 'StrongPass123');
        await tester.enterText(step1Fields.at(3), 'StrongPass123');
        await tester.ensureVisible(
          find.widgetWithText(FilledButton, 'Create Account'),
        );
        await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
        await tester.pumpAndSettle();

        expect(find.text('Verify your campus email'), findsOneWidget);
        await tester.enterText(find.byType(TextFormField).first, '12345678');
        await tester.tap(find.text('Verify & Complete Sign Up'));
        await tester.pumpAndSettle();

        expect(authGateway.lastRegisteredName, 'Maya Verma');
        expect(find.text('Welcome back, Maya Verma'), findsOneWidget);
      },
    );

    testWidgets('ForgotPasswordScreen completes 3-step password reset flow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final issueGateway = FakeCampusIssueGateway();
      final authGateway = FakeCampusAuthGateway(issueGateway: issueGateway);

      await tester.pumpWidget(
        MyApp(gateway: issueGateway, authGateway: authGateway),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).first,
        'maya@campus.test',
      );
      await tester.tap(find.text('Send Reset Code'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, '87654321');
      await tester.tap(find.text('Verify Code'));
      await tester.pumpAndSettle();

      final pwFields = find.byType(TextFormField);
      await tester.enterText(pwFields.at(0), 'NewPass1234!');
      await tester.enterText(pwFields.at(1), 'NewPass1234!');
      await tester.tap(find.text('Update Password'));
      await tester.pumpAndSettle();

      expect(find.text('Password updated'), findsOneWidget);
    });

    testWidgets('Restores persisted session on launch and supports Sign Out', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final issueGateway = FakeCampusIssueGateway(
        profile: CampusUserProfile(
          authUserId: UuidValue.fromString(
            '01900000-0000-7000-8000-000000000099',
          ),
          fullName: 'Ops Admin',
          email: 'admin@campus.test',
          role: 'ADMIN',
          createdAt: DateTime.utc(2026, 12, 1),
          isBlocked: false,
        ),
      );
      final authGateway = FakeCampusAuthGateway(
        authenticated: true,
        onSignedInRole: 'ADMIN',
        issueGateway: issueGateway,
      );

      // Should skip RoleLandingScreen automatically when already authenticated.
      await tester.pumpWidget(
        MyApp(gateway: issueGateway, authGateway: authGateway),
      );
      await tester.pumpAndSettle();

      expect(find.text('Admin Overview'), findsOneWidget);
      // Both sidebar and top bar expose Logout directly from the workspace.
      expect(find.text('Logout'), findsNWidgets(2));

      await tester.tap(find.text('Profile').first);
      await tester.pumpAndSettle();
      expect(find.text('admin@campus.test'), findsOneWidget);

      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      expect(authGateway.authenticated, isFalse);
      expect(
        find.text('A Better Campus Starts With a Report.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'Supports direct Logout from shell top bar and authenticated homepage',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final issueGateway = FakeCampusIssueGateway(
          profile: CampusUserProfile(
            authUserId: UuidValue.fromString(
              '01900000-0000-7000-8000-000000000099',
            ),
            fullName: 'Ops Admin',
            email: 'admin@campus.test',
            role: 'ADMIN',
            createdAt: DateTime.utc(2026, 12, 1),
            isBlocked: false,
          ),
        );
        final authGateway = FakeCampusAuthGateway(
          authenticated: true,
          onSignedInRole: 'ADMIN',
          issueGateway: issueGateway,
        );

        await tester.pumpWidget(
          MyApp(gateway: issueGateway, authGateway: authGateway),
        );
        await tester.pumpAndSettle();

        // Navigate back to homepage while still signed in: Logout stays visible,
        // and Admin-only homepage actions hide student-only CTAs.
        await tester.tap(find.text('CampusFix Home'));
        await tester.pumpAndSettle();
        expect(find.text('Admin Dashboard'), findsWidgets);
        expect(find.text('Logout'), findsWidgets);
        expect(find.text('Student Sign In'), findsNothing);
        expect(find.text('Report Your First Issue'), findsNothing);

        // Return to workspace and log out from the top bar directly.
        await tester.tap(find.text('Admin Dashboard').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Logout').last);
        await tester.pumpAndSettle();

        expect(authGateway.authenticated, isFalse);
        expect(
          find.text('A Better Campus Starts With a Report.'),
          findsOneWidget,
        );
        expect(find.text('Logout'), findsNothing);
      },
    );

    testWidgets(
      'AdminResolutionScreen handles former-admin assignment without dropdown crash',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final formerAdminId = UuidValue.fromString(
          '01900000-0000-7000-8000-000000000777',
        );
        final activeAdminId = UuidValue.fromString(
          '01900000-0000-7000-8000-000000000099',
        );
        final issueGateway = FakeCampusIssueGateway(
          initialIssues: [
            CampusIssue(
              id: 50,
              title: 'Lab air conditioning leak',
              description: 'Water pooling under lab AC unit.',
              category: 'Other',
              location: 'Science Lab 2',
              status: 'Pending',
              assignedAdminId: formerAdminId,
              createdAt: DateTime.utc(2026, 12, 23, 8),
            ),
          ],
          profile: CampusUserProfile(
            authUserId: activeAdminId,
            fullName: 'Ops Admin',
            email: 'admin@campus.test',
            role: 'ADMIN',
            createdAt: DateTime.utc(2026, 12, 1),
            isBlocked: false,
          ),
        );
        final authGateway = FakeCampusAuthGateway(
          authenticated: true,
          onSignedInRole: 'ADMIN',
          issueGateway: issueGateway,
        );

        await tester.pumpWidget(
          MyApp(gateway: issueGateway, authGateway: authGateway),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Resolution'));
        await tester.pumpAndSettle();

        expect(find.text('Lab air conditioning leak'), findsOneWidget);
        expect(find.text('Ops Admin'), findsWidgets);
      },
    );
  });
}
