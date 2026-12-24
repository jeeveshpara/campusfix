/// Server-side domain constants and transition rules for CampusFix.
abstract final class CampusIssueConstants {
  static const String statusPending = 'Pending';
  static const String statusInProgress = 'In Progress';
  static const String statusResolved = 'Resolved';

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
}
