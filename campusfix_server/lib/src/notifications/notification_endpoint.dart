import 'dart:async';

import 'package:serverpod/serverpod.dart';

import '../auth/campus_fix_auth.dart';
import '../generated/protocol.dart';
import '../organizations/tenant_service.dart';
import 'notification_dispatch_service.dart';

/// Real-time Serverpod streaming endpoint and user notification preferences /
/// FCM device-token management endpoint.
class NotificationEndpoint extends Endpoint {
  static const Set<String> _allowedPlatforms = {'android', 'web', 'ios'};

  @override
  bool get requireLogin => true;

  /// Streams live [CampusIssueEvent] updates scoped strictly by role,
  /// assigned department, and complaint ownership.
  Stream<CampusIssueEvent> watchUpdates(Session session) async* {
    final userId = requireAuthUserId(session);
    await ensureUserNotBlocked(session, userId);
    final pref = await UserNotificationPreference.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(userId),
    );
    if (pref != null && !pref.realtimeEnabled) {
      return;
    }

    final membership = await TenantService.requireCallerMembership(
      session,
      userId,
    );
    final channels = <String>{NotificationDispatchService.userChannel(userId)};
    if (isSessionAdmin(session)) {
      channels.add(
        NotificationDispatchService.staffChannelForOrg(
          membership.organization.id!,
        ),
      );
    } else if (isSessionTechnician(session)) {
      final meta = await CampusUserMetadata.db.findFirstRow(
        session,
        where: (t) => t.authUserId.equals(userId),
      );
      if (meta?.departmentId != null) {
        channels.add(
          NotificationDispatchService.departmentChannel(meta!.departmentId!),
        );
      }
    }

    final controller = StreamController<CampusIssueEvent>();
    final subscriptions = <StreamSubscription<CampusIssueEvent>>[];

    for (final channel in channels) {
      final sub = session.messages
          .createStream<CampusIssueEvent>(channel)
          .listen(
            controller.add,
            onError: controller.addError,
          );
      subscriptions.add(sub);
    }

    controller.onCancel = () async {
      for (final sub in subscriptions) {
        await sub.cancel();
      }
    };

    yield* controller.stream;
  }

  /// Returns the caller's notification preferences (creating defaults if none).
  Future<UserNotificationPreference> getPreferences(Session session) async {
    final userId = requireAuthUserId(session);
    final existing = await UserNotificationPreference.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(userId),
    );
    if (existing != null) return existing;

    return UserNotificationPreference.db.insertRow(
      session,
      UserNotificationPreference(
        authUserId: userId,
        emailEnabled: true,
        pushEnabled: true,
        realtimeEnabled: true,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  /// Updates the caller's Email, Push, and Real-Time notification preferences.
  Future<UserNotificationPreference> updatePreferences(
    Session session, {
    required bool emailEnabled,
    required bool pushEnabled,
    required bool realtimeEnabled,
  }) async {
    final userId = requireAuthUserId(session);
    final now = DateTime.now().toUtc();
    final existing = await UserNotificationPreference.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(userId),
    );
    if (existing == null) {
      return UserNotificationPreference.db.insertRow(
        session,
        UserNotificationPreference(
          authUserId: userId,
          emailEnabled: emailEnabled,
          pushEnabled: pushEnabled,
          realtimeEnabled: realtimeEnabled,
          updatedAt: now,
        ),
      );
    }

    existing.emailEnabled = emailEnabled;
    existing.pushEnabled = pushEnabled;
    existing.realtimeEnabled = realtimeEnabled;
    existing.updatedAt = now;
    return UserNotificationPreference.db.updateRow(
      session,
      existing,
      columns: (t) => [
        t.emailEnabled,
        t.pushEnabled,
        t.realtimeEnabled,
        t.updatedAt,
      ],
    );
  }

  /// Registers or refreshes an FCM device token for the authenticated user.
  Future<UserDeviceToken> registerDeviceToken(
    Session session,
    String fcmToken,
    String platform, {
    String? deviceLabel,
  }) async {
    final userId = requireAuthUserId(session);
    final cleanToken = fcmToken.trim();
    if (cleanToken.isEmpty || cleanToken.length > 512) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'A valid device push token (1–512 characters) is required.',
      );
    }

    final cleanPlatform = platform.trim().toLowerCase();
    if (!_allowedPlatforms.contains(cleanPlatform)) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Invalid platform. Allowed values: android, web, ios.',
      );
    }

    final cleanLabel = deviceLabel?.trim();
    if (cleanLabel != null && cleanLabel.length > 120) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Device label must be at most 120 characters.',
      );
    }

    final now = DateTime.now().toUtc();
    final existing = await UserDeviceToken.db.findFirstRow(
      session,
      where: (t) => t.fcmToken.equals(cleanToken),
    );
    if (existing != null) {
      existing.authUserId = userId;
      existing.platform = cleanPlatform;
      existing.deviceLabel = (cleanLabel == null || cleanLabel.isEmpty)
          ? null
          : cleanLabel;
      existing.isActive = true;
      existing.updatedAt = now;
      return UserDeviceToken.db.updateRow(
        session,
        existing,
        columns: (t) => [
          t.authUserId,
          t.platform,
          t.deviceLabel,
          t.isActive,
          t.updatedAt,
        ],
      );
    }

    return UserDeviceToken.db.insertRow(
      session,
      UserDeviceToken(
        authUserId: userId,
        fcmToken: cleanToken,
        platform: cleanPlatform,
        deviceLabel: (cleanLabel == null || cleanLabel.isEmpty)
            ? null
            : cleanLabel,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  /// Deactivates an FCM device token owned by the caller (e.g., on sign-out).
  Future<bool> unregisterDeviceToken(
    Session session,
    String fcmToken,
  ) async {
    final userId = requireAuthUserId(session);
    final cleanToken = fcmToken.trim();
    if (cleanToken.isEmpty) return false;

    final existing = await UserDeviceToken.db.findFirstRow(
      session,
      where: (t) => t.fcmToken.equals(cleanToken),
    );
    if (existing == null || existing.authUserId != userId) {
      return false;
    }

    existing.isActive = false;
    existing.updatedAt = DateTime.now().toUtc();
    await UserDeviceToken.db.updateRow(
      session,
      existing,
      columns: (t) => [t.isActive, t.updatedAt],
    );
    return true;
  }
}
