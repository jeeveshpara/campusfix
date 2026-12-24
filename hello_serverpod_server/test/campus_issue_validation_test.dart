import 'dart:convert';

import 'package:hello_serverpod_server/src/auth/campus_fix_auth.dart';
import 'package:hello_serverpod_server/src/auth/campus_fix_email_sender.dart';
import 'package:hello_serverpod_server/src/campus_issues/campus_issue_constants.dart';
import 'package:hello_serverpod_server/src/campus_issues/campus_issue_validator.dart';
import 'package:hello_serverpod_server/src/generated/protocol.dart';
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
  });
}
