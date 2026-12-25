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

  static String requireValidCategory(
    String raw, {
    Iterable<String>? allowedCategories,
  }) {
    final value = raw.trim();
    final allowed = (allowedCategories != null && allowedCategories.isNotEmpty)
        ? allowedCategories.toList()
        : CampusIssueConstants.allowedCategories.toList();
    for (final candidate in allowed) {
      if (candidate.toLowerCase() == value.toLowerCase()) {
        return candidate;
      }
    }
    throw CampusIssueException(
      code: 'validation_error',
      message: 'Invalid category. Allowed values: ${allowed.join(', ')}.',
    );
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

  static String requireValidPriority(String raw) {
    final normalized = raw.trim();
    for (final candidate in CampusIssueConstants.allowedPriorities) {
      if (candidate.toLowerCase() == normalized.toLowerCase()) {
        return candidate;
      }
    }
    throw CampusIssueException(
      code: 'validation_error',
      message:
          'Invalid priority. Allowed values: ${CampusIssueConstants.allowedPriorities.join(', ')}.',
    );
  }

  static String? optionalValidPriority(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    return requireValidPriority(raw);
  }

  static int requireValidSatisfactionRating(int rating) {
    if (rating < CampusIssueConstants.minSatisfactionRating ||
        rating > CampusIssueConstants.maxSatisfactionRating) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Satisfaction rating must be between ${CampusIssueConstants.minSatisfactionRating} and ${CampusIssueConstants.maxSatisfactionRating}.',
      );
    }
    return rating;
  }

  static String? optionalValidCategory(
    String? raw, {
    Iterable<String>? allowedCategories,
  }) {
    if (raw == null || raw.trim().isEmpty) return null;
    return requireValidCategory(raw, allowedCategories: allowedCategories);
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

  static String requireValidAttachmentKind(String raw) {
    final normalized = raw.trim().toUpperCase();
    if (!CampusIssueConstants.allowedAttachmentKinds.contains(normalized)) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Invalid attachment kind. Allowed values: ${CampusIssueConstants.allowedAttachmentKinds.join(', ')}.',
      );
    }
    return normalized;
  }

  static String requireValidAttachmentMimeType(String raw) {
    final normalized = raw.trim().toLowerCase();
    if (!CampusIssueConstants.allowedAttachmentMimeTypes.contains(normalized)) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Unsupported file type "$normalized". Allowed images: JPEG, PNG, WebP. Allowed videos: MP4, MOV, WebM.',
      );
    }
    return normalized;
  }

  static int maxBytesForAttachmentMimeType(String mimeType) {
    final normalized = requireValidAttachmentMimeType(mimeType);
    if (CampusIssueConstants.allowedVideoMimeTypes.contains(normalized)) {
      return CampusIssueConstants.maxVideoAttachmentBytes;
    }
    return CampusIssueConstants.maxImageAttachmentBytes;
  }

  static int requireValidAttachmentSize(int sizeBytes, String mimeType) {
    final maxBytes = maxBytesForAttachmentMimeType(mimeType);
    if (sizeBytes <= 0) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Attachment file cannot be empty.',
      );
    }
    if (sizeBytes > maxBytes) {
      final maxMb = maxBytes ~/ (1024 * 1024);
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Attachment exceeds the ${maxMb}MB size limit.',
      );
    }
    return sizeBytes;
  }

  /// Sanitizes user-supplied filenames into a safe single path segment.
  static String requireValidAttachmentFileName(String raw) {
    final baseName = raw.trim().split(RegExp(r'[/\\]')).last.trim();
    if (baseName.isEmpty) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Attachment file name is required.',
      );
    }
    final sanitized = baseName
        .replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_')
        .replaceAll(RegExp(r'\.{2,}'), '.');
    if (sanitized.isEmpty || sanitized == '.' || sanitized == '..') {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Attachment file name contains only invalid characters.',
      );
    }
    if (sanitized.length > CampusIssueConstants.maxAttachmentFileNameLength) {
      return sanitized.substring(
        sanitized.length - CampusIssueConstants.maxAttachmentFileNameLength,
      );
    }
    return sanitized;
  }

  static const Map<String, Set<String>> _mimeExtensions = {
    'image/jpeg': {'.jpg', '.jpeg'},
    'image/png': {'.png'},
    'image/webp': {'.webp'},
    'video/mp4': {'.mp4'},
    'video/webm': {'.webm'},
    'video/quicktime': {'.mov'},
  };

  /// Verifies that the filename extension matches the declared [mimeType].
  static void requireMatchingAttachmentExtension(
    String fileName,
    String mimeType,
  ) {
    final cleanMime = requireValidAttachmentMimeType(mimeType);
    final allowedExts = _mimeExtensions[cleanMime];
    if (allowedExts == null) return;
    final dot = fileName.lastIndexOf('.');
    if (dot <= 0 || dot == fileName.length - 1) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Attachment file name must include a valid extension (${allowedExts.join(', ')}).',
      );
    }
    final ext = fileName.substring(dot).toLowerCase();
    if (!allowedExts.contains(ext)) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Attachment extension "$ext" does not match declared MIME type "$cleanMime".',
      );
    }
  }

  static String buildAttachmentPrefix(int issueId, String kind) {
    final cleanKind = requireValidAttachmentKind(kind);
    return 'campusfix/issues/$issueId/${cleanKind.toLowerCase()}/';
  }

  static String requireValidAttachmentStoragePath(
    String rawPath, {
    required int issueId,
    required String kind,
  }) {
    final clean = rawPath.trim();
    final expectedPrefix = buildAttachmentPrefix(issueId, kind);
    if (!clean.startsWith(expectedPrefix) ||
        clean.contains('..') ||
        clean.contains(r'\') ||
        clean.length <= expectedPrefix.length) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Invalid attachment storage path for complaint #$issueId.',
      );
    }
    final tail = clean.substring(expectedPrefix.length);
    if (tail.contains('/') || !RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(tail)) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Invalid attachment storage path format for complaint #$issueId.',
      );
    }
    return clean;
  }
}
