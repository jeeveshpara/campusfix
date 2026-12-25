// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:campusfix_client/campusfix_client.dart';

/// Shared CampusFix domain constants aligned with the existing backend schema.
abstract final class IssueConstants {
  static const String statusPending = 'Pending';
  static const String statusInProgress = 'In Progress';
  static const String statusResolved = 'Resolved';

  static const String priorityLow = 'Low';
  static const String priorityMedium = 'Medium';
  static const String priorityHigh = 'High';
  static const String priorityUrgent = 'Urgent';

  static const List<String> priorities = [
    priorityLow,
    priorityMedium,
    priorityHigh,
    priorityUrgent,
  ];

  static const Duration studentReopenWindow = Duration(days: 7);

  static const List<String> statuses = [
    statusPending,
    statusInProgress,
    statusResolved,
  ];

  static List<String> statusChoices(String current) => switch (current) {
    statusPending => const [statusPending, statusInProgress, statusResolved],
    statusInProgress => const [statusPending, statusInProgress, statusResolved],
    statusResolved => const [statusInProgress, statusResolved],
    _ => [current],
  };

  static const List<String> categories = [
    'Wi-Fi',
    'Electricity',
    'Classroom',
    'Water',
    'Cleanliness',
    'Other',
  ];

  static const int maxTitleLength = 120;
  static const int maxLocationLength = 120;
  static const int maxDescriptionLength = 2000;

  static const String attachmentKindStudentEvidence = 'STUDENT_EVIDENCE';
  static const String attachmentKindAdminProof = 'ADMIN_PROOF';
  static const int maxImageAttachmentBytes = 5 * 1024 * 1024;
  static const int maxVideoAttachmentBytes = 20 * 1024 * 1024;
  static const int maxAttachmentsPerIssue = 10;
  static const int maxAttachmentsPerSubmission = 3;

  static IconData categoryIcon(String category) {
    switch (category) {
      case 'Wi-Fi':
        return Icons.wifi_rounded;
      case 'Electricity':
        return Icons.bolt_rounded;
      case 'Classroom':
        return Icons.meeting_room_rounded;
      case 'Water':
        return Icons.water_drop_rounded;
      case 'Cleanliness':
        return Icons.cleaning_services_rounded;
      default:
        return Icons.report_problem_rounded;
    }
  }

  static IconData statusIcon(String status) {
    switch (status) {
      case statusResolved:
        return Icons.check_circle_rounded;
      case statusInProgress:
        return Icons.autorenew_rounded;
      default:
        return Icons.schedule_rounded;
    }
  }

  static Color statusColor(String status, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    switch (status) {
      case statusResolved:
        return isDark ? const Color(0xFF34D399) : const Color(0xFF047857);
      case statusInProgress:
        return isDark ? const Color(0xFF60A5FA) : const Color(0xFF1D4ED8);
      default:
        return isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
    }
  }

  static Color statusContainerColor(String status, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    switch (status) {
      case statusResolved:
        return isDark ? const Color(0xFF064E3B) : const Color(0xFFD1FAE5);
      case statusInProgress:
        return isDark ? const Color(0xFF1E3A8A) : const Color(0xFFDBEAFE);
      default:
        return isDark ? const Color(0xFF78350F) : const Color(0xFFFEF3C7);
    }
  }

  static Color categoryColor(String category, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    switch (category) {
      case 'Wi-Fi':
        return isDark ? const Color(0xFF818CF8) : const Color(0xFF4338CA);
      case 'Electricity':
        return isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
      case 'Classroom':
        return isDark ? const Color(0xFF38BDF8) : const Color(0xFF0369A1);
      case 'Water':
        return isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0F766E);
      case 'Cleanliness':
        return isDark ? const Color(0xFF34D399) : const Color(0xFF047857);
      default:
        return isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);
    }
  }

  static Color priorityColor(String priority, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    switch (priority.toLowerCase()) {
      case 'urgent':
        return isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626);
      case 'high':
        return isDark ? const Color(0xFFFB923C) : const Color(0xFFEA580C);
      case 'low':
        return isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
      default:
        return isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);
    }
  }

  static IconData priorityIcon(String priority) {
    switch (priority.toLowerCase()) {
      case 'urgent':
        return Icons.priority_high_rounded;
      case 'high':
        return Icons.keyboard_double_arrow_up_rounded;
      case 'low':
        return Icons.keyboard_arrow_down_rounded;
      default:
        return Icons.drag_handle_rounded;
    }
  }

  static bool canStudentReopen(CampusIssue issue, {DateTime? now}) {
    if (issue.status != statusResolved || issue.resolvedAt == null) {
      return false;
    }
    final current = (now ?? DateTime.now()).toUtc();
    return current.difference(issue.resolvedAt!.toUtc()) <= studentReopenWindow;
  }

  static String? slaStatusLabel(CampusIssue issue, {DateTime? now}) {
    if (issue.status == statusResolved) return null;
    if (issue.slaBreached == true) return 'SLA Breached';
    final due = issue.resolutionDueAt?.toUtc();
    if (due == null) return null;
    final diff = due.difference((now ?? DateTime.now()).toUtc());
    if (diff.isNegative) return 'SLA Overdue';
    if (diff.inDays >= 1) return 'Due in ${diff.inDays}d ${diff.inHours % 24}h';
    if (diff.inHours >= 1) return 'Due in ${diff.inHours}h';
    return 'Due in ${diff.inMinutes.clamp(1, 59)}m';
  }

  static int statusStepIndex(String status) {
    switch (status) {
      case statusInProgress:
        return 1;
      case statusResolved:
        return 2;
      default:
        return 0;
    }
  }

  static String formatTimestamp(DateTime dateTime) {
    final local = dateTime.toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[local.month - 1];
    final day = local.day.toString().padLeft(2, '0');
    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '$day $month ${local.year}, $hour12:$minute $period';
  }
}

/// Active UI workspace role.
///
/// Server-enforced authentication via `serverpod_auth_idp` is planned for M3.
enum AppRole {
  student,
  admin,
}

/// Sort order options for complaint lists.
enum IssueSortOrder {
  newestFirst,
  oldestFirst,
  byStatus,
}

extension IssueSortOrderLabel on IssueSortOrder {
  String get label {
    switch (this) {
      case IssueSortOrder.newestFirst:
        return 'Newest first';
      case IssueSortOrder.oldestFirst:
        return 'Oldest first';
      case IssueSortOrder.byStatus:
        return 'By status';
    }
  }
}
