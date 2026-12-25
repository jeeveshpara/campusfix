import 'dart:convert';

import 'package:campusfix_server/src/auth/campus_fix_auth.dart';
import 'package:campusfix_server/src/auth/campus_fix_email_sender.dart';
import 'package:campusfix_server/src/campus_issues/campus_issue_constants.dart';
import 'package:campusfix_server/src/campus_issues/campus_issue_validator.dart';
import 'package:campusfix_server/src/generated/protocol.dart';
import 'package:campusfix_server/src/notifications/fcm_push_sender.dart';
import 'package:campusfix_server/src/organizations/tenant_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

void main() {
  group('CampusFix auth helpers', () {
    test('parseAdminEmailAllowlist normalizes and splits safely', () {
      expect(parseAdminEmailAllowlist(null), isEmpty);
      expect(parseAdminEmailAllowlist('   '), isEmpty);
      expect(
        parseAdminEmailAllowlist(
          ' Admin@Campus.edu , ops@campus.edu;lead@campus.edu\n',
        ),
        {'admin@campus.edu', 'ops@campus.edu', 'lead@campus.edu'},
      );
    });

    test('resolveRoleFromScopes honors server scopes only', () {
      expect(resolveRoleFromScopes(const []), CampusFixRoles.student);
      expect(
        resolveRoleFromScopes({CampusFixScopes.student}),
        CampusFixRoles.student,
      );
      expect(
        resolveRoleFromScopes({CampusFixScopes.admin}),
        CampusFixRoles.admin,
      );
      expect(
        resolveRoleFromScopes({Scope.admin}),
        CampusFixRoles.admin,
      );
      expect(
        resolveRoleFromScopes({
          CampusFixScopes.student,
          CampusFixScopes.admin,
          CampusFixScopes.superAdmin,
        }),
        CampusFixRoles.superAdmin,
      );
      expect(
        resolveRoleFromScopes({CampusFixScopes.superAdmin}),
        CampusFixRoles.superAdmin,
      );
      expect(
        resolveRoleFromScopes({CampusFixScopes.technician}),
        CampusFixRoles.technician,
      );
    });
  });

  group('CampusIssueValidator', () {
    test('accepts valid complaint inputs and trims whitespace', () {
      expect(
        CampusIssueValidator.requireValidTitle('  Wi-Fi down  '),
        'Wi-Fi down',
      );
      expect(
        CampusIssueValidator.requireValidCategory('Wi-Fi'),
        'Wi-Fi',
      );
      expect(
        CampusIssueValidator.requireValidLocation('  Block A, 101  '),
        'Block A, 101',
      );
      expect(
        CampusIssueValidator.requireValidDescription(
          '  No internet access on 2nd floor since morning.  ',
        ),
        'No internet access on 2nd floor since morning.',
      );
    });

    test('rejects invalid categories, empty fields, and oversized text', () {
      expect(
        () => CampusIssueValidator.requireValidCategory('Parking'),
        throwsA(
          isA<CampusIssueException>().having(
            (e) => e.code,
            'code',
            'validation_error',
          ),
        ),
      );
      expect(
        () => CampusIssueValidator.requireValidTitle('Hi'),
        throwsA(isA<CampusIssueException>()),
      );
      expect(
        () => CampusIssueValidator.requireValidTitle('a' * 121),
        throwsA(isA<CampusIssueException>()),
      );
      expect(
        () => CampusIssueValidator.requireValidDescription('short'),
        throwsA(isA<CampusIssueException>()),
      );
      expect(
        () => CampusIssueValidator.requireValidRemarks('   '),
        throwsA(isA<CampusIssueException>()),
      );
      expect(
        () => CampusIssueValidator.requireValidFullName('A'),
        throwsA(isA<CampusIssueException>()),
      );
    });

    test('enforces allowed status transitions', () {
      expect(
        () => CampusIssueValidator.validateStatusTransition(
          currentStatus: CampusIssueConstants.statusPending,
          targetStatus: CampusIssueConstants.statusInProgress,
        ),
        returnsNormally,
      );
      expect(
        () => CampusIssueValidator.validateStatusTransition(
          currentStatus: CampusIssueConstants.statusPending,
          targetStatus: CampusIssueConstants.statusResolved,
        ),
        returnsNormally,
      );
      expect(
        () => CampusIssueValidator.validateStatusTransition(
          currentStatus: CampusIssueConstants.statusResolved,
          targetStatus: CampusIssueConstants.statusInProgress,
        ),
        returnsNormally,
      );
      expect(
        () => CampusIssueValidator.validateStatusTransition(
          currentStatus: CampusIssueConstants.statusPending,
          targetStatus: CampusIssueConstants.statusPending,
        ),
        throwsA(
          isA<CampusIssueException>().having(
            (e) => e.code,
            'code',
            'invalid_transition',
          ),
        ),
      );
      expect(
        () => CampusIssueValidator.validateStatusTransition(
          currentStatus: CampusIssueConstants.statusResolved,
          targetStatus: CampusIssueConstants.statusPending,
        ),
        throwsA(
          isA<CampusIssueException>().having(
            (e) => e.code,
            'code',
            'invalid_transition',
          ),
        ),
      );
    });
  });

  group('CampusFix custom email delivery', () {
    test(
      'resolveCustomEmailConfigFromLookup requires valid sender address',
      () {
        expect(
          resolveCustomEmailConfigFromLookup(
            (key) => key == 'resendApiKey' ? 're_test_123' : null,
            environment: const {},
          ),
          isNull,
        );

        final config = resolveCustomEmailConfigFromLookup(
          (key) => switch (key) {
            'resendApiKey' => 're_test_123',
            'emailFrom' => 'CampusFix <noreply@campus.test>',
            _ => null,
          },
          environment: const {},
        );
        expect(config, isNotNull);
        expect(config!.provider, 'resend');
        expect(config.fromAddress, 'CampusFix <noreply@campus.test>');
      },
    );

    test(
      'sends Resend and SendGrid payloads and handles failures safely',
      () async {
        late Uri lastUri;
        late Map<String, String> lastHeaders;
        late Map<String, dynamic> lastBody;

        final resendClient = MockClient((request) async {
          lastUri = request.url;
          lastHeaders = request.headers;
          lastBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response('{"id":"email_1"}', 200);
        });

        final resendSender = CustomHttpEmailSender(
          config: const CustomEmailProviderConfig(
            provider: 'resend',
            apiKey: 're_secret',
            fromAddress: 'CampusFix <noreply@campus.test>',
          ),
          httpClient: resendClient,
        );
        final logs = <String>[];
        final ok = await resendSender.sendEmail(
          purpose: CampusFixEmailPurpose.registration,
          email: 'student@campus.test',
          code: 'A1B2C3D4',
          log: (msg, {isError = false, error, stackTrace}) => logs.add(msg),
        );

        expect(ok, isTrue);
        expect(lastUri.toString(), 'https://api.resend.com/emails');
        expect(lastHeaders['Authorization'], 'Bearer re_secret');
        expect(lastBody['to'], ['student@campus.test']);
        expect(lastBody['text'], contains('A1B2C3D4'));
        expect(logs.single, contains('resend'));
        expect(logs.single, isNot(contains('A1B2C3D4')));

        final failingClient = MockClient((request) async {
          return http.Response('unauthorized', 401);
        });
        final sendgridSender = CustomHttpEmailSender(
          config: const CustomEmailProviderConfig(
            provider: 'sendgrid',
            apiKey: 'sg_secret',
            fromAddress: 'CampusFix <noreply@campus.test>',
          ),
          httpClient: failingClient,
        );
        final errorLogs = <String>[];
        final failed = await sendgridSender.sendEmail(
          purpose: CampusFixEmailPurpose.passwordReset,
          email: 'student@campus.test',
          code: 'RESET99',
          log: (msg, {isError = false, error, stackTrace}) =>
              errorLogs.add(msg),
        );

        expect(failed, isFalse);
        expect(errorLogs.single, contains('HTTP 401'));
        expect(errorLogs.single, isNot(contains('RESET99')));
      },
    );

    test('escapeLikePattern escapes SQL LIKE metacharacters safely', () {
      expect(
        CampusIssueValidator.escapeLikePattern(r'100%_block\a'),
        r'100\%\_block\\a',
      );
    });

    test(
      'validates attachment kinds, MIME types, sizes, filenames, and paths',
      () {
        expect(
          CampusIssueValidator.requireValidAttachmentKind('student_evidence'),
          CampusIssueConstants.attachmentKindStudentEvidence,
        );
        expect(
          CampusIssueValidator.requireValidAttachmentKind('ADMIN_PROOF'),
          CampusIssueConstants.attachmentKindAdminProof,
        );
        expect(
          () => CampusIssueValidator.requireValidAttachmentKind('OTHER'),
          throwsA(isA<CampusIssueException>()),
        );

        expect(
          CampusIssueValidator.requireValidAttachmentMimeType(' IMAGE/JPEG '),
          'image/jpeg',
        );
        expect(
          () => CampusIssueValidator.requireValidAttachmentMimeType(
            'application/x-msdownload',
          ),
          throwsA(isA<CampusIssueException>()),
        );

        expect(
          CampusIssueValidator.requireValidAttachmentSize(
            CampusIssueConstants.maxImageAttachmentBytes,
            'image/png',
          ),
          CampusIssueConstants.maxImageAttachmentBytes,
        );
        expect(
          () => CampusIssueValidator.requireValidAttachmentSize(
            CampusIssueConstants.maxImageAttachmentBytes + 1,
            'image/png',
          ),
          throwsA(isA<CampusIssueException>()),
        );
        expect(
          CampusIssueValidator.requireValidAttachmentSize(
            CampusIssueConstants.maxVideoAttachmentBytes,
            'video/mp4',
          ),
          CampusIssueConstants.maxVideoAttachmentBytes,
        );

        expect(
          CampusIssueValidator.requireValidAttachmentFileName(
            r'C:\fakepath\../../damaged router (1).jpg',
          ),
          'damaged_router__1_.jpg',
        );
        expect(
          CampusIssueValidator.requireValidAttachmentStoragePath(
            'campusfix/issues/42/student_evidence/123_photo.jpg',
            issueId: 42,
            kind: 'STUDENT_EVIDENCE',
          ),
          'campusfix/issues/42/student_evidence/123_photo.jpg',
        );
        expect(
          () => CampusIssueValidator.requireValidAttachmentStoragePath(
            'campusfix/issues/99/student_evidence/123_photo.jpg',
            issueId: 42,
            kind: 'STUDENT_EVIDENCE',
          ),
          throwsA(isA<CampusIssueException>()),
        );
      },
    );

    test(
      'M10 sends transactional notification emails and dispatches FCM HTTP v1 pushes',
      () async {
        late Map<String, dynamic> emailBody;
        final emailClient = MockClient((request) async {
          emailBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response('{"id":"notif_1"}', 200);
        });
        final emailSender = CustomHttpEmailSender(
          config: const CustomEmailProviderConfig(
            provider: 'resend',
            apiKey: 're_secret',
            fromAddress: 'CampusFix <noreply@campus.test>',
          ),
          httpClient: emailClient,
        );
        final emailOk = await emailSender.sendTransactionalEmail(
          email: 'student@campus.test',
          subject: 'CampusFix: Complaint #12 — RESOLVED',
          heading: 'Complaint #12 • Resolved',
          bodyText: 'Power restored in Block C.',
          badgeLabel: 'Resolved',
        );
        expect(emailOk, isTrue);
        expect(emailBody['subject'], 'CampusFix: Complaint #12 — RESOLVED');
        expect(emailBody['html'], contains('Resolved'));

        expect(
          resolveFcmConfigFromLookup(
            (_) => '{"project_id":"demo"}',
            environment: const {},
          ),
          isNull,
        );
        final validServiceJson = jsonEncode({
          'project_id': 'campusfix-demo',
          'client_email': 'fcm@campusfix-demo.iam.gserviceaccount.com',
          'private_key':
              '-----BEGIN PRIVATE KEY-----\nTEST\n-----END PRIVATE KEY-----\n',
        });
        final fcmConfig = resolveFcmConfigFromLookup(
          (k) => k == 'fcmServiceAccountJson' ? validServiceJson : null,
          environment: const {},
        );
        expect(fcmConfig, isNotNull);
        expect(fcmConfig!.projectId, 'campusfix-demo');

        final sentPayloads = <Map<String, dynamic>>[];
        final fcmClient = MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          sentPayloads.add(body);
          final token = (body['message'] as Map<String, dynamic>)['token'];
          if (token == 'stale-token') {
            return http.Response(
              '{"error":{"status":"NOT_FOUND","details":[{"errorCode":"UNREGISTERED"}]}}',
              404,
            );
          }
          return http.Response(
            '{"name":"projects/campusfix-demo/messages/1"}',
            200,
          );
        });
        final fcmSender = FcmPushSender(
          config: fcmConfig,
          authorizedClient: fcmClient,
        );
        final batch = await fcmSender.sendToTokens(
          tokens: const ['valid-token', 'stale-token'],
          title: 'Complaint #12 • Resolved',
          body: 'Power restored in Block C.',
          data: const {'issueId': '12', 'eventType': 'RESOLVED'},
        );
        expect(batch.sentCount, 1);
        expect(batch.invalidTokens, ['stale-token']);
        expect(sentPayloads, hasLength(2));
      },
    );

    test(
      'M11 validates campus slugs, host subdomain resolution, and email domain restrictions',
      () {
        expect(
          TenantService.extractSlugFromHost('mit.campusfix.app'),
          'mit',
        );
        expect(
          TenantService.extractSlugFromHost('localhost:8082'),
          isNull,
        );
        expect(
          TenantService.extractSlugFromHost(
            'campusfix-jeeveshpara.serverpod.space',
          ),
          isNull,
        );
        expect(TenantService.requireValidSlug('  IIT-Delhi  '), 'iit-delhi');
        expect(
          () => TenantService.requireValidSlug('ab'),
          throwsA(isA<CampusIssueException>()),
        );

        final restrictedOrg = Organization(
          id: 2,
          name: 'MIT Campus',
          slug: 'mit',
          allowedEmailDomains: 'mit.edu,cs.mit.edu',
          requireDomainMatch: true,
          autoVerifyAllowedDomains: false,
          adminEmailsJson: '["dean@mit.edu"]',
          isActive: true,
          createdAt: DateTime.utc(2026, 12, 25),
        );
        expect(
          TenantService.isEmailAllowedForOrganization(
            restrictedOrg,
            'alex@mit.edu',
          ),
          isTrue,
        );
        expect(
          TenantService.isEmailAllowedForOrganization(
            restrictedOrg,
            'outsider@gmail.com',
          ),
          isFalse,
        );
        expect(
          TenantService.isTenantAllowlistedAdmin(
            restrictedOrg,
            'DEAN@MIT.EDU',
          ),
          isTrue,
        );
        expect(TenantService.requireCreatableSlug('dtu-main'), 'dtu-main');
        for (final reserved in const [
          'default',
          'colleges',
          'college',
          'admin',
          'login',
          'register',
          'www',
          'app',
          'staging',
          'api',
        ]) {
          expect(
            () => TenantService.requireCreatableSlug(reserved),
            throwsA(
              isA<CampusIssueException>().having(
                (e) => e.code,
                'code',
                'validation_error',
              ),
            ),
          );
        }
        expect(TenantService.extractSlugFromHost('app.campusfix.app'), isNull);
        expect(
          CampusIssueValidator.requireValidCategory(
            'Hostel Wi-Fi',
            allowedCategories: const ['Hostel Wi-Fi', 'Lab AC'],
          ),
          'Hostel Wi-Fi',
        );
        expect(
          () => CampusIssueValidator.requireMatchingAttachmentExtension(
            'payload.html',
            'image/png',
          ),
          throwsA(
            isA<CampusIssueException>().having(
              (e) => e.code,
              'code',
              'validation_error',
            ),
          ),
        );
      },
    );
  });
}
