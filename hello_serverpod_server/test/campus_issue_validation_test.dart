import 'package:hello_serverpod_server/src/auth/campus_fix_auth.dart';
import 'package:hello_serverpod_server/src/campus_issues/campus_issue_constants.dart';
import 'package:hello_serverpod_server/src/campus_issues/campus_issue_validator.dart';
import 'package:hello_serverpod_server/src/generated/protocol.dart';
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
}
