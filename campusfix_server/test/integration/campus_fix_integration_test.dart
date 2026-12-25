import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:campusfix_server/src/auth/campus_fix_auth.dart';
import 'package:campusfix_server/src/campus_issues/campus_fix_ops_service.dart';
import 'package:campusfix_server/src/campus_issues/campus_issue_constants.dart';
import 'package:campusfix_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

String _randomTestSecret() {
  final rng = Random.secure();
  final bytes = List<int>.generate(24, (_) => rng.nextInt(256));
  return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

void main() {
  final lastVerificationCodes = <String, String>{};
  const allowlistedRbacAdminEmail = 'admin-rbac@campusfix.test';
  const allowlistedIssuesAdminEmail = 'admin-issues@campusfix.test';
  const allowlistedDetailedAdminEmail = 'admin-detailed@campusfix.test';
  const allowlistedAssignAdmin1Email = 'admin-assign-1@campusfix.test';
  const allowlistedAssignAdmin2Email = 'admin-assign-2@campusfix.test';
  const allowlistedReopenAdminEmail = 'admin-reopen@campusfix.test';
  const allowlistedDeleteAdminEmail = 'admin-delete@campusfix.test';
  const allowlistedMediaAdminEmail = 'admin-media@campusfix.test';
  const allowlistedNotifAdminEmail = 'admin-notif@campusfix.test';
  const allowlistedTenantSuperAdminEmail = 'superadmin-tenant@campusfix.test';
  const allowlistedDefaultTenantAdminEmail =
      'admin-default-tenant@campusfix.test';
  const allowlistedSuperAdminEmail = 'superadmin@campusfix.test';
  const allowlistedGovSuperAdminEmail = 'superadmin-gov@campusfix.test';
  const allowlistedDeptSuperAdminEmail = 'superadmin-dept@campusfix.test';
  const allowlistedSlaSuperAdminEmail = 'superadmin-sla@campusfix.test';
  const superAdminAllowlist = {
    allowlistedSuperAdminEmail,
    allowlistedGovSuperAdminEmail,
    allowlistedDeptSuperAdminEmail,
    allowlistedSlaSuperAdminEmail,
    allowlistedTenantSuperAdminEmail,
  };
  const adminAllowlist = {
    allowlistedRbacAdminEmail,
    allowlistedIssuesAdminEmail,
    allowlistedDetailedAdminEmail,
    allowlistedAssignAdmin1Email,
    allowlistedAssignAdmin2Email,
    allowlistedReopenAdminEmail,
    allowlistedDeleteAdminEmail,
    allowlistedMediaAdminEmail,
    allowlistedNotifAdminEmail,
    allowlistedDefaultTenantAdminEmail,
  };

  AuthServices.set(
    tokenManagerBuilders: [
      JwtConfig(
        algorithm: JwtAlgorithm.hmacSha512(SecretKey(_randomTestSecret())),
        refreshTokenHashPepper: _randomTestSecret(),
      ),
    ],
    identityProviderBuilders: [
      EmailIdpConfig(
        secretHashPepper: _randomTestSecret(),
        sendRegistrationVerificationCode:
            (
              session, {
              required email,
              required accountRequestId,
              required verificationCode,
              required transaction,
            }) {
              lastVerificationCodes[email.toLowerCase()] = verificationCode;
            },
        sendPasswordResetVerificationCode:
            (
              session, {
              required email,
              required passwordResetRequestId,
              required verificationCode,
              required transaction,
            }) {
              lastVerificationCodes[email.toLowerCase()] = verificationCode;
            },
        onAfterAccountCreated:
            (
              session, {
              required email,
              required authUserId,
              required emailAccountId,
              required transaction,
            }) async {
              await assignInitialRoleScopes(
                session,
                email: email,
                authUserId: authUserId,
                adminEmailAllowlist: adminAllowlist,
                superAdminEmailAllowlist: superAdminAllowlist,
                transaction: transaction,
              );
            },
      ),
    ],
  );

  withServerpod(
    'Given CampusFix auth, RBAC, and status history',
    ephemeralDatabase: true,
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      Future<({UuidValue id, TestSessionBuilder session})>
      registerAndAuthenticate({
        required String email,
        required String password,
      }) async {
        final requestId = await endpoints.emailIdp.startRegistration(
          sessionBuilder,
          email: email,
        );
        final code = lastVerificationCodes[email.toLowerCase()]!;
        final token = await endpoints.emailIdp.verifyRegistrationCode(
          sessionBuilder,
          accountRequestId: requestId,
          verificationCode: code,
        );
        final authSuccess = await endpoints.emailIdp.finishRegistration(
          sessionBuilder,
          registrationToken: token,
          password: password,
        );

        final authSession = sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            authSuccess.authUserId.toString(),
            authSuccess.scopeNames.map((s) => Scope(s)).toSet(),
            authId: authSuccess.token,
          ),
        );
        return (id: authSuccess.authUserId, session: authSession);
      }

      test('rejects unauthenticated requests to protected endpoints', () async {
        await expectLater(
          () => endpoints.userProfile.me(sessionBuilder),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'unauthorized',
            ),
          ),
        );
        await expectLater(
          () => endpoints.campusIssue.list(sessionBuilder),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'unauthorized',
            ),
          ),
        );
        await expectLater(
          () => endpoints.campusIssue.create(
            sessionBuilder,
            'Wi-Fi down',
            'Wi-Fi stopped working in library.',
            'Wi-Fi',
            'Central Library',
          ),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'unauthorized',
            ),
          ),
        );
        await expectLater(
          () => endpoints.campusIssue.getStats(sessionBuilder),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'unauthorized',
            ),
          ),
        );
        await expectLater(
          () => endpoints.idea.list(sessionBuilder),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'unauthorized',
            ),
          ),
        );
        await expectLater(
          () => endpoints.idea.create(sessionBuilder, 'Test', 'other'),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'unauthorized',
            ),
          ),
        );
        await expectLater(
          () => endpoints.campusIssue.listAllDetailed(
            sessionBuilder,
            onlyUnassigned: false,
            onlyAssigned: false,
            openOnly: false,
            limit: 20,
            offset: 0,
          ),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'unauthorized',
            ),
          ),
        );
        await expectLater(
          () => endpoints.campusIssue.updateStatus(
            sessionBuilder,
            1,
            CampusIssueConstants.statusInProgress,
          ),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'unauthorized',
            ),
          ),
        );
        await expectLater(
          () => endpoints.campusIssue.assign(sessionBuilder, 1, null),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'unauthorized',
            ),
          ),
        );
        await expectLater(
          () => endpoints.campusIssue.addRemark(
            sessionBuilder,
            1,
            'Unauthorized',
          ),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'unauthorized',
            ),
          ),
        );
      });

      test('assigns STUDENT by default and ADMIN only via allowlist', () async {
        final student = await registerAndAuthenticate(
          email: 'student1@campusfix.test',
          password: _randomTestSecret(),
        );
        final admin = await registerAndAuthenticate(
          email: allowlistedRbacAdminEmail,
          password: _randomTestSecret(),
        );

        expect(
          await endpoints.userProfile.verifyRole(student.session),
          CampusFixRoles.student,
        );
        expect(
          await endpoints.userProfile.verifyRole(admin.session),
          CampusFixRoles.admin,
        );

        final updated = await endpoints.userProfile.updateFullName(
          student.session,
          'Riya Sharma',
        );
        expect(updated.fullName, 'Riya Sharma');
        expect(updated.role, CampusFixRoles.student);

        // Student cannot escalate their own role or list admins.
        await expectLater(
          () => endpoints.userProfile.setUserRole(
            student.session,
            student.id,
            CampusFixRoles.admin,
          ),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'forbidden',
            ),
          ),
        );
        await expectLater(
          () => endpoints.userProfile.listAdmins(student.session),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'forbidden',
            ),
          ),
        );

        final admins = await endpoints.userProfile.listAdmins(admin.session);
        expect(admins.map((a) => a.authUserId), contains(admin.id));
      });

      test('enforces student ownership and protects admin endpoints', () async {
        final studentA = await registerAndAuthenticate(
          email: 'student-a@campusfix.test',
          password: _randomTestSecret(),
        );
        final studentB = await registerAndAuthenticate(
          email: 'student-b@campusfix.test',
          password: _randomTestSecret(),
        );
        final admin = await registerAndAuthenticate(
          email: allowlistedIssuesAdminEmail,
          password: _randomTestSecret(),
        );

        final issueA = await endpoints.campusIssue.create(
          studentA.session,
          'Wi-Fi outage on 2nd floor',
          'Students cannot connect to campus Wi-Fi network.',
          'Wi-Fi',
          'Central Library',
        );
        final issueB = await endpoints.campusIssue.create(
          studentB.session,
          'Broken ceiling fan',
          'Ceiling fan near row B is making loud noises.',
          'Electricity',
          'Block A, Room 204',
        );

        // Legacy pre-M3 complaint with null studentId
        final legacySession = sessionBuilder.build();
        final legacyIssue = await CampusIssue.db.insertRow(
          legacySession,
          CampusIssue(
            title: 'Legacy water leak',
            description: 'Pre-M3 complaint preserved during migration.',
            category: 'Water',
            location: 'Hostel B',
            status: CampusIssueConstants.statusPending,
            createdAt: DateTime.utc(2026, 12, 20),
          ),
        );

        // Student A sees only their own complaint
        final listA = await endpoints.campusIssue.list(studentA.session);
        expect(listA.map((i) => i.id), [issueA.id]);

        // Student A cannot read Student B's or legacy complaint
        await expectLater(
          () => endpoints.campusIssue.getDetail(studentA.session, issueB.id!),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'forbidden',
            ),
          ),
        );
        await expectLater(
          () => endpoints.campusIssue.getDetail(
            studentA.session,
            legacyIssue.id!,
          ),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'forbidden',
            ),
          ),
        );

        // Student cannot invoke admin-only endpoints
        await expectLater(
          () => endpoints.campusIssue.listAll(
            studentA.session,
            limit: 100,
            offset: 0,
          ),
          throwsA(isA<CampusIssueException>()),
        );
        await expectLater(
          () => endpoints.campusIssue.getStats(studentA.session),
          throwsA(isA<CampusIssueException>()),
        );
        await expectLater(
          () => endpoints.campusIssue.assign(
            studentA.session,
            issueA.id!,
            admin.id,
          ),
          throwsA(isA<CampusIssueException>()),
        );
        await expectLater(
          () => endpoints.campusIssue.updateStatus(
            studentA.session,
            issueA.id!,
            CampusIssueConstants.statusInProgress,
          ),
          throwsA(isA<CampusIssueException>()),
        );

        // Admin sees all complaints including legacy record
        final allForAdmin = await endpoints.campusIssue.listAll(
          admin.session,
          limit: 100,
          offset: 0,
        );
        expect(
          allForAdmin.map((i) => i.id),
          containsAll([issueA.id, issueB.id, legacyIssue.id]),
        );

        // Admin cannot assign complaint to a STUDENT account
        await expectLater(
          () => endpoints.campusIssue.assign(
            admin.session,
            issueA.id!,
            studentB.id,
          ),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'validation_error',
            ),
          ),
        );

        // Full workflow: assign -> In Progress -> remark -> Resolved -> Reopen
        await endpoints.campusIssue.assign(
          admin.session,
          issueA.id!,
          admin.id,
        );
        final inProgress = await endpoints.campusIssue.updateStatus(
          admin.session,
          issueA.id!,
          CampusIssueConstants.statusInProgress,
          remarks: 'IT team dispatched.',
        );
        expect(inProgress.status, CampusIssueConstants.statusInProgress);
        expect(inProgress.resolvedAt, isNull);

        await endpoints.campusIssue.addRemark(
          admin.session,
          issueA.id!,
          'Replacing faulty access point.',
        );

        // Resolving without remarks must be rejected by the backend
        await expectLater(
          () => endpoints.campusIssue.updateStatus(
            admin.session,
            issueA.id!,
            CampusIssueConstants.statusResolved,
          ),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'validation_error',
            ),
          ),
        );

        final resolved = await endpoints.campusIssue.updateStatus(
          admin.session,
          issueA.id!,
          CampusIssueConstants.statusResolved,
          remarks: 'AP replaced and signal verified.',
        );
        expect(resolved.status, CampusIssueConstants.statusResolved);
        expect(resolved.resolvedAt, isNotNull);

        // Invalid transition rejected
        await expectLater(
          () => endpoints.campusIssue.updateStatus(
            admin.session,
            issueA.id!,
            CampusIssueConstants.statusPending,
          ),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'invalid_transition',
            ),
          ),
        );

        // Student A sees full audit trail in complaint_status_history
        final detail = await endpoints.campusIssue.getDetail(
          studentA.session,
          issueA.id!,
        );
        expect(detail.history.length, 5);
        expect(detail.history.first.previousStatus, isNull);
        expect(
          detail.history.first.newStatus,
          CampusIssueConstants.statusPending,
        );
        expect(
          detail.history.last.newStatus,
          CampusIssueConstants.statusResolved,
        );

        // Admin stats check
        final stats = await endpoints.campusIssue.getStats(admin.session);
        expect(stats.total, 3);
        expect(stats.pending, 2);
        expect(stats.inProgress, 0);
        expect(stats.resolved, 1);
        expect(stats.unassigned, 2);
        expect(stats.submittedToday, 2);
        expect(stats.awaitingAttention, 2);
        expect(stats.dailyTrend.length, 14);
        expect(stats.recentActivity, isNotEmpty);
        expect(stats.byLocation['Central Library'], 1);
        expect(stats.byLocation['Block A, Room 204'], 1);
        expect(stats.byCategory['Wi-Fi'], 1);
        expect(stats.byCategory['Electricity'], 1);
        expect(stats.byCategory['Water'], 1);
      });

      test('supports login and JWT refresh token rotation', () async {
        final password = _randomTestSecret();
        const email = 'refresh-user@campusfix.test';
        await registerAndAuthenticate(email: email, password: password);

        final loginSuccess = await endpoints.emailIdp.login(
          sessionBuilder,
          email: email,
          password: password,
        );
        expect(loginSuccess.refreshToken, isNotNull);

        final refreshed = await endpoints.jwtRefresh.refreshAccessToken(
          sessionBuilder,
          refreshToken: loginSuccess.refreshToken,
        );
        expect(refreshed.token, isNotEmpty);
        expect(refreshed.refreshToken, isNotNull);

        await expectLater(
          () => endpoints.emailIdp.login(
            sessionBuilder,
            email: email,
            password: 'wrong-password-123',
          ),
          throwsA(isA<EmailAccountLoginException>()),
        );
      });
    },
  );

  withServerpod(
    'Given expanded M3/M5 auth, listing, assignment, reopen, and soft-delete coverage',
    ephemeralDatabase: true,
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      Future<
        ({
          UuidValue id,
          String token,
          String? refreshToken,
          TestSessionBuilder session,
        })
      >
      registerAndAuthenticate({
        required String email,
        required String password,
      }) async {
        final requestId = await endpoints.emailIdp.startRegistration(
          sessionBuilder,
          email: email,
        );
        final code = lastVerificationCodes[email.toLowerCase()]!;
        final regToken = await endpoints.emailIdp.verifyRegistrationCode(
          sessionBuilder,
          accountRequestId: requestId,
          verificationCode: code,
        );
        final authSuccess = await endpoints.emailIdp.finishRegistration(
          sessionBuilder,
          registrationToken: regToken,
          password: password,
        );

        final authSession = sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            authSuccess.authUserId.toString(),
            authSuccess.scopeNames.map((s) => Scope(s)).toSet(),
            authId: authSuccess.token,
          ),
        );
        return (
          id: authSuccess.authUserId,
          token: authSuccess.token,
          refreshToken: authSuccess.refreshToken,
          session: authSession,
        );
      }

      test('revokes tokens on logout (single device and all devices)', () async {
        const email = 'logout-student@campusfix.test';
        final password = _randomTestSecret();
        final user = await registerAndAuthenticate(
          email: email,
          password: password,
        );

        // Two independent login sessions (device 1 & device 2)
        final device1 = await endpoints.emailIdp.login(
          sessionBuilder,
          email: email,
          password: password,
        );
        final device2 = await endpoints.emailIdp.login(
          sessionBuilder,
          email: email,
          password: password,
        );
        expect(device1.refreshToken, isNotNull);
        expect(device2.refreshToken, isNotNull);

        // Validate device 1 JWT via Serverpod token manager before logout
        final rawSession = sessionBuilder.build();
        final authInfo1 = await AuthServices.instance.tokenManager
            .validateToken(rawSession, device1.token);
        expect(authInfo1, isNotNull);
        expect(authInfo1!.authId, isNotNull);

        // Single-device sign-out (same operation as StatusEndpoint.signOutDevice)
        await AuthServices.instance.tokenManager.revokeToken(
          rawSession,
          tokenId: authInfo1.authId,
        );

        // Device 1 refresh token is now rejected
        await expectLater(
          () => endpoints.jwtRefresh.refreshAccessToken(
            sessionBuilder,
            refreshToken: device1.refreshToken,
          ),
          throwsA(isA<RefreshTokenNotFoundException>()),
        );

        // Device 2 refresh token still works until signOutAllDevices
        final refreshedDevice2 = await endpoints.jwtRefresh.refreshAccessToken(
          sessionBuilder,
          refreshToken: device2.refreshToken,
        );
        expect(refreshedDevice2.refreshToken, isNotNull);

        // Sign out all devices (same operation as StatusEndpoint.signOutAllDevices)
        await AuthServices.instance.tokenManager.revokeAllTokens(
          rawSession,
          authUserId: user.id,
        );
        await expectLater(
          () => endpoints.jwtRefresh.refreshAccessToken(
            sessionBuilder,
            refreshToken: refreshedDevice2.refreshToken,
          ),
          throwsA(isA<RefreshTokenNotFoundException>()),
        );

        // Unauthenticated session is rejected by protected endpoints
        await expectLater(
          () => endpoints.campusIssue.list(sessionBuilder),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'unauthorized',
            ),
          ),
        );
        await expectLater(
          () => endpoints.campusIssue.getStats(sessionBuilder),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'unauthorized',
            ),
          ),
        );
        await expectLater(
          () => endpoints.idea.list(sessionBuilder),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'unauthorized',
            ),
          ),
        );
        await expectLater(
          () => endpoints.idea.create(sessionBuilder, 'Test', 'other'),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'unauthorized',
            ),
          ),
        );
        await expectLater(
          () => endpoints.campusIssue.listAllDetailed(
            sessionBuilder,
            onlyUnassigned: false,
            onlyAssigned: false,
            openOnly: false,
            limit: 20,
            offset: 0,
          ),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'unauthorized',
            ),
          ),
        );
        await expectLater(
          () => endpoints.campusIssue.updateStatus(
            sessionBuilder,
            1,
            CampusIssueConstants.statusInProgress,
          ),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'unauthorized',
            ),
          ),
        );
        await expectLater(
          () => endpoints.campusIssue.assign(sessionBuilder, 1, null),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'unauthorized',
            ),
          ),
        );
        await expectLater(
          () => endpoints.campusIssue.addRemark(
            sessionBuilder,
            1,
            'Unauthorized',
          ),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'unauthorized',
            ),
          ),
        );
      });

      test(
        'completes full password reset flow and invalidates old password',
        () async {
          const email = 'reset-student@campusfix.test';
          final oldPassword = _randomTestSecret();
          final newPassword = _randomTestSecret();
          expect(newPassword, isNot(oldPassword));

          await registerAndAuthenticate(email: email, password: oldPassword);

          // 1. Start password reset
          final resetRequestId = await endpoints.emailIdp.startPasswordReset(
            sessionBuilder,
            email: email,
          );

          // 2. Retrieve verification code from test callback (never printed)
          final resetCode = lastVerificationCodes[email.toLowerCase()];
          expect(resetCode, isNotNull);
          expect(resetCode, isNotEmpty);

          // 3. Verify reset code
          final resetToken = await endpoints.emailIdp.verifyPasswordResetCode(
            sessionBuilder,
            passwordResetRequestId: resetRequestId,
            verificationCode: resetCode!,
          );
          expect(resetToken, isNotEmpty);

          // 4. Finish password reset
          await endpoints.emailIdp.finishPasswordReset(
            sessionBuilder,
            finishPasswordResetToken: resetToken,
            newPassword: newPassword,
          );

          // 5. Old password no longer works
          await expectLater(
            () => endpoints.emailIdp.login(
              sessionBuilder,
              email: email,
              password: oldPassword,
            ),
            throwsA(isA<EmailAccountLoginException>()),
          );

          // 6. New password works
          final loginSuccess = await endpoints.emailIdp.login(
            sessionBuilder,
            email: email,
            password: newPassword,
          );
          expect(loginSuccess.token, isNotEmpty);
          expect(loginSuccess.refreshToken, isNotNull);
        },
      );

      test(
        'supports admin listAllDetailed pagination, filtering, and email privacy',
        () async {
          final admin = await registerAndAuthenticate(
            email: allowlistedDetailedAdminEmail,
            password: _randomTestSecret(),
          );
          final namedStudent = await registerAndAuthenticate(
            email: 'student-detailed-named@campusfix.test',
            password: _randomTestSecret(),
          );
          const anonEmail = 'student-detailed-anon@campusfix.test';
          final anonStudent = await registerAndAuthenticate(
            email: anonEmail,
            password: _randomTestSecret(),
          );

          await endpoints.userProfile.updateFullName(
            namedStudent.session,
            'Named Student',
          );

          final issue1 = await endpoints.campusIssue.create(
            namedStudent.session,
            'Detailed Wi-Fi outage',
            'Access point unresponsive on floor two.',
            'Wi-Fi',
            'DetailedBlock-A',
          );
          final issue2 = await endpoints.campusIssue.create(
            anonStudent.session,
            'Detailed water leak',
            'Pipe leaking steadily near stairwell.',
            'Water',
            'DetailedBlock-B',
          );
          final issue3 = await endpoints.campusIssue.create(
            namedStudent.session,
            'Detailed classroom bulb',
            'Projector ceiling light flickers constantly.',
            'Electricity',
            'DetailedBlock-A',
          );

          await endpoints.campusIssue.updateStatus(
            admin.session,
            issue2.id!,
            CampusIssueConstants.statusInProgress,
            remarks: 'Plumber dispatched.',
          );

          // Students cannot access listAllDetailed
          await expectLater(
            () => endpoints.campusIssue.listAllDetailed(
              namedStudent.session,
              onlyUnassigned: false,
              onlyAssigned: false,
              openOnly: false,
              limit: 20,
              offset: 0,
            ),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );

          // Admin pagination check (isolated to DetailedBlock prefix)
          final page1 = await endpoints.campusIssue.listAllDetailed(
            admin.session,
            location: 'DetailedBlock-',
            onlyUnassigned: false,
            onlyAssigned: false,
            openOnly: false,
            limit: 2,
            offset: 0,
          );
          expect(page1.totalCount, 3);
          expect(page1.items.length, 2);
          expect(page1.limit, 2);
          expect(page1.offset, 0);

          final page2 = await endpoints.campusIssue.listAllDetailed(
            admin.session,
            location: 'DetailedBlock-',
            onlyUnassigned: false,
            onlyAssigned: false,
            openOnly: false,
            limit: 2,
            offset: 2,
          );
          expect(page2.totalCount, 3);
          expect(page2.items.length, 1);

          final allDetailedIds = [
            ...page1.items.map((r) => r.issue.id),
            ...page2.items.map((r) => r.issue.id),
          ];
          expect(
            allDetailedIds,
            containsAll([issue1.id, issue2.id, issue3.id]),
          );

          // Status, category, and location filters
          final inProgressPage = await endpoints.campusIssue.listAllDetailed(
            admin.session,
            location: 'DetailedBlock-',
            status: CampusIssueConstants.statusInProgress,
            onlyUnassigned: false,
            onlyAssigned: false,
            openOnly: false,
            limit: 20,
            offset: 0,
          );
          expect(inProgressPage.totalCount, 1);
          expect(inProgressPage.items.single.issue.id, issue2.id);

          final wifiPage = await endpoints.campusIssue.listAllDetailed(
            admin.session,
            location: 'DetailedBlock-',
            category: 'Wi-Fi',
            onlyUnassigned: false,
            onlyAssigned: false,
            openOnly: false,
            limit: 20,
            offset: 0,
          );
          expect(wifiPage.totalCount, 1);
          expect(wifiPage.items.single.issue.id, issue1.id);

          // Safe display name fallback & zero student email exposure
          final anonRow = inProgressPage.items.single;
          expect(anonRow.studentDisplayName, 'Student');
          expect(anonRow.studentDisplayName, isNot(anonEmail));
          expect(anonRow.studentDisplayName?.contains('@'), isFalse);

          final namedRow = wifiPage.items.single;
          expect(namedRow.studentDisplayName, 'Named Student');

          // Assign issue1 to verify onlyAssigned, openOnly, #ID search, and date range
          await endpoints.campusIssue.assign(
            admin.session,
            issue1.id!,
            admin.id,
          );
          final assignedPage = await endpoints.campusIssue.listAllDetailed(
            admin.session,
            location: 'DetailedBlock-',
            onlyUnassigned: false,
            onlyAssigned: true,
            openOnly: true,
            assignedAdminId: admin.id,
            limit: 20,
            offset: 0,
          );
          expect(assignedPage.totalCount, 1);
          expect(assignedPage.items.single.issue.id, issue1.id);

          final unassignedPage = await endpoints.campusIssue.listAllDetailed(
            admin.session,
            location: 'DetailedBlock-',
            onlyUnassigned: true,
            onlyAssigned: false,
            openOnly: false,
            limit: 20,
            offset: 0,
          );
          expect(unassignedPage.totalCount, 2);

          final idSearchPage = await endpoints.campusIssue.listAllDetailed(
            admin.session,
            query: '#${issue3.id}',
            onlyUnassigned: false,
            onlyAssigned: false,
            openOnly: false,
            limit: 20,
            offset: 0,
          );
          expect(idSearchPage.totalCount, 1);
          expect(idSearchPage.items.single.issue.id, issue3.id);
        },
      );

      test(
        'supports assign, reassign, unassign, and rejects invalid assignees',
        () async {
          final admin1 = await registerAndAuthenticate(
            email: allowlistedAssignAdmin1Email,
            password: _randomTestSecret(),
          );
          final admin2 = await registerAndAuthenticate(
            email: allowlistedAssignAdmin2Email,
            password: _randomTestSecret(),
          );
          final student = await registerAndAuthenticate(
            email: 'student-assign@campusfix.test',
            password: _randomTestSecret(),
          );

          await endpoints.userProfile.updateFullName(
            admin1.session,
            'Admin One',
          );
          await endpoints.userProfile.updateFullName(
            admin2.session,
            'Admin Two',
          );

          final issue = await endpoints.campusIssue.create(
            student.session,
            'Broken corridor door',
            'Main latch on corridor door will not close.',
            'Classroom',
            'AssignBlock-1',
          );

          // Student cannot assign complaints
          await expectLater(
            () => endpoints.campusIssue.assign(
              student.session,
              issue.id!,
              admin1.id,
            ),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );

          // Invalid assignee (student account) rejected
          await expectLater(
            () => endpoints.campusIssue.assign(
              admin1.session,
              issue.id!,
              student.id,
            ),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'validation_error',
              ),
            ),
          );

          // Assign to admin1
          final assigned1 = await endpoints.campusIssue.assign(
            admin1.session,
            issue.id!,
            admin1.id,
          );
          expect(assigned1.assignedAdminId, admin1.id);

          // Reassign to admin2
          final reassigned = await endpoints.campusIssue.assign(
            admin1.session,
            issue.id!,
            admin2.id,
          );
          expect(reassigned.assignedAdminId, admin2.id);

          // Unassign using null
          final unassigned = await endpoints.campusIssue.assign(
            admin1.session,
            issue.id!,
            null,
          );
          expect(unassigned.assignedAdminId, isNull);

          // Verify all 4 history entries (submit + assign + reassign + unassign)
          final detail = await endpoints.campusIssue.getDetail(
            admin1.session,
            issue.id!,
          );
          expect(detail.history.length, 4);
          expect(detail.history[1].remarks, contains('Admin One'));
          expect(detail.history[2].remarks, contains('Admin Two'));
          expect(detail.history[3].remarks, 'Complaint unassigned.');
        },
      );

      test(
        'supports reopening resolved complaints and preserves status history',
        () async {
          final admin = await registerAndAuthenticate(
            email: allowlistedReopenAdminEmail,
            password: _randomTestSecret(),
          );
          final student = await registerAndAuthenticate(
            email: 'student-reopen@campusfix.test',
            password: _randomTestSecret(),
          );

          final issue = await endpoints.campusIssue.create(
            student.session,
            'Roof seepage in lab',
            'Water dripping onto workbench near window.',
            'Water',
            'ReopenLab-3',
          );

          await endpoints.campusIssue.updateStatus(
            admin.session,
            issue.id!,
            CampusIssueConstants.statusInProgress,
            remarks: 'Facilities team inspecting roof.',
          );

          final resolved = await endpoints.campusIssue.updateStatus(
            admin.session,
            issue.id!,
            CampusIssueConstants.statusResolved,
            remarks: 'Sealant applied to roof seam.',
          );
          expect(resolved.status, CampusIssueConstants.statusResolved);
          expect(resolved.resolvedAt, isNotNull);

          // Reopen Resolved -> In Progress
          final reopened = await endpoints.campusIssue.updateStatus(
            admin.session,
            issue.id!,
            CampusIssueConstants.statusInProgress,
            remarks: 'Issue recurred after rainfall.',
          );
          expect(reopened.status, CampusIssueConstants.statusInProgress);
          expect(reopened.resolvedAt, isNull);

          final detail = await endpoints.campusIssue.getDetail(
            student.session,
            issue.id!,
          );
          expect(detail.history.length, 4);
          expect(
            detail.history.map((h) => h.newStatus).toList(),
            [
              CampusIssueConstants.statusPending,
              CampusIssueConstants.statusInProgress,
              CampusIssueConstants.statusResolved,
              CampusIssueConstants.statusInProgress,
            ],
          );
          expect(detail.history[2].remarks, 'Sealant applied to roof seam.');
          expect(detail.history[3].remarks, 'Issue recurred after rainfall.');
        },
      );

      test(
        'enforces soft-delete visibility, audit retention, and post-archive immutability',
        () async {
          final admin = await registerAndAuthenticate(
            email: allowlistedDeleteAdminEmail,
            password: _randomTestSecret(),
          );
          final student = await registerAndAuthenticate(
            email: 'student-delete@campusfix.test',
            password: _randomTestSecret(),
          );

          final issue = await endpoints.campusIssue.create(
            student.session,
            'Duplicate lamp complaint',
            'Hallway lamp flickering near east stairwell.',
            'Electricity',
            'SoftDeleteBlock-1',
          );

          // Student cannot soft-delete
          await expectLater(
            () => endpoints.campusIssue.softDelete(
              student.session,
              issue.id!,
              reason: 'Unauthorized attempt.',
            ),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );

          // Admin soft-deletes complaint
          final archived = await endpoints.campusIssue.softDelete(
            admin.session,
            issue.id!,
            reason: 'Duplicate report.',
          );
          expect(archived.deletedAt, isNotNull);
          expect(archived.deletedBy, admin.id);

          // Excluded from normal student and admin listings
          final studentList = await endpoints.campusIssue.list(student.session);
          expect(studentList.map((i) => i.id), isNot(contains(issue.id)));
          final studentFiltered = await endpoints.campusIssue.listMyIssues(
            student.session,
            location: 'SoftDeleteBlock-1',
          );
          expect(studentFiltered, isEmpty);

          final adminList = await endpoints.campusIssue.list(admin.session);
          expect(adminList.map((i) => i.id), isNot(contains(issue.id)));
          final adminAll = await endpoints.campusIssue.listAll(
            admin.session,
            location: 'SoftDeleteBlock-1',
            limit: 100,
            offset: 0,
          );
          expect(adminAll, isEmpty);
          final adminDetailed = await endpoints.campusIssue.listAllDetailed(
            admin.session,
            location: 'SoftDeleteBlock-1',
            onlyUnassigned: false,
            onlyAssigned: false,
            openOnly: false,
            limit: 20,
            offset: 0,
          );
          expect(adminDetailed.totalCount, 0);

          // Student cannot fetch soft-deleted complaint detail
          await expectLater(
            () => endpoints.campusIssue.getDetail(student.session, issue.id!),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'not_found',
              ),
            ),
          );

          // Admin retains access to archived complaint and full audit history
          final adminDetail = await endpoints.campusIssue.getDetail(
            admin.session,
            issue.id!,
          );
          expect(adminDetail.issue.deletedAt, isNotNull);
          expect(adminDetail.history.length, 2);
          expect(adminDetail.history.last.remarks, 'Duplicate report.');

          // Repeated soft-delete rejected
          await expectLater(
            () => endpoints.campusIssue.softDelete(admin.session, issue.id!),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'validation_error',
              ),
            ),
          );

          // Soft-deleted complaints must NOT remain mutable through ordinary endpoints
          await expectLater(
            () => endpoints.campusIssue.assign(
              admin.session,
              issue.id!,
              admin.id,
            ),
            throwsA(
              isA<CampusIssueException>()
                  .having((e) => e.code, 'code', 'validation_error')
                  .having(
                    (e) => e.message,
                    'message',
                    'Complaint #${issue.id} is archived and cannot be modified.',
                  ),
            ),
          );
          await expectLater(
            () => endpoints.campusIssue.updateStatus(
              admin.session,
              issue.id!,
              CampusIssueConstants.statusInProgress,
            ),
            throwsA(
              isA<CampusIssueException>()
                  .having((e) => e.code, 'code', 'validation_error')
                  .having(
                    (e) => e.message,
                    'message',
                    'Complaint #${issue.id} is archived and cannot be modified.',
                  ),
            ),
          );
          await expectLater(
            () => endpoints.campusIssue.addRemark(
              admin.session,
              issue.id!,
              'Should not modify archived complaint.',
            ),
            throwsA(
              isA<CampusIssueException>()
                  .having((e) => e.code, 'code', 'validation_error')
                  .having(
                    (e) => e.message,
                    'message',
                    'Complaint #${issue.id} is archived and cannot be modified.',
                  ),
            ),
          );

          // Confirm audit history and archived record remain unchanged
          final afterDetail = await endpoints.campusIssue.getDetail(
            admin.session,
            issue.id!,
          );
          expect(afterDetail.issue.assignedAdminId, isNull);
          expect(afterDetail.issue.status, CampusIssueConstants.statusPending);
          expect(afterDetail.issue.resolutionRemarks, isNull);
          expect(afterDetail.history.length, 2);
        },
      );

      test(
        'when an existing student email is allowlisted later, ensureAllowlistedAdminScopes promotes them for subsequent login',
        () async {
          const promotedEmail = 'promoted-later@campusfix.test';
          const password = 'PromotedPass!2026';

          final requestId = await endpoints.emailIdp.startRegistration(
            sessionBuilder,
            email: promotedEmail,
          );
          final code = lastVerificationCodes[promotedEmail];
          expect(code, isNotNull);

          final regToken = await endpoints.emailIdp.verifyRegistrationCode(
            sessionBuilder,
            accountRequestId: requestId,
            verificationCode: code!,
          );
          final initialAuth = await endpoints.emailIdp.finishRegistration(
            sessionBuilder,
            registrationToken: regToken,
            password: password,
          );

          final initialSession = sessionBuilder.copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              initialAuth.authUserId.toString(),
              initialAuth.scopeNames.map(Scope.new).toSet(),
            ),
          );
          expect(
            await endpoints.userProfile.verifyRole(initialSession),
            CampusFixRoles.student,
          );

          final internalSession = sessionBuilder.build();
          final promoted = await ensureAllowlistedAdminScopes(
            internalSession,
            email: promotedEmail,
            adminEmailAllowlist: {promotedEmail},
          );
          expect(promoted, isTrue);

          final reloginAuth = await endpoints.emailIdp.login(
            sessionBuilder,
            email: promotedEmail,
            password: password,
          );
          final reloginSession = sessionBuilder.copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              reloginAuth.authUserId.toString(),
              reloginAuth.scopeNames.map(Scope.new).toSet(),
            ),
          );
          expect(
            await endpoints.userProfile.verifyRole(reloginSession),
            CampusFixRoles.admin,
          );
        },
      );

      test(
        'supports SuperAdmin allowlist, user directory listing, and role governance',
        () async {
          final superAdmin = await registerAndAuthenticate(
            email: allowlistedSuperAdminEmail,
            password: _randomTestSecret(),
          );
          final regularAdmin = await registerAndAuthenticate(
            email: 'admin-peer-check@campusfix.test',
            password: _randomTestSecret(),
          );
          final studentOne = await registerAndAuthenticate(
            email: 'directory-student-1@campusfix.test',
            password: _randomTestSecret(),
          );
          final studentTwo = await registerAndAuthenticate(
            email: 'directory-student-2@campusfix.test',
            password: _randomTestSecret(),
          );

          expect(
            await endpoints.userProfile.verifyRole(superAdmin.session),
            CampusFixRoles.superAdmin,
          );

          // Promote regularAdmin to ADMIN via SuperAdmin.
          final promotedRegular = await endpoints.userProfile.setUserRole(
            superAdmin.session,
            regularAdmin.id,
            CampusFixRoles.admin,
          );
          expect(promotedRegular.role, CampusFixRoles.admin);

          final regularAdminSession = sessionBuilder.copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              regularAdmin.id.toString(),
              {CampusFixScopes.student, CampusFixScopes.admin},
            ),
          );

          // Students cannot list users.
          await expectLater(
            () => endpoints.userProfile.listUsers(studentOne.session),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );

          // Admins and SuperAdmins see registered students and admins.
          final allUsers = await endpoints.userProfile.listUsers(
            regularAdminSession,
          );
          expect(
            allUsers.map((u) => u.authUserId),
            containsAll([
              superAdmin.id,
              regularAdmin.id,
              studentOne.id,
              studentTwo.id,
            ]),
          );

          final filteredStudents = await endpoints.userProfile.listUsers(
            superAdmin.session,
            role: CampusFixRoles.student,
            query: 'directory-student-1',
          );
          expect(filteredStudents.length, 1);
          expect(filteredStudents.single.authUserId, studentOne.id);

          // Regular admin can promote a student to ADMIN.
          final promotedByAdmin = await endpoints.userProfile.setUserRole(
            regularAdminSession,
            studentOne.id,
            CampusFixRoles.admin,
          );
          expect(promotedByAdmin.role, CampusFixRoles.admin);

          // Regular admin CANNOT promote to SUPER_ADMIN or demote SuperAdmin.
          await expectLater(
            () => endpoints.userProfile.setUserRole(
              regularAdminSession,
              studentTwo.id,
              CampusFixRoles.superAdmin,
            ),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );
          await expectLater(
            () => endpoints.userProfile.setUserRole(
              regularAdminSession,
              superAdmin.id,
              CampusFixRoles.student,
            ),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );

          // Self-demotion is blocked.
          await expectLater(
            () => endpoints.userProfile.setUserRole(
              superAdmin.session,
              superAdmin.id,
              CampusFixRoles.student,
            ),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'validation_error',
              ),
            ),
          );

          // SuperAdmin can promote STUDENT -> SUPER_ADMIN and demote SUPER_ADMIN -> STUDENT and ADMIN <-> STUDENT.
          final promotedToSuper = await endpoints.userProfile.setUserRole(
            superAdmin.session,
            studentOne.id,
            CampusFixRoles.superAdmin,
          );
          expect(promotedToSuper.role, CampusFixRoles.superAdmin);

          final superToStudent = await endpoints.userProfile.setUserRole(
            superAdmin.session,
            studentOne.id,
            CampusFixRoles.student,
          );
          expect(superToStudent.role, CampusFixRoles.student);

          final adminFromSuper = await endpoints.userProfile.setUserRole(
            superAdmin.session,
            studentOne.id,
            CampusFixRoles.superAdmin,
          );
          expect(adminFromSuper.role, CampusFixRoles.superAdmin);

          final superToAdmin = await endpoints.userProfile.setUserRole(
            superAdmin.session,
            studentOne.id,
            CampusFixRoles.admin,
          );
          expect(superToAdmin.role, CampusFixRoles.admin);

          // Regular ADMIN can also demote another ADMIN -> STUDENT, but never a SUPER_ADMIN.
          final demotedByPeerAdmin = await endpoints.userProfile.setUserRole(
            regularAdminSession,
            studentOne.id,
            CampusFixRoles.student,
          );
          expect(demotedByPeerAdmin.role, CampusFixRoles.student);

          // Demote peer regularAdmin -> STUDENT via SuperAdmin too.
          final adminDemotedToStudent = await endpoints.userProfile.setUserRole(
            superAdmin.session,
            regularAdmin.id,
            CampusFixRoles.student,
          );
          expect(adminDemotedToStudent.role, CampusFixRoles.student);

          final admins = await endpoints.userProfile.listAdmins(
            superAdmin.session,
          );
          expect(admins.map((a) => a.authUserId), contains(superAdmin.id));

          // Complaints can be assigned to a SuperAdmin.
          final issue = await endpoints.campusIssue.create(
            studentTwo.session,
            'Lab Wi-Fi drops',
            'Packet loss in Lab 3.',
            'Wi-Fi',
            'Lab 3',
          );
          final assignedToSuper = await endpoints.campusIssue.assign(
            superAdmin.session,
            issue.id!,
            superAdmin.id,
          );
          expect(assignedToSuper.assignedAdminId, superAdmin.id);

          // ensureAllowlistedAdminScopes upgrades an existing STUDENT directly to SUPER_ADMIN.
          final internalSession = sessionBuilder.build();
          final upgraded = await ensureAllowlistedAdminScopes(
            internalSession,
            email: 'directory-student-2@campusfix.test',
            adminEmailAllowlist: const {},
            superAdminEmailAllowlist: {'directory-student-2@campusfix.test'},
          );
          expect(upgraded, isTrue);
          final upgradedProfile = await endpoints.userProfile.listUsers(
            superAdmin.session,
            role: CampusFixRoles.superAdmin,
            query: 'directory-student-2',
          );
          expect(upgradedProfile.single.role, CampusFixRoles.superAdmin);

          // With a second SuperAdmin present, superAdmin can demote studentTwo -> STUDENT,
          // leaving superAdmin as the sole remaining SuperAdmin.
          final demotedSecondSuper = await endpoints.userProfile.setUserRole(
            superAdmin.session,
            studentTwo.id,
            CampusFixRoles.student,
          );
          expect(demotedSecondSuper.role, CampusFixRoles.student);

          // Last-SuperAdmin guard prevents demoting the sole remaining SuperAdmin via another caller session.
          final promotedPeerAdmin = await endpoints.userProfile.setUserRole(
            superAdmin.session,
            regularAdmin.id,
            CampusFixRoles.admin,
          );
          expect(promotedPeerAdmin.role, CampusFixRoles.admin);
          await expectLater(
            () => endpoints.userProfile.setUserRole(
              regularAdminSession,
              superAdmin.id,
              CampusFixRoles.student,
            ),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );
        },
      );

      test(
        'M8 governance: suspends/unblocks users and records immutable RoleAuditLog entries',
        () async {
          final superAdmin = await registerAndAuthenticate(
            email: allowlistedGovSuperAdminEmail,
            password: _randomTestSecret(),
          );
          final targetStudent = await registerAndAuthenticate(
            email: 'audit-target@campusfix.test',
            password: _randomTestSecret(),
          );

          final blocked = await endpoints.userProfile.setUserBlocked(
            superAdmin.session,
            targetStudent.id,
            true,
            reason: 'Repeated spam submissions',
          );
          expect(blocked.isBlocked, isTrue);

          final unblocked = await endpoints.userProfile.setUserBlocked(
            superAdmin.session,
            targetStudent.id,
            false,
            reason: 'Appeal approved',
          );
          expect(unblocked.isBlocked, isFalse);

          // Self-suspension is rejected.
          await expectLater(
            () => endpoints.userProfile.setUserBlocked(
              superAdmin.session,
              superAdmin.id,
              true,
            ),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'validation_error',
              ),
            ),
          );

          final logs = await endpoints.userProfile.listRoleAuditLogs(
            superAdmin.session,
            limit: 50,
            offset: 0,
          );
          expect(logs.any((l) => l.action == 'USER_BLOCKED'), isTrue);
          expect(logs.any((l) => l.action == 'USER_UNBLOCKED'), isTrue);
        },
      );

      test(
        'M8 departments & technicians: auto-routes categories and scopes technician queue',
        () async {
          final superAdmin = await registerAndAuthenticate(
            email: allowlistedDeptSuperAdminEmail,
            password: _randomTestSecret(),
          );
          final techUser = await registerAndAuthenticate(
            email: 'tech-it@campusfix.test',
            password: _randomTestSecret(),
          );
          final student = await registerAndAuthenticate(
            email: 'dept-student@campusfix.test',
            password: _randomTestSecret(),
          );

          final departments = await endpoints.campusIssue.listDepartments(
            superAdmin.session,
          );
          final itDept = departments.firstWhere((d) => d.code == 'IT_NETWORK');
          final elecDept = departments.firstWhere(
            (d) => d.code == 'ELECTRICAL',
          );

          await endpoints.userProfile.setUserRole(
            superAdmin.session,
            techUser.id,
            CampusFixRoles.technician,
          );
          final updatedTech = await endpoints.userProfile.setUserDepartment(
            superAdmin.session,
            techUser.id,
            itDept.id,
          );
          expect(updatedTech.role, CampusFixRoles.technician);
          expect(updatedTech.departmentId, itDept.id);
          expect(updatedTech.departmentName, 'IT / Network');

          final techSession = sessionBuilder.copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              techUser.id.toString(),
              {CampusFixScopes.student, CampusFixScopes.technician},
            ),
          );

          final wifiIssue = await endpoints.campusIssue.create(
            student.session,
            'Main library router offline',
            'Reading room Wi-Fi keeps disconnecting.',
            'Wi-Fi',
            'Central Library',
            priority: CampusIssueConstants.priorityHigh,
          );
          final powerIssue = await endpoints.campusIssue.create(
            student.session,
            'Lecture hall lights flickering',
            'Breaker panel humming in Hall 2.',
            'Electricity',
            'Lecture Hall 2',
          );

          expect(wifiIssue.departmentId, itDept.id);
          expect(powerIssue.departmentId, elecDept.id);

          // Technician sees IT / Network issue, NOT Electrical issue.
          final techPage = await endpoints.campusIssue.listAllDetailed(
            techSession,
            onlyUnassigned: false,
            onlyAssigned: false,
            openOnly: false,
            limit: 20,
            offset: 0,
          );
          expect(
            techPage.items.map((r) => r.issue.id),
            contains(wifiIssue.id),
          );
          expect(
            techPage.items.map((r) => r.issue.id),
            isNot(contains(powerIssue.id)),
          );

          // Technician can update IT issue, blocked from Electrical issue and admin-only APIs.
          final inProg = await endpoints.campusIssue.updateStatus(
            techSession,
            wifiIssue.id!,
            CampusIssueConstants.statusInProgress,
            remarks: 'Inspecting switch port.',
          );
          expect(inProg.status, CampusIssueConstants.statusInProgress);
          expect(inProg.firstResponseAt, isNotNull);

          await expectLater(
            () => endpoints.campusIssue.updateStatus(
              techSession,
              powerIssue.id!,
              CampusIssueConstants.statusInProgress,
            ),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );
          await expectLater(
            () => endpoints.userProfile.listUsers(techSession),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );
        },
      );

      test(
        'M8 SLA & feedback: escalates overdue SLA, handles duplicate hints, upvotes, 1-5 rating, and 7-day reopen',
        () async {
          final superAdmin = await registerAndAuthenticate(
            email: allowlistedSlaSuperAdminEmail,
            password: _randomTestSecret(),
          );
          final studentOne = await registerAndAuthenticate(
            email: 'sla-student-1@campusfix.test',
            password: _randomTestSecret(),
          );
          final studentTwo = await registerAndAuthenticate(
            email: 'sla-student-2@campusfix.test',
            password: _randomTestSecret(),
          );

          final policies = await endpoints.campusIssue.listSlaPolicies(
            superAdmin.session,
          );
          expect(policies, isNotEmpty);

          final urgentPower = await endpoints.campusIssue.create(
            studentOne.session,
            'Block C generator fault',
            'Backup power failing on Block C.',
            'Electricity',
            'Block C',
            priority: CampusIssueConstants.priorityUrgent,
          );
          expect(urgentPower.responseDueAt, isNotNull);
          expect(urgentPower.resolutionDueAt, isNotNull);

          // Duplicate similarity hint & upvote ("Me Too").
          final hints = await endpoints.campusIssue.findSimilarIssues(
            studentTwo.session,
            'generator fault in Block C',
            'Block C',
          );
          expect(hints.map((h) => h.issueId), contains(urgentPower.id));

          final upvoted = await endpoints.campusIssue.toggleUpvote(
            studentTwo.session,
            urgentPower.id!,
          );
          expect(upvoted.upvoteCount, 1);

          final detail = await endpoints.campusIssue.getDetail(
            studentOne.session,
            urgentPower.id!,
          );
          expect(detail.departmentName, 'Electrical');

          // Simulate overdue SLA scan 48 hours later -> marks breached & escalated.
          final internalSession = sessionBuilder.build();
          final escalated =
              await CampusFixOpsService.scanAndEscalateOverdueIssues(
                internalSession,
                nowOverride: urgentPower.createdAt.add(
                  const Duration(hours: 48),
                ),
              );
          expect(escalated, greaterThanOrEqualTo(1));

          final afterSla = await endpoints.campusIssue.getDetail(
            superAdmin.session,
            urgentPower.id!,
          );
          expect(afterSla.issue.slaBreached, isTrue);
          expect(afterSla.issue.escalatedAt, isNotNull);

          // Resolve, rate 5 stars, and reopen within 7 days.
          await endpoints.campusIssue.updateStatus(
            superAdmin.session,
            urgentPower.id!,
            CampusIssueConstants.statusResolved,
            remarks: 'Replaced faulty relay.',
          );

          final rated = await endpoints.campusIssue.submitSatisfactionRating(
            studentOne.session,
            urgentPower.id!,
            5,
            comment: 'Very quick turnaround!',
          );
          expect(rated.satisfactionRating, 5);

          final reopened = await endpoints.campusIssue.reopenIssue(
            studentOne.session,
            urgentPower.id!,
            'Power tripped again overnight.',
          );
          expect(reopened.status, CampusIssueConstants.statusInProgress);

          final stats = await endpoints.campusIssue.getStats(
            superAdmin.session,
          );
          expect(stats.averageSatisfactionRating, isNotNull);
          expect(stats.byDepartment?['Electrical'], greaterThanOrEqualTo(1));
        },
      );

      test(
        'M9: enforces secure media attachment upload, verification, download, and deletion RBAC',
        () async {
          final admin = await registerAndAuthenticate(
            email: allowlistedMediaAdminEmail,
            password: _randomTestSecret(),
          );
          final studentOne = await registerAndAuthenticate(
            email: 'media-student-1@campusfix.test',
            password: _randomTestSecret(),
          );
          final studentTwo = await registerAndAuthenticate(
            email: 'media-student-2@campusfix.test',
            password: _randomTestSecret(),
          );

          final issue = await endpoints.campusIssue.create(
            studentOne.session,
            'Leaking water pipe near library',
            'Heavy water leak soaking corridor floor tiles.',
            'Water',
            'Central Library',
          );

          // Student cannot request ADMIN_PROOF upload.
          await expectLater(
            () => endpoints.attachment.requestUploadUrl(
              studentOne.session,
              issue.id!,
              'proof.jpg',
              'image/jpeg',
              2048,
              CampusIssueConstants.attachmentKindAdminProof,
            ),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );

          // Student One requests upload URL for STUDENT_EVIDENCE.
          final uploadReq = await endpoints.attachment.requestUploadUrl(
            studentOne.session,
            issue.id!,
            'broken_pipe.jpg',
            'image/jpeg',
            4,
            CampusIssueConstants.attachmentKindStudentEvidence,
          );
          expect(uploadReq.storageId, 'private');
          expect(
            uploadReq.storagePath,
            startsWith('campusfix/issues/${issue.id}/student_evidence/'),
          );

          // Confirm before upload exists in storage -> fails verification.
          await expectLater(
            () => endpoints.attachment.confirmUpload(
              studentOne.session,
              issue.id!,
              uploadReq.storagePath,
              'broken_pipe.jpg',
              'image/jpeg',
              4,
              CampusIssueConstants.attachmentKindStudentEvidence,
            ),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'upload_not_verified',
              ),
            ),
          );

          // Simulate client direct binary upload to DatabaseCloudStorage.
          final internalSession = sessionBuilder.build();
          final privateStorage =
              internalSession.server.serverpod.storage['private']!
                  as DatabaseCloudStorage;
          await privateStorage.storeUnverifiedFile(
            session: internalSession,
            path: uploadReq.storagePath,
            byteData: ByteData.sublistView(
              Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]),
            ),
          );

          final studentEvidence = await endpoints.attachment.confirmUpload(
            studentOne.session,
            issue.id!,
            uploadReq.storagePath,
            'broken_pipe.jpg',
            'image/jpeg',
            4,
            CampusIssueConstants.attachmentKindStudentEvidence,
          );
          expect(studentEvidence.id, isNotNull);
          expect(
            studentEvidence.kind,
            CampusIssueConstants.attachmentKindStudentEvidence,
          );

          // Student Two cannot list or download Student One's attachment.
          await expectLater(
            () => endpoints.attachment.listForIssue(
              studentTwo.session,
              issue.id!,
            ),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );
          await expectLater(
            () => endpoints.attachment.getDownloadUrl(
              studentTwo.session,
              studentEvidence.id!,
            ),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );

          // Admin attaches ADMIN_PROOF.
          final proofReq = await endpoints.attachment.requestUploadUrl(
            admin.session,
            issue.id!,
            'after_fix.png',
            'image/png',
            4,
            CampusIssueConstants.attachmentKindAdminProof,
          );
          await privateStorage.storeUnverifiedFile(
            session: internalSession,
            path: proofReq.storagePath,
            byteData: ByteData.sublistView(
              Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]),
            ),
          );
          final adminProof = await endpoints.attachment.confirmUpload(
            admin.session,
            issue.id!,
            proofReq.storagePath,
            'after_fix.png',
            'image/png',
            4,
            CampusIssueConstants.attachmentKindAdminProof,
          );
          expect(
            adminProof.kind,
            CampusIssueConstants.attachmentKindAdminProof,
          );

          // Detail endpoint includes both attachments; Student One gets valid signed URL.
          final detail = await endpoints.campusIssue.getDetail(
            studentOne.session,
            issue.id!,
          );
          expect(detail.attachments, hasLength(2));
          final downloadUrl = await endpoints.attachment.getDownloadUrl(
            studentOne.session,
            adminProof.id!,
          );
          expect(downloadUrl, contains('method=temporaryFile'));

          // Student One cannot delete Admin proof.
          await expectLater(
            () => endpoints.attachment.deleteAttachment(
              studentOne.session,
              adminProof.id!,
            ),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );

          // Student One can delete their own pending evidence; Admin deletes proof.
          expect(
            await endpoints.attachment.deleteAttachment(
              studentOne.session,
              studentEvidence.id!,
            ),
            isTrue,
          );
          expect(
            await endpoints.attachment.deleteAttachment(
              admin.session,
              adminProof.id!,
            ),
            isTrue,
          );
          final remaining = await endpoints.attachment.listForIssue(
            admin.session,
            issue.id!,
          );
          expect(remaining, isEmpty);
        },
      );

      test(
        'M10: streams scoped real-time events and manages notification preferences and FCM device tokens',
        () async {
          final admin = await registerAndAuthenticate(
            email: allowlistedNotifAdminEmail,
            password: _randomTestSecret(),
          );
          final studentOne = await registerAndAuthenticate(
            email: 'notif-student-1@campusfix.test',
            password: _randomTestSecret(),
          );
          final studentTwo = await registerAndAuthenticate(
            email: 'notif-student-2@campusfix.test',
            password: _randomTestSecret(),
          );

          // Notification preferences default to enabled and persist updates.
          final defaultPrefs = await endpoints.notification.getPreferences(
            studentOne.session,
          );
          expect(defaultPrefs.emailEnabled, isTrue);
          expect(defaultPrefs.pushEnabled, isTrue);
          expect(defaultPrefs.realtimeEnabled, isTrue);

          final updatedPrefs = await endpoints.notification.updatePreferences(
            studentOne.session,
            emailEnabled: false,
            pushEnabled: true,
            realtimeEnabled: true,
          );
          expect(updatedPrefs.emailEnabled, isFalse);

          // Device token lifecycle & ownership enforcement.
          final registered = await endpoints.notification.registerDeviceToken(
            studentOne.session,
            'fcm_test_token_android_001',
            'android',
            deviceLabel: 'Pixel Test',
          );
          expect(registered.isActive, isTrue);
          expect(registered.platform, 'android');

          // Another student cannot deactivate Student One's token.
          expect(
            await endpoints.notification.unregisterDeviceToken(
              studentTwo.session,
              'fcm_test_token_android_001',
            ),
            isFalse,
          );
          expect(
            await endpoints.notification.unregisterDeviceToken(
              studentOne.session,
              'fcm_test_token_android_001',
            ),
            isTrue,
          );

          // Real-time stream: scoped per student + staff.
          final studentOneEvents = <CampusIssueEvent>[];
          final studentTwoEvents = <CampusIssueEvent>[];
          final adminEvents = <CampusIssueEvent>[];

          final sub1 = endpoints.notification
              .watchUpdates(studentOne.session)
              .listen(studentOneEvents.add);
          final sub2 = endpoints.notification
              .watchUpdates(studentTwo.session)
              .listen(studentTwoEvents.add);
          final subAdmin = endpoints.notification
              .watchUpdates(admin.session)
              .listen(adminEvents.add);

          // Allow stream subscriptions to attach before triggering mutations.
          await Future<void>.delayed(const Duration(milliseconds: 120));

          final issue = await endpoints.campusIssue.create(
            studentOne.session,
            'Broken AC unit in Seminar Room',
            'Air conditioner not cooling in Seminar Room B.',
            'Electricity',
            'Admin Annex',
          );
          await endpoints.campusIssue.updateStatus(
            admin.session,
            issue.id!,
            CampusIssueConstants.statusInProgress,
            remarks: 'Technician assigned for compressor check.',
          );

          // Wait briefly for MessageCentral delivery across listeners.
          for (var i = 0; i < 20; i++) {
            if (studentOneEvents.length >= 2 && adminEvents.length >= 2) break;
            await Future<void>.delayed(const Duration(milliseconds: 50));
          }

          await sub1.cancel();
          await sub2.cancel();
          await subAdmin.cancel();

          expect(
            studentOneEvents.map((e) => e.eventType),
            containsAll(['CREATED', 'UPDATED']),
          );
          expect(
            adminEvents.map((e) => e.eventType),
            containsAll(['CREATED', 'UPDATED']),
          );
          // Student Two must never receive Student One's private complaint events.
          expect(
            studentTwoEvents.where((e) => e.issue.id == issue.id),
            isEmpty,
          );
        },
      );

      test(
        'M11: creates multi-tenant campuses, enforces domain restriction, tenant admin allowlist, and strict isolation',
        () async {
          final superAdmin = await registerAndAuthenticate(
            email: allowlistedTenantSuperAdminEmail,
            password: _randomTestSecret(),
          );
          final defaultAdmin = await registerAndAuthenticate(
            email: allowlistedDefaultTenantAdminEmail,
            password: _randomTestSecret(),
          );

          // SuperAdmin creates a domain-restricted campus workspace.
          final mitOrg = await endpoints.tenantConfig.createOrganization(
            superAdmin.session,
            name: 'MIT Engineering',
            slug: 'mit',
            allowedEmailDomains: 'mit.edu',
            requireDomainMatch: true,
            autoVerifyAllowedDomains: false,
            buildings: const ['Stata Center', 'Lobby 7'],
            adminEmails: const ['dean@mit.edu'],
          );
          expect(mitOrg.slug, 'mit');

          final resolved = await endpoints.tenantConfig.resolveCampus(
            sessionBuilder,
            slug: 'mit',
          );
          expect(resolved.name, 'MIT Engineering');
          expect(resolved.requireDomainMatch, isTrue);

          // Public domain email rejected for MIT campus.
          await expectLater(
            () => endpoints.emailIdp.startCampusRegistration(
              sessionBuilder,
              email: 'intruder@gmail.com',
              campusSlug: 'mit',
            ),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'domain_restricted',
              ),
            ),
          );

          Future<({UuidValue id, TestSessionBuilder session})>
          registerAtCampus({
            required String email,
            required String password,
            required String slug,
          }) async {
            final reqId = await endpoints.emailIdp.startCampusRegistration(
              sessionBuilder,
              email: email,
              campusSlug: slug,
            );
            final code = lastVerificationCodes[email.toLowerCase()]!;
            final token = await endpoints.emailIdp.verifyRegistrationCode(
              sessionBuilder,
              accountRequestId: reqId,
              verificationCode: code,
            );
            final auth = await endpoints.emailIdp.finishRegistration(
              sessionBuilder,
              registrationToken: token,
              password: password,
            );
            return (
              id: auth.authUserId,
              session: sessionBuilder.copyWith(
                authentication: AuthenticationOverride.authenticationInfo(
                  auth.authUserId.toString(),
                  auth.scopeNames.map((s) => Scope(s)).toSet(),
                  authId: auth.token,
                ),
              ),
            );
          }

          final mitStudent = await registerAtCampus(
            email: 'student@mit.edu',
            password: _randomTestSecret(),
            slug: 'mit',
          );
          final mitDean = await registerAtCampus(
            email: 'dean@mit.edu',
            password: _randomTestSecret(),
            slug: 'mit',
          );

          final mitStudentProfile = await endpoints.userProfile.me(
            mitStudent.session,
          );
          final mitDeanProfile = await endpoints.userProfile.me(
            mitDean.session,
          );
          expect(mitStudentProfile.organizationSlug, 'mit');
          expect(mitStudentProfile.role, CampusFixRoles.student);
          expect(mitDeanProfile.organizationSlug, 'mit');
          expect(mitDeanProfile.role, CampusFixRoles.admin);

          // MIT student submits complaint inside MIT campus.
          final mitIssue = await endpoints.campusIssue.create(
            mitStudent.session,
            'Stata lab Wi-Fi outage',
            'Access points offline across Stata third floor.',
            'Wi-Fi',
            'Stata Center',
          );
          expect(mitIssue.organizationId, mitOrg.id);

          // MIT Admin sees the MIT issue and MIT users.
          final mitPage = await endpoints.campusIssue.listAllDetailed(
            mitDean.session,
            onlyUnassigned: false,
            onlyAssigned: false,
            openOnly: false,
            limit: 20,
            offset: 0,
          );
          expect(mitPage.items.map((r) => r.issue.id), contains(mitIssue.id));
          final mitUsers = await endpoints.userProfile.listUsers(
            mitDean.session,
          );
          expect(mitUsers.map((u) => u.email), contains('student@mit.edu'));

          // Default-campus Admin MUST NOT see MIT issues, MIT details, or MIT users.
          final defaultAdminPage = await endpoints.campusIssue.listAllDetailed(
            defaultAdmin.session,
            onlyUnassigned: false,
            onlyAssigned: false,
            openOnly: false,
            limit: 50,
            offset: 0,
          );
          expect(
            defaultAdminPage.items.map((r) => r.issue.id),
            isNot(contains(mitIssue.id)),
          );
          await expectLater(
            () => endpoints.campusIssue.getDetail(
              defaultAdmin.session,
              mitIssue.id!,
            ),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );
          final defaultUsers = await endpoints.userProfile.listUsers(
            defaultAdmin.session,
          );
          expect(
            defaultUsers.map((u) => u.email),
            isNot(contains('student@mit.edu')),
          );
        },
      );

      test(
        'M11 college self-onboarding verifies OTP, provisions isolated campus, promotes creator to campus ADMIN only, and lists in listActiveCampuses',
        () async {
          const adminEmail = 'dean@dtu.test';
          final password = _randomTestSecret();

          final reqId = await endpoints.emailIdp.startCollegeOnboarding(
            sessionBuilder,
            email: adminEmail,
            collegeName: 'Delhi Tech University',
            slug: 'dtu',
          );
          final code = lastVerificationCodes[adminEmail]!;
          final token = await endpoints.emailIdp.verifyRegistrationCode(
            sessionBuilder,
            accountRequestId: reqId,
            verificationCode: code,
          );
          final auth = await endpoints.emailIdp.finishCollegeRegistration(
            sessionBuilder,
            registrationToken: token,
            password: password,
            fullName: 'Dr. Ananya Verma',
            collegeName: 'Delhi Tech University',
            slug: 'dtu',
            allowedEmailDomains: 'dtu.test',
            requireDomainMatch: true,
            buildings: const ['Academic Block', 'Hostel 1'],
          );

          final adminSession = sessionBuilder.copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              auth.authUserId.toString(),
              auth.scopeNames.map((s) => Scope(s)).toSet(),
              authId: auth.token,
            ),
          );

          final profile = await endpoints.userProfile.me(adminSession);
          expect(profile.role, CampusFixRoles.admin);
          expect(profile.role, isNot(CampusFixRoles.superAdmin));
          expect(profile.organizationSlug, 'dtu');
          expect(profile.organizationName, 'Delhi Tech University');

          // Must NOT have SUPER_ADMIN cross-campus management rights.
          await expectLater(
            () => endpoints.tenantConfig.listAllOrganizations(adminSession),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );

          // Public directory lists the newly onboarded campus.
          final directory = await endpoints.tenantConfig.listActiveCampuses(
            sessionBuilder,
          );
          expect(
            directory.map((c) => c.slug),
            contains('dtu'),
          );
        },
      );

      test(
        'security invariants block suspended verifyRole/me, validate custom tenant categories, and remove demoted admin from org allowlist',
        () async {
          const deanEmail = 'dean@nitt.test';
          final deanPass = _randomTestSecret();

          final reqId = await endpoints.emailIdp.startCollegeOnboarding(
            sessionBuilder,
            email: deanEmail,
            collegeName: 'NIT Trichy',
            slug: 'nitt',
          );
          final code = lastVerificationCodes[deanEmail]!;
          final token = await endpoints.emailIdp.verifyRegistrationCode(
            sessionBuilder,
            accountRequestId: reqId,
            verificationCode: code,
          );
          final deanAuth = await endpoints.emailIdp.finishCollegeRegistration(
            sessionBuilder,
            registrationToken: token,
            password: deanPass,
            fullName: 'Dean NITT',
            collegeName: 'NIT Trichy',
            slug: 'nitt',
            allowedEmailDomains: 'nitt.test',
            requireDomainMatch: true,
          );
          final deanSession = sessionBuilder.copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              deanAuth.authUserId.toString(),
              deanAuth.scopeNames.map((s) => Scope(s)).toSet(),
              authId: deanAuth.token,
            ),
          );

          // Customize tenant categories & verify complaint creation uses them.
          await endpoints.tenantConfig.updateMyOrganization(
            deanSession,
            categories: const ['Hostel Wi-Fi', 'Lab Power'],
          );
          final customIssue = await endpoints.campusIssue.create(
            deanSession,
            'Router offline in Diamond Hostel',
            'Fifth floor switch has no uplink since morning.',
            'Hostel Wi-Fi',
            'Diamond Hostel',
          );
          expect(customIssue.category, 'Hostel Wi-Fi');

          // Register a student on NITT campus, suspend them, and confirm verifyRole rejects.
          const stuEmail = 'stu1@nitt.test';
          final stuPass = _randomTestSecret();
          final stuReq = await endpoints.emailIdp.startCampusRegistration(
            sessionBuilder,
            email: stuEmail,
            campusSlug: 'nitt',
          );
          final stuToken = await endpoints.emailIdp.verifyRegistrationCode(
            sessionBuilder,
            accountRequestId: stuReq,
            verificationCode: lastVerificationCodes[stuEmail]!,
          );
          final stuAuth = await endpoints.emailIdp.finishRegistration(
            sessionBuilder,
            registrationToken: stuToken,
            password: stuPass,
          );
          final stuSession = sessionBuilder.copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              stuAuth.authUserId.toString(),
              stuAuth.scopeNames.map((s) => Scope(s)).toSet(),
              authId: stuAuth.token,
            ),
          );

          await endpoints.userProfile.setUserBlocked(
            deanSession,
            stuAuth.authUserId,
            true,
            reason: 'Policy check',
          );
          await expectLater(
            () => endpoints.userProfile.verifyRole(stuSession),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );
          await expectLater(
            () => endpoints.userProfile.me(stuSession),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );
          await endpoints.userProfile.setUserBlocked(
            deanSession,
            stuAuth.authUserId,
            false,
          );

          // Promote -> add to org adminEmails -> demote: must remove email from adminEmailsJson so re-login stays STUDENT.
          await endpoints.tenantConfig.updateMyOrganization(
            deanSession,
            adminEmails: const [deanEmail, stuEmail],
          );
          await endpoints.userProfile.setUserRole(
            deanSession,
            stuAuth.authUserId,
            CampusFixRoles.admin,
          );
          await endpoints.userProfile.setUserRole(
            deanSession,
            stuAuth.authUserId,
            CampusFixRoles.student,
          );
          final reLoginAuth = await endpoints.emailIdp.login(
            sessionBuilder,
            email: stuEmail,
            password: stuPass,
          );
          expect(
            reLoginAuth.scopeNames.contains(CampusFixScopes.admin.name),
            isFalse,
          );
        },
      );
    },
  );
}
