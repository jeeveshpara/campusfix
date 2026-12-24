// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Shared CampusFix domain constants aligned with the existing backend schema.
abstract final class IssueConstants {
  static const String statusPending = 'Pending';
  static const String statusInProgress = 'In Progress';
  static const String statusResolved = 'Resolved';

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
  static const int maxDescriptionLength = 1000;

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
