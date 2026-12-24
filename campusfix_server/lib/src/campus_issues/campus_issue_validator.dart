import '../generated/protocol.dart';
import 'campus_issue_constants.dart';

/// Pure server-side input and workflow validation helpers for CampusFix.
abstract final class CampusIssueValidator {
  static String requireValidTitle(String raw) {
    final value = raw.trim();
    if (value.isEmpty) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Complaint title is required.',
      );
    }
    if (value.length < CampusIssueConstants.minTitleLength) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Complaint title must be at least ${CampusIssueConstants.minTitleLength} characters.',
      );
    }
    if (value.length > CampusIssueConstants.maxTitleLength) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Complaint title must be at most ${CampusIssueConstants.maxTitleLength} characters.',
      );
    }
    return value;
  }

  static String requireValidDescription(String raw) {
    final value = raw.trim();
    if (value.isEmpty) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Complaint description is required.',
      );
    }
    if (value.length < CampusIssueConstants.minDescriptionLength) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Complaint description must be at least ${CampusIssueConstants.minDescriptionLength} characters.',
      );
    }
    if (value.length > CampusIssueConstants.maxDescriptionLength) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Complaint description must be at most ${CampusIssueConstants.maxDescriptionLength} characters.',
      );
    }
    return value;
  }

  static String requireValidLocation(String raw) {
    final value = raw.trim();
    if (value.isEmpty) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Campus location is required.',
      );
    }
    if (value.length < CampusIssueConstants.minLocationLength) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Campus location must be at least ${CampusIssueConstants.minLocationLength} characters.',
      );
    }
    if (value.length > CampusIssueConstants.maxLocationLength) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Campus location must be at most ${CampusIssueConstants.maxLocationLength} characters.',
      );
    }
    return value;
  }

  static String requireValidCategory(String raw) {
    final value = raw.trim();
    if (!CampusIssueConstants.allowedCategories.contains(value)) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Invalid category. Allowed values: ${CampusIssueConstants.allowedCategories.join(', ')}.',
      );
    }
    return value;
  }

  static String requireValidStatus(String raw) {
    final value = raw.trim();
    if (!CampusIssueConstants.allowedStatuses.contains(value)) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Invalid status. Allowed values: ${CampusIssueConstants.allowedStatuses.join(', ')}.',
      );
    }
    return value;
  }

  static String? optionalValidCategory(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    return requireValidCategory(raw);
  }

  static String? optionalValidStatus(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    return requireValidStatus(raw);
  }

  static String? optionalValidRemarks(String? raw) {
    if (raw == null) return null;
    final value = raw.trim();
    if (value.isEmpty) return null;
    if (value.length > CampusIssueConstants.maxRemarksLength) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Remarks must be at most ${CampusIssueConstants.maxRemarksLength} characters.',
      );
    }
    return value;
  }

  static String requireValidRemarks(String raw) {
    final value = optionalValidRemarks(raw);
    if (value == null) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Remark text is required.',
      );
    }
    return value;
  }

  static String requireValidFullName(String raw) {
    final value = raw.trim();
    if (value.length < CampusIssueConstants.minFullNameLength ||
        value.length > CampusIssueConstants.maxFullNameLength) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Full name must be between ${CampusIssueConstants.minFullNameLength} and ${CampusIssueConstants.maxFullNameLength} characters.',
      );
    }
    return value;
  }

  static String? sanitizeQuery(String? raw) {
    if (raw == null) return null;
    final value = raw.trim();
    if (value.isEmpty) return null;
    return value.length > CampusIssueConstants.maxQueryLength
        ? value.substring(0, CampusIssueConstants.maxQueryLength)
        : value;
  }

  /// Escapes SQL LIKE/ILIKE metacharacters (`\`, `%`, `_`) so user search
  /// queries match literal characters rather than acting as wildcards.
  static String escapeLikePattern(String raw) {
    return raw
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
  }

  static void validateStatusTransition({
    required String currentStatus,
    required String targetStatus,
  }) {
    if (currentStatus == targetStatus) {
      throw CampusIssueException(
        code: 'invalid_transition',
        message: 'Complaint is already in "$currentStatus" status.',
      );
    }

    final allowed =
        CampusIssueConstants.allowedTransitions[currentStatus] ?? const {};
    if (!allowed.contains(targetStatus)) {
      throw CampusIssueException(
        code: 'invalid_transition',
        message:
            'Cannot transition complaint from "$currentStatus" to "$targetStatus".',
      );
    }
  }
}
