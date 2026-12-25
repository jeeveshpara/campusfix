import 'dart:async';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../auth/campus_fix_email_sender.dart';
import '../generated/protocol.dart';
import 'fcm_push_sender.dart';

/// Central event-streaming and omnichannel (Email + FCM) notification dispatcher.
abstract final class NotificationDispatchService {
  static String staffChannelForOrg(int organizationId) =>
      'campusfix:events:org:$organizationId:staff';

  static String departmentChannel(int departmentId) =>
      'campusfix:events:dept:$departmentId';

  static String userChannel(UuidValue authUserId) =>
      'campusfix:events:user:${authUserId.uuid}';

  /// Publishes a live WebSocket [CampusIssueEvent] to scoped Serverpod
  /// `MessageCentral` channels and dispatches best-effort email/FCM alerts.
  static Future<void> notifyIssueChange(
    Session session, {
    required String eventType,
    required CampusIssue issue,
    required String summary,
    UuidValue? actorUserId,
    String? actorDisplayName,
    bool sendExternalNotifications = true,
  }) async {
    final now = DateTime.now().toUtc();
    final event = CampusIssueEvent(
      eventType: eventType,
      issue: issue,
      summary: summary,
      actorUserId: actorUserId,
      actorDisplayName: actorDisplayName,
      timestamp: now,
    );

    final targets = <String>{
      if (issue.organizationId != null)
        staffChannelForOrg(issue.organizationId!)
      else
        'campusfix:events:staff',
    };
    if (issue.departmentId != null) {
      targets.add(departmentChannel(issue.departmentId!));
    }
    if (issue.studentId != null) {
      targets.add(userChannel(issue.studentId!));
    }
    if (issue.assignedAdminId != null) {
      targets.add(userChannel(issue.assignedAdminId!));
    }

    for (final channel in targets) {
      try {
        await session.messages.postMessage(channel, event);
      } catch (error, stackTrace) {
        session.log(
          'Unable to publish stream event on channel $channel: $error',
          level: LogLevel.warning,
          exception: error,
          stackTrace: stackTrace,
        );
      }
    }

    if (!sendExternalNotifications) return;

    await _dispatchExternal(
      session,
      eventType: eventType,
      issue: issue,
      summary: summary,
      actorUserId: actorUserId,
    );
  }

  static Future<void> _dispatchExternal(
    Session session, {
    required String eventType,
    required CampusIssue issue,
    required String summary,
    UuidValue? actorUserId,
  }) async {
    final recipients = <UuidValue>{};
    if (issue.studentId != null && issue.studentId != actorUserId) {
      recipients.add(issue.studentId!);
    }
    if (issue.assignedAdminId != null && issue.assignedAdminId != actorUserId) {
      recipients.add(issue.assignedAdminId!);
    }
    if (recipients.isEmpty) return;

    final emailConfig = resolveCustomEmailConfig(session.server.serverpod);
    final fcmConfig = resolveFcmConfig(session.server.serverpod);
    if (emailConfig == null && fcmConfig == null) {
      return;
    }

    final CustomHttpEmailSender? emailSender = emailConfig != null
        ? CustomHttpEmailSender(config: emailConfig)
        : null;
    final FcmPushSender? fcmSender = fcmConfig != null
        ? FcmPushSender(config: fcmConfig)
        : null;

    try {
      final issueLabel = issue.id != null
          ? 'Complaint #${issue.id}'
          : 'Complaint';
      final title = '$issueLabel • ${issue.status}';
      final emailBody =
          'Update on "${issue.title}" (${issue.category}, ${issue.location}):\n'
          '$summary\n\n'
          'Current status: ${issue.status}';

      for (final recipientId in recipients) {
        final pref = await UserNotificationPreference.db.findFirstRow(
          session,
          where: (t) => t.authUserId.equals(recipientId),
        );
        final emailAllowed = pref?.emailEnabled ?? true;
        final pushAllowed = pref?.pushEnabled ?? true;

        if (emailAllowed && emailSender != null) {
          final profile = await AuthServices.instance.userProfiles
              .maybeFindUserProfileByUserId(session, recipientId);
          final email = profile?.email?.trim();
          if (email != null && email.contains('@')) {
            await emailSender.sendTransactionalEmail(
              email: email,
              subject: 'CampusFix: $issueLabel — $eventType',
              heading: title,
              bodyText: emailBody,
              badgeLabel: issue.status,
              log: (message, {isError = false, error, stackTrace}) {
                session.log(
                  message,
                  level: isError ? LogLevel.warning : LogLevel.info,
                  exception: error,
                  stackTrace: stackTrace,
                );
              },
            );
          }
        }

        if (pushAllowed && fcmSender != null) {
          final activeTokens = await UserDeviceToken.db.find(
            session,
            where: (t) =>
                t.authUserId.equals(recipientId) & t.isActive.equals(true),
          );
          if (activeTokens.isNotEmpty) {
            final result = await fcmSender.sendToTokens(
              tokens: activeTokens.map((t) => t.fcmToken).toList(),
              title: title,
              body: summary,
              data: {
                if (issue.id != null) 'issueId': '${issue.id}',
                'eventType': eventType,
                'status': issue.status,
              },
              log: (message, {isError = false, error, stackTrace}) {
                session.log(
                  message,
                  level: isError ? LogLevel.warning : LogLevel.info,
                  exception: error,
                  stackTrace: stackTrace,
                );
              },
            );
            if (result.invalidTokens.isNotEmpty) {
              await _deactivateTokens(session, result.invalidTokens);
            }
          }
        }
      }
    } catch (error, stackTrace) {
      session.log(
        'Non-fatal error dispatching M10 external notifications: $error',
        level: LogLevel.warning,
        exception: error,
        stackTrace: stackTrace,
      );
    } finally {
      emailSender?.dispose();
    }
  }

  static Future<void> _deactivateTokens(
    Session session,
    List<String> tokens,
  ) async {
    final now = DateTime.now().toUtc();
    for (final token in tokens) {
      final existing = await UserDeviceToken.db.findFirstRow(
        session,
        where: (t) => t.fcmToken.equals(token),
      );
      if (existing != null && existing.isActive) {
        existing.isActive = false;
        existing.updatedAt = now;
        await UserDeviceToken.db.updateRow(
          session,
          existing,
          columns: (t) => [t.isActive, t.updatedAt],
        );
      }
    }
  }
}
