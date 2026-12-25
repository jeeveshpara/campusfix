/// Server-side domain constants and transition rules for CampusFix.
abstract final class CampusIssueConstants {
  static const String statusPending = 'Pending';
  static const String statusInProgress = 'In Progress';
  static const String statusResolved = 'Resolved';

  static const String priorityLow = 'Low';
  static const String priorityMedium = 'Medium';
  static const String priorityHigh = 'High';
  static const String priorityUrgent = 'Urgent';

  static const List<String> allowedPriorities = [
    priorityLow,
    priorityMedium,
    priorityHigh,
    priorityUrgent,
  ];

  static const Duration studentReopenWindow = Duration(days: 7);
  static const int minSatisfactionRating = 1;
  static const int maxSatisfactionRating = 5;

  static const Set<String> allowedStatuses = {
    statusPending,
    statusInProgress,
    statusResolved,
  };

  static const Set<String> allowedCategories = {
    'Wi-Fi',
    'Electricity',
    'Classroom',
    'Water',
    'Cleanliness',
    'Other',
  };

  /// Valid status transitions from each state.
  static const Map<String, Set<String>> allowedTransitions = {
    statusPending: {statusInProgress, statusResolved},
    statusInProgress: {statusPending, statusResolved},
    statusResolved: {statusInProgress},
  };

  static const int minTitleLength = 4;
  static const int maxTitleLength = 120;
  static const int minLocationLength = 2;
  static const int maxLocationLength = 120;
  static const int minDescriptionLength = 10;
  static const int maxDescriptionLength = 2000;
  static const int maxRemarksLength = 1000;
  static const int minFullNameLength = 2;
  static const int maxFullNameLength = 100;
  static const int maxQueryLength = 120;
  static const int defaultListLimit = 100;
  static const int maxListLimit = 500;

  static const String attachmentStorageId = 'private';
  static const String attachmentKindStudentEvidence = 'STUDENT_EVIDENCE';
  static const String attachmentKindAdminProof = 'ADMIN_PROOF';
  static const Set<String> allowedAttachmentKinds = {
    attachmentKindStudentEvidence,
    attachmentKindAdminProof,
  };
  static const Set<String> allowedImageMimeTypes = {
    'image/jpeg',
    'image/png',
    'image/webp',
  };
  static const Set<String> allowedVideoMimeTypes = {
    'video/mp4',
    'video/quicktime',
    'video/webm',
  };
  static const Set<String> allowedAttachmentMimeTypes = {
    ...allowedImageMimeTypes,
    ...allowedVideoMimeTypes,
  };
  static const int maxImageAttachmentBytes = 5 * 1024 * 1024;
  static const int maxVideoAttachmentBytes = 20 * 1024 * 1024;
  static const int maxAttachmentsPerIssue = 10;
  static const int maxAttachmentFileNameLength = 120;
}
