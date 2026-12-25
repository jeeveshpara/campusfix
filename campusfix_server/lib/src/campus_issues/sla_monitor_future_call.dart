import 'package:serverpod/serverpod.dart';

import 'campus_fix_ops_service.dart';

/// Recurring Serverpod [FutureCall] that monitors active complaints for SLA
/// breaches and auto-escalates overdue unassigned issues.
class SlaMonitorFutureCall extends FutureCall {
  static const String recurringIdentifier = 'campusfix-sla-monitor-recurring';

  Future<void> scanOverdue(Session session) async {
    final escalated = await CampusFixOpsService.scanAndEscalateOverdueIssues(
      session,
    );
    if (escalated > 0) {
      session.log(
        'CampusFix SLA Monitor escalated $escalated overdue complaint(s).',
        level: LogLevel.info,
      );
    }
  }
}
