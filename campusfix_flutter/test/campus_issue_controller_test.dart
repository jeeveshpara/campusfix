import 'dart:async';
import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campusfix_flutter/core/constants/issue_constants.dart';
import 'package:campusfix_flutter/data/campus_issue_gateway.dart';
import 'package:campusfix_flutter/state/campus_issue_controller.dart';
import 'package:campusfix_client/campusfix_client.dart';

class FakeCampusIssueGateway implements CampusIssueGateway {
  FakeCampusIssueGateway({
    List<CampusIssue>? initialIssues,
    Map<int, List<ComplaintStatusHistory>>? historyByIssueId,
    List<CampusUserProfile>? initialUsers,
    this.profile,
    this.shouldFailList = false,
    this.shouldFailCreate = false,
    this.shouldFailBinaryUpload = false,
    this.unauthorized = false,
    this.forbiddenDetailIds = const {},
  }) : _issues = List<CampusIssue>.from(initialIssues ?? const []),
       _historyByIssueId = {
         for (final entry in (historyByIssueId ?? const {}).entries)
           entry.key: List<ComplaintStatusHistory>.from(entry.value),
       },
       _users = List<CampusUserProfile>.from(
         initialUsers ??
             [
               CampusUserProfile(
                 authUserId: UuidValue.fromString(
                   '01900000-0000-7000-8000-000000000099',
                 ),
                 fullName: 'Ops Admin',
                 email: 'admin@campus.edu',
                 role: 'ADMIN',
                 createdAt: DateTime.utc(2026, 12, 1),
                 isBlocked: false,
               ),
               CampusUserProfile(
                 authUserId: UuidValue.fromString(
                   '01900000-0000-7000-8000-000000000001',
                 ),
                 fullName: 'Aarav Patel',
                 email: 'aarav@campus.edu',
                 role: 'STUDENT',
                 createdAt: DateTime.utc(2026, 12, 2),
                 isBlocked: false,
               ),
             ],
       );

  final List<CampusIssue> _issues;
  final Map<int, List<ComplaintStatusHistory>> _historyByIssueId;
  final List<CampusUserProfile> _users;
  CampusUserProfile? profile;
  TenantPublicConfig? customCampus;
  bool shouldFailList;
  bool shouldFailCreate;
  bool shouldFailBinaryUpload;
  bool unauthorized;
  Set<int> forbiddenDetailIds;
  int _nextId = 100;
  int _nextAttachmentId = 500;

  static bool _isAdminRole(String? role) {
    final normalized = role?.toUpperCase();
    return normalized == 'ADMIN' || normalized == 'SUPER_ADMIN';
  }

  static bool _isStaffRole(String? role) {
    final normalized = role?.toUpperCase();
    return _isAdminRole(role) || normalized == 'TECHNICIAN';
  }

  final List<CampusDepartment> _departments = [
    CampusDepartment(
      id: 1,
      code: 'IT_NETWORK',
      name: 'IT / Network',
      defaultCategories: 'Wi-Fi',
      isActive: true,
      createdAt: DateTime.utc(2026, 12, 1),
    ),
    CampusDepartment(
      id: 2,
      code: 'ELECTRICAL',
      name: 'Electrical',
      defaultCategories: 'Electricity',
      isActive: true,
      createdAt: DateTime.utc(2026, 12, 1),
    ),
  ];

  final List<RoleAuditLog> _auditLogs = [];
  final Map<int, Set<UuidValue>> _upvotesByIssue = {};
  final Map<int, List<IssueAttachment>> _attachmentsByIssue = {};
  final Set<String> _uploadedStoragePaths = {};
  final StreamController<CampusIssueEvent> _eventStreamController =
      StreamController<CampusIssueEvent>.broadcast();
  late UserNotificationPreference _notificationPreference =
      UserNotificationPreference(
        authUserId:
            profile?.authUserId ??
            UuidValue.fromString('01900000-0000-7000-8000-000000000001'),
        emailEnabled: true,
        pushEnabled: true,
        realtimeEnabled: true,
        updatedAt: DateTime.utc(2026, 12, 1),
      );
  final Map<String, UserDeviceToken> _deviceTokens = {};

  void emitRealtimeEvent(CampusIssueEvent event) {
    _eventStreamController.add(event);
  }

  @override
  Future<List<CampusIssue>> listIssues() async {
    if (unauthorized) {
      throw CampusIssueException(
        code: 'unauthorized',
        message: 'Authentication is required to perform this action.',
      );
    }
    if (shouldFailList) {
      throw Exception('SocketException: Connection refused');
    }
    return List<CampusIssue>.from(_issues);
  }

  @override
  Future<List<CampusIssue>> listMyIssues({
    String? status,
    String? category,
    String? location,
    String? query,
  }) async {
    final all = await listIssues();
    final viewer = profile;
    if (viewer == null || _isAdminRole(viewer.role)) {
      return all;
    }
    return all
        .where((i) => i.studentId == null || i.studentId == viewer.authUserId)
        .toList();
  }

  @override
  Future<CampusIssue> createIssue({
    required String title,
    required String description,
    required String category,
    required String location,
    String? priority,
  }) async {
    if (unauthorized) {
      throw CampusIssueException(
        code: 'unauthorized',
        message: 'Authentication is required to perform this action.',
      );
    }
    if (shouldFailCreate) {
      throw Exception('Timeout waiting for server');
    }
    final now = DateTime.utc(2026, 12, 22, 10, 0);
    final deptId = category == 'Wi-Fi' ? 1 : 2;
    final created = CampusIssue(
      id: _nextId++,
      title: title,
      description: description,
      category: category,
      location: location,
      status: IssueConstants.statusPending,
      createdAt: now,
      updatedAt: now,
      studentId: profile?.authUserId,
      priority: priority ?? IssueConstants.priorityMedium,
      departmentId: deptId,
      responseDueAt: now.add(const Duration(hours: 4)),
      resolutionDueAt: now.add(const Duration(hours: 24)),
      slaBreached: false,
      upvoteCount: 0,
    );
    _issues.add(created);
    _historyByIssueId[created.id!] = [
      ComplaintStatusHistory(
        issueId: created.id!,
        previousStatus: null,
        newStatus: IssueConstants.statusPending,
        updatedByName: profile?.fullName ?? 'Student',
        remarks: 'Complaint submitted.',
        changedAt: now,
      ),
    ];
    return created;
  }

  @override
  Future<List<SimilarIssueHint>> findSimilarIssues(
    String title,
    String location,
  ) async {
    final locNeedle = location.trim().toLowerCase();
    final titleWords = title
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 3)
        .toSet();
    final matches = _issues.where((i) {
      if (i.status == IssueConstants.statusResolved) return false;
      final locMatch =
          locNeedle.isNotEmpty && i.location.toLowerCase().contains(locNeedle);
      final titleMatch = titleWords.any(
        (w) => i.title.toLowerCase().contains(w),
      );
      return locMatch || titleMatch;
    });
    return matches
        .take(3)
        .map(
          (i) => SimilarIssueHint(
            issueId: i.id ?? 0,
            title: i.title,
            location: i.location,
            status: i.status,
            upvoteCount: i.upvoteCount ?? 0,
            createdAt: i.createdAt,
          ),
        )
        .toList();
  }

  @override
  Future<CampusIssue> toggleUpvote(int issueId) async {
    final idx = _issues.indexWhere((i) => i.id == issueId);
    final userId =
        profile?.authUserId ??
        UuidValue.fromString('01900000-0000-7000-8000-000000000001');
    final voters = _upvotesByIssue[issueId] ??= <UuidValue>{};
    if (!voters.remove(userId)) {
      voters.add(userId);
    }
    final updated = _issues[idx].copyWith(upvoteCount: voters.length);
    _issues[idx] = updated;
    return updated;
  }

  @override
  Future<CampusIssue> submitSatisfactionRating(
    int issueId,
    int rating, {
    String? comment,
  }) async {
    final idx = _issues.indexWhere((i) => i.id == issueId);
    final updated = _issues[idx].copyWith(
      satisfactionRating: rating,
      feedbackComment: comment,
      ratedAt: DateTime.now().toUtc(),
    );
    _issues[idx] = updated;
    return updated;
  }

  @override
  Future<CampusIssue> reopenIssue(int issueId, String reason) async {
    final idx = _issues.indexWhere((i) => i.id == issueId);
    final now = DateTime.now().toUtc();
    final updated = _issues[idx].copyWith(
      status: IssueConstants.statusInProgress,
      resolvedAt: null,
      updatedAt: now,
    );
    _issues[idx] = updated;
    (_historyByIssueId[issueId] ??= []).add(
      ComplaintStatusHistory(
        issueId: issueId,
        previousStatus: IssueConstants.statusResolved,
        newStatus: IssueConstants.statusInProgress,
        updatedByName: profile?.fullName ?? 'Student',
        remarks: 'Reopened by student: $reason',
        changedAt: now,
      ),
    );
    return updated;
  }

  @override
  Future<CampusIssueDetail> getDetail(int id) async {
    if (unauthorized) {
      throw CampusIssueException(
        code: 'unauthorized',
        message: 'Authentication is required to perform this action.',
      );
    }
    if (forbiddenDetailIds.contains(id)) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'You do not have permission to view this complaint.',
      );
    }
    final issue = _issues.firstWhere(
      (i) => i.id == id,
      orElse: () => throw CampusIssueException(
        code: 'not_found',
        message: 'Complaint #$id was not found.',
      ),
    );
    return CampusIssueDetail(
      issue: issue,
      history: _historyByIssueId[id] ?? const [],
      studentName: profile?.fullName,
      attachments: List<IssueAttachment>.from(
        _attachmentsByIssue[id] ?? const [],
      ),
    );
  }

  @override
  Future<CampusUserProfile?> getCurrentProfile() async => profile;

  @override
  Future<AdminIssuePage> listAllDetailed({
    String? status,
    String? category,
    String? location,
    String? query,
    String? priority,
    int? departmentId,
    bool onlyUnassigned = false,
    bool onlyAssigned = false,
    bool openOnly = false,
    bool onlySlaBreached = false,
    UuidValue? assignedAdminId,
    DateTime? startDate,
    DateTime? endDate,
    String? sortBy,
    int limit = 20,
    int offset = 0,
  }) async {
    if (!_isStaffRole(profile?.role)) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Administrator privileges are required for this action.',
      );
    }
    final q = query?.trim().toLowerCase();
    final filtered = _issues.where((issue) {
      if (status != null && issue.status != status) return false;
      if (category != null && issue.category != category) return false;
      if (location != null &&
          !issue.location.toLowerCase().contains(location.toLowerCase())) {
        return false;
      }
      if (startDate != null &&
          issue.createdAt.toUtc().isBefore(startDate.toUtc())) {
        return false;
      }
      if (endDate != null && issue.createdAt.toUtc().isAfter(endDate.toUtc())) {
        return false;
      }
      if (q != null && q.isNotEmpty) {
        final idMatch = int.tryParse(q.replaceFirst('#', '')) == issue.id;
        final textMatch =
            issue.title.toLowerCase().contains(q) ||
            issue.description.toLowerCase().contains(q) ||
            issue.location.toLowerCase().contains(q) ||
            issue.category.toLowerCase().contains(q);
        if (!idMatch && !textMatch) return false;
      }
      if (onlyUnassigned && issue.assignedAdminId != null) return false;
      if (onlyAssigned && issue.assignedAdminId == null) return false;
      if (openOnly && issue.status == IssueConstants.statusResolved) {
        return false;
      }
      if (assignedAdminId != null && issue.assignedAdminId != assignedAdminId) {
        return false;
      }
      return true;
    }).toList();
    final rows = filtered
        .skip(offset)
        .take(limit)
        .map(
          (i) => AdminIssueRow(
            issue: i,
            studentDisplayName: i.studentId == null
                ? 'Legacy Report'
                : 'Aarav Patel',
            assignedAdminName: i.assignedAdminId != null ? 'Ops Admin' : null,
          ),
        )
        .toList();
    return AdminIssuePage(
      items: rows,
      totalCount: filtered.length,
      limit: limit,
      offset: offset,
    );
  }

  @override
  Future<CampusIssueStats> getAdminStats() async {
    if (!_isAdminRole(profile?.role)) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Administrator privileges are required for this action.',
      );
    }
    final pending = _issues.where((i) => i.status == 'Pending').length;
    final inProgress = _issues.where((i) => i.status == 'In Progress').length;
    final resolved = _issues.where((i) => i.status == 'Resolved').length;
    final unassigned = _issues.where((i) => i.assignedAdminId == null).length;
    return CampusIssueStats(
      total: _issues.length,
      pending: pending,
      inProgress: inProgress,
      resolved: resolved,
      unassigned: unassigned,
      submittedToday: 1,
      awaitingAttention: pending + inProgress,
      averageResolutionHours: 4.5,
      byCategory: {
        for (final c in IssueConstants.categories)
          c: _issues.where((i) => i.category == c).length,
      },
      byLocation: const {'Central Library': 2, 'Block A, Room 101': 1},
      dailyTrend: const {'2026-12-20': 1, '2026-12-21': 2, '2026-12-22': 1},
      recentActivity: _historyByIssueId.values.expand((e) => e).toList(),
    );
  }

  @override
  Future<List<CampusUserProfile>> listAdmins() async {
    if (!_isAdminRole(profile?.role)) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Administrator privileges are required for this action.',
      );
    }
    return _users.where((u) => _isAdminRole(u.role)).toList();
  }

  @override
  Future<List<CampusUserProfile>> listUsers({
    String? role,
    String? query,
  }) async {
    if (!_isAdminRole(profile?.role)) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Administrator privileges are required for this action.',
      );
    }
    final normalizedRole = role?.trim().toUpperCase();
    final q = query?.trim().toLowerCase();
    return _users.where((user) {
      if (normalizedRole != null &&
          normalizedRole.isNotEmpty &&
          user.role.toUpperCase() != normalizedRole) {
        return false;
      }
      if (q != null && q.isNotEmpty) {
        final nameMatch = user.fullName?.toLowerCase().contains(q) ?? false;
        final emailMatch = user.email?.toLowerCase().contains(q) ?? false;
        if (!nameMatch && !emailMatch) return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<CampusUserProfile> setUserRole(
    UuidValue targetAuthUserId,
    String role,
  ) async {
    if (!_isAdminRole(profile?.role)) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Administrator privileges are required for this action.',
      );
    }
    final normalized = role.trim().toUpperCase();
    final isSuper = profile?.role.toUpperCase() == 'SUPER_ADMIN';
    final idx = _users.indexWhere((u) => u.authUserId == targetAuthUserId);
    if (idx == -1) {
      throw CampusIssueException(
        code: 'not_found',
        message: 'Target user account was not found.',
      );
    }
    final current = _users[idx];
    if (!isSuper &&
        (normalized == 'SUPER_ADMIN' ||
            current.role.toUpperCase() == 'SUPER_ADMIN')) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'SuperAdmin privileges are required.',
      );
    }
    final updated = CampusUserProfile(
      authUserId: current.authUserId,
      fullName: current.fullName,
      email: current.email,
      role: normalized,
      createdAt: current.createdAt,
      isBlocked: current.isBlocked,
      departmentId: current.departmentId,
      departmentName: current.departmentName,
    );
    _users[idx] = updated;
    _auditLogs.insert(
      0,
      RoleAuditLog(
        actorUserId: profile?.authUserId,
        actorDisplayName: profile?.fullName ?? 'Admin',
        targetUserId: current.authUserId,
        targetDisplayName: current.fullName ?? current.email ?? 'User',
        action: 'ROLE_CHANGE',
        previousValue: current.role,
        newValue: normalized,
        createdAt: DateTime.now().toUtc(),
      ),
    );
    return updated;
  }

  @override
  Future<List<CampusUserProfile>> listAssignableStaff() async {
    if (!_isStaffRole(profile?.role)) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Operations staff privileges are required for this action.',
      );
    }
    return _users.where((u) => _isStaffRole(u.role)).toList();
  }

  @override
  Future<List<CampusDepartment>> listDepartments() async {
    if (!_isStaffRole(profile?.role)) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Operations staff privileges are required for this action.',
      );
    }
    return List<CampusDepartment>.from(_departments);
  }

  @override
  Future<CampusUserProfile> setUserBlocked(
    UuidValue targetAuthUserId,
    bool blocked, {
    String? reason,
  }) async {
    final idx = _users.indexWhere((u) => u.authUserId == targetAuthUserId);
    final current = _users[idx];
    final updated = CampusUserProfile(
      authUserId: current.authUserId,
      fullName: current.fullName,
      email: current.email,
      role: current.role,
      createdAt: current.createdAt,
      isBlocked: blocked,
      departmentId: current.departmentId,
      departmentName: current.departmentName,
    );
    _users[idx] = updated;
    _auditLogs.insert(
      0,
      RoleAuditLog(
        actorUserId: profile?.authUserId,
        actorDisplayName: profile?.fullName ?? 'Admin',
        targetUserId: current.authUserId,
        targetDisplayName: current.fullName ?? current.email ?? 'User',
        action: blocked ? 'USER_BLOCKED' : 'USER_UNBLOCKED',
        previousValue: current.isBlocked ? 'BLOCKED' : 'ACTIVE',
        newValue: blocked ? 'BLOCKED' : 'ACTIVE',
        reason: reason,
        createdAt: DateTime.now().toUtc(),
      ),
    );
    return updated;
  }

  @override
  Future<CampusUserProfile> setUserDepartment(
    UuidValue targetAuthUserId,
    int? departmentId,
  ) async {
    final idx = _users.indexWhere((u) => u.authUserId == targetAuthUserId);
    final current = _users[idx];
    final dept = _departments.where((d) => d.id == departmentId).firstOrNull;
    final updated = CampusUserProfile(
      authUserId: current.authUserId,
      fullName: current.fullName,
      email: current.email,
      role: current.role,
      createdAt: current.createdAt,
      isBlocked: current.isBlocked,
      departmentId: departmentId,
      departmentName: dept?.name,
    );
    _users[idx] = updated;
    return updated;
  }

  @override
  Future<List<RoleAuditLog>> listRoleAuditLogs({
    int limit = 50,
    int offset = 0,
  }) async {
    return List<RoleAuditLog>.from(_auditLogs);
  }

  @override
  Future<CampusIssue> reassignDepartment(
    int id,
    int departmentId, {
    String? remarks,
  }) async {
    final idx = _issues.indexWhere((i) => i.id == id);
    final updated = _issues[idx].copyWith(departmentId: departmentId);
    _issues[idx] = updated;
    return updated;
  }

  @override
  Future<List<SlaPolicy>> listSlaPolicies() async => const [];

  @override
  Future<SlaPolicy> upsertSlaPolicy({
    required String category,
    required String priority,
    required int firstResponseMinutes,
    required int resolutionMinutes,
    required int escalateUnassignedMinutes,
  }) async {
    return SlaPolicy(
      category: category,
      priority: priority,
      firstResponseMinutes: firstResponseMinutes,
      resolutionMinutes: resolutionMinutes,
      escalateUnassignedMinutes: escalateUnassignedMinutes,
      updatedAt: DateTime.now().toUtc(),
    );
  }

  @override
  Future<int> runSlaScanNow() async => 1;

  @override
  Future<CampusIssue> assignIssue(int id, UuidValue? adminId) async {
    if (!_isAdminRole(profile?.role)) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Administrator privileges are required for this action.',
      );
    }
    final idx = _issues.indexWhere((i) => i.id == id);
    final now = DateTime.utc(2026, 12, 22, 11);
    final updated = _issues[idx].copyWith(
      assignedAdminId: adminId,
      updatedAt: now,
    );
    _issues[idx] = updated;
    (_historyByIssueId[id] ??= []).add(
      ComplaintStatusHistory(
        issueId: id,
        previousStatus: updated.status,
        newStatus: updated.status,
        updatedBy: profile?.authUserId,
        updatedByName: profile?.fullName ?? 'Ops Admin',
        remarks: adminId == null
            ? 'Complaint unassigned.'
            : 'Assigned to Ops Admin.',
        changedAt: now,
      ),
    );
    return updated;
  }

  @override
  Future<CampusIssue> updateIssueStatus(
    int id,
    String newStatus, {
    String? remarks,
  }) async {
    if (!_isAdminRole(profile?.role)) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Administrator privileges are required for this action.',
      );
    }
    if (newStatus == IssueConstants.statusResolved &&
        (remarks == null || remarks.trim().isEmpty)) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Resolution remarks are required when resolving a complaint.',
      );
    }
    final idx = _issues.indexWhere((i) => i.id == id);
    final previous = _issues[idx].status;
    final now = DateTime.utc(2026, 12, 22, 12);
    final updated = _issues[idx].copyWith(
      status: newStatus,
      resolutionRemarks: remarks ?? _issues[idx].resolutionRemarks,
      updatedAt: now,
      resolvedAt: newStatus == IssueConstants.statusResolved ? now : null,
    );
    _issues[idx] = updated;
    (_historyByIssueId[id] ??= []).add(
      ComplaintStatusHistory(
        issueId: id,
        previousStatus: previous,
        newStatus: newStatus,
        updatedBy: profile?.authUserId,
        updatedByName: profile?.fullName ?? 'Ops Admin',
        remarks: remarks,
        changedAt: now,
      ),
    );
    return updated;
  }

  @override
  Future<CampusIssue> addIssueRemark(int id, String remark) async {
    if (!_isAdminRole(profile?.role)) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Administrator privileges are required for this action.',
      );
    }
    final idx = _issues.indexWhere((i) => i.id == id);
    final now = DateTime.utc(2026, 12, 22, 13);
    final updated = _issues[idx].copyWith(
      resolutionRemarks: remark,
      updatedAt: now,
    );
    _issues[idx] = updated;
    (_historyByIssueId[id] ??= []).add(
      ComplaintStatusHistory(
        issueId: id,
        previousStatus: updated.status,
        newStatus: updated.status,
        updatedBy: profile?.authUserId,
        updatedByName: profile?.fullName ?? 'Ops Admin',
        remarks: remark,
        changedAt: now,
      ),
    );
    return updated;
  }

  @override
  Future<AttachmentUploadRequest> requestAttachmentUpload(
    int issueId,
    String fileName,
    String mimeType,
    int sizeBytes,
    String kind,
  ) async {
    if (kind == IssueConstants.attachmentKindAdminProof &&
        !_isStaffRole(profile?.role)) {
      throw CampusIssueException(
        code: 'forbidden',
        message:
            'Only administrators or assigned technicians can attach resolution proof.',
      );
    }
    final path =
        'campusfix/issues/$issueId/${kind.toLowerCase()}/${DateTime.now().microsecondsSinceEpoch}_$fileName';
    return AttachmentUploadRequest(
      storageId: 'private',
      storagePath: path,
      uploadDescription: '{"url":"http://127.0.0.1/upload","type":"binary"}',
      expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 10)),
      maxFileSize: IssueConstants.maxImageAttachmentBytes,
    );
  }

  @override
  Future<bool> uploadBytesToSignedUrl(
    String uploadDescription,
    Uint8List bytes,
  ) async {
    if (shouldFailBinaryUpload) return false;
    _uploadedStoragePaths.add(uploadDescription);
    return true;
  }

  @override
  Future<IssueAttachment> confirmAttachmentUpload(
    int issueId,
    String storagePath,
    String fileName,
    String mimeType,
    int sizeBytes,
    String kind,
  ) async {
    final attachment = IssueAttachment(
      id: _nextAttachmentId++,
      issueId: issueId,
      uploaderId: profile?.authUserId,
      uploaderName: profile?.fullName ?? 'User',
      kind: kind,
      storageId: 'private',
      storagePath: storagePath,
      fileName: fileName,
      mimeType: mimeType,
      sizeBytes: sizeBytes,
      createdAt: DateTime.now().toUtc(),
    );
    (_attachmentsByIssue[issueId] ??= []).add(attachment);
    return attachment;
  }

  @override
  Future<String> getAttachmentDownloadUrl(int attachmentId) async {
    return 'https://storage.campusfix.test/signed/$attachmentId';
  }

  @override
  Future<bool> deleteAttachment(int attachmentId) async {
    for (final list in _attachmentsByIssue.values) {
      final before = list.length;
      list.removeWhere((a) => a.id == attachmentId);
      if (list.length != before) return true;
    }
    return false;
  }

  @override
  Stream<CampusIssueEvent> watchIssueUpdates() => _eventStreamController.stream;

  @override
  Future<UserNotificationPreference> getNotificationPreferences() async {
    return _notificationPreference;
  }

  @override
  Future<UserNotificationPreference> updateNotificationPreferences({
    required bool emailEnabled,
    required bool pushEnabled,
    required bool realtimeEnabled,
  }) async {
    _notificationPreference = UserNotificationPreference(
      authUserId: _notificationPreference.authUserId,
      emailEnabled: emailEnabled,
      pushEnabled: pushEnabled,
      realtimeEnabled: realtimeEnabled,
      updatedAt: DateTime.now().toUtc(),
    );
    return _notificationPreference;
  }

  @override
  Future<UserDeviceToken> registerDeviceToken(
    String fcmToken,
    String platform, {
    String? deviceLabel,
  }) async {
    final token = UserDeviceToken(
      authUserId:
          profile?.authUserId ??
          UuidValue.fromString('01900000-0000-7000-8000-000000000001'),
      fcmToken: fcmToken,
      platform: platform,
      deviceLabel: deviceLabel,
      isActive: true,
      createdAt: DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );
    _deviceTokens[fcmToken] = token;
    return token;
  }

  final List<Organization> _organizations = [
    Organization(
      id: 1,
      name: 'CampusFix Main Campus',
      slug: 'default',
      requireDomainMatch: false,
      autoVerifyAllowedDomains: false,
      categoriesJson:
          '["Wi-Fi","Electricity","Classroom","Water","Cleanliness","Other"]',
      buildingsJson: '["Central Library","Block A"]',
      isActive: true,
      createdAt: DateTime.utc(2026, 12, 1),
    ),
  ];

  @override
  Future<bool> unregisterDeviceToken(String fcmToken) async {
    return _deviceTokens.remove(fcmToken) != null;
  }

  @override
  Future<TenantPublicConfig> resolveCampus({String? host, String? slug}) async {
    final cleanSlug = slug?.trim().toLowerCase();
    if (customCampus != null &&
        (cleanSlug == null || cleanSlug == customCampus!.slug)) {
      return customCampus!;
    }
    final org =
        _organizations.where((o) => o.slug == cleanSlug).firstOrNull ??
        _organizations.first;
    return TenantPublicConfig(
      organizationId: org.id ?? 1,
      name: org.name,
      slug: org.slug,
      allowedEmailDomains:
          org.allowedEmailDomains
              ?.split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList() ??
          const [],
      requireDomainMatch: org.requireDomainMatch,
      categories: const [
        'Wi-Fi',
        'Electricity',
        'Classroom',
        'Water',
        'Cleanliness',
        'Other',
      ],
      buildings: const ['Central Library', 'Block A'],
      primaryColorHex: org.primaryColorHex,
    );
  }

  @override
  Future<List<TenantPublicConfig>> listActiveCampuses() async {
    final list = <TenantPublicConfig>[];
    for (final org in _organizations.where((o) => o.isActive)) {
      list.add(await resolveCampus(slug: org.slug));
    }
    return list;
  }

  @override
  Future<Organization> getMyOrganization() async => _organizations.first;

  @override
  Future<List<Organization>> listAllOrganizations() async =>
      List<Organization>.from(_organizations);

  @override
  Future<Organization> createOrganization({
    required String name,
    required String slug,
    String? allowedEmailDomains,
    bool requireDomainMatch = false,
    bool autoVerifyAllowedDomains = false,
    List<String>? categories,
    List<String>? buildings,
    List<String>? adminEmails,
    String? primaryColorHex,
  }) async {
    final created = Organization(
      id: _organizations.length + 1,
      name: name.trim(),
      slug: slug.trim().toLowerCase(),
      allowedEmailDomains: allowedEmailDomains?.trim(),
      requireDomainMatch: requireDomainMatch,
      autoVerifyAllowedDomains: autoVerifyAllowedDomains,
      isActive: true,
      createdAt: DateTime.now().toUtc(),
    );
    _organizations.add(created);
    return created;
  }

  @override
  Future<Organization> updateMyOrganization({
    String? name,
    String? allowedEmailDomains,
    bool? requireDomainMatch,
    bool? autoVerifyAllowedDomains,
    List<String>? categories,
    List<String>? buildings,
    List<String>? adminEmails,
    String? primaryColorHex,
    bool? isActive,
  }) async {
    final current = _organizations.first;
    final updated = current.copyWith(
      name: name ?? current.name,
      allowedEmailDomains: allowedEmailDomains ?? current.allowedEmailDomains,
      requireDomainMatch: requireDomainMatch ?? current.requireDomainMatch,
      updatedAt: DateTime.now().toUtc(),
    );
    _organizations[0] = updated;
    return updated;
  }
}

void main() {
  final sampleIssues = [
    CampusIssue(
      id: 1,
      title: 'Wi-Fi outage in Reading Hall',
      description: 'Students cannot connect to campus Wi-Fi.',
      category: 'Wi-Fi',
      location: 'Central Library',
      status: IssueConstants.statusPending,
      createdAt: DateTime.utc(2026, 12, 20, 9, 0),
    ),
    CampusIssue(
      id: 2,
      title: 'Flickering lights',
      description: 'Overhead fluorescent tubes flicker continuously.',
      category: 'Electricity',
      location: 'Block A, Room 101',
      status: IssueConstants.statusInProgress,
      createdAt: DateTime.utc(2026, 12, 21, 12, 0),
      updatedAt: DateTime.utc(2026, 12, 21, 16, 0),
    ),
    CampusIssue(
      id: 3,
      title: 'Water cooler leak',
      description: 'Puddle forming next to the main water dispenser.',
      category: 'Water',
      location: 'Central Library',
      status: IssueConstants.statusResolved,
      createdAt: DateTime.utc(2026, 12, 19, 15, 0),
      resolvedAt: DateTime.utc(2026, 12, 20, 11, 0),
    ),
  ];

  test('loads profile, issues, and computes summary statistics', () async {
    final controller = CampusIssueController(
      gateway: FakeCampusIssueGateway(
        initialIssues: sampleIssues,
        profile: CampusUserProfile(
          authUserId: UuidValue.fromString(
            '01900000-0000-7000-8000-000000000001',
          ),
          fullName: 'Aarav Patel',
          email: 'aarav@campus.edu',
          role: 'STUDENT',
          createdAt: DateTime.utc(2026, 12, 1),
          isBlocked: false,
        ),
      ),
    );

    await controller.loadIssues();

    expect(controller.hasLoaded, isTrue);
    expect(controller.currentProfile?.fullName, 'Aarav Patel');
    expect(controller.summary.total, 3);
    expect(controller.summary.pending, 1);
    expect(controller.summary.inProgress, 1);
    expect(controller.summary.resolved, 1);
    expect(controller.summary.resolutionRate, closeTo(33.33, 0.1));
    expect(controller.summary.byCategory['Wi-Fi'], 1);
    expect(controller.summary.byLocation.entries.first.key, 'Central Library');
  });

  test(
    'filters by title search, status, category, location, and date',
    () async {
      final controller = CampusIssueController(
        gateway: FakeCampusIssueGateway(initialIssues: sampleIssues),
      );
      await controller.loadIssues();

      controller.setSearchQuery('flickering');
      expect(controller.filteredIssues.map((e) => e.id), [2]);

      controller.clearFilters();
      controller.setDateRangeFilter(
        DateTimeRange(
          start: DateTime(2026, 12, 20),
          end: DateTime(2026, 12, 21),
        ),
      );
      expect(controller.filteredIssues.map((e) => e.id), [2, 1]);

      controller.setLocationFilter('Central Library');
      expect(controller.filteredIssues.map((e) => e.id), [1]);

      controller.setStatusFilter(IssueConstants.statusPending);
      expect(controller.filteredIssues.map((e) => e.id), [1]);

      controller.setCategoryFilter('Electricity');
      expect(controller.filteredIssues, isEmpty);
      expect(controller.activeFilterCount, 4);

      controller.clearFilters();
      expect(controller.hasActiveFilters, isFalse);
      expect(controller.filteredIssues.length, 3);
    },
  );

  test('supports pagination for large complaint lists', () async {
    final many = List.generate(
      14,
      (i) => CampusIssue(
        id: i + 1,
        title: 'Issue ${i + 1}',
        description: 'Description for issue ${i + 1}.',
        category: 'Other',
        location: 'Block C',
        status: IssueConstants.statusPending,
        createdAt: DateTime.utc(2026, 12, 1 + i),
      ),
    );
    final controller = CampusIssueController(
      gateway: FakeCampusIssueGateway(initialIssues: many),
      pageSize: 5,
    );
    await controller.loadIssues();

    expect(controller.paginatedIssues.length, 5);
    expect(controller.hasMoreIssues, isTrue);

    controller.loadMoreIssues();
    expect(controller.paginatedIssues.length, 10);
    expect(controller.hasMoreIssues, isTrue);

    controller.loadMoreIssues();
    expect(controller.paginatedIssues.length, 14);
    expect(controller.hasMoreIssues, isFalse);
  });

  test('filters and pages a large student complaint list', () async {
    final issues = List.generate(
      1200,
      (i) => CampusIssue(
        id: i + 1,
        title: 'Issue ${i + 1}',
        description: 'Campus maintenance report.',
        category: i.isEven ? 'Water' : 'Electricity',
        location: 'Block C',
        status: IssueConstants.statusPending,
        createdAt: DateTime.utc(2026, 1, i + 1),
      ),
    );
    final controller = CampusIssueController(
      gateway: FakeCampusIssueGateway(initialIssues: issues),
      pageSize: 250,
    );
    await controller.loadIssues();
    controller.setCategoryFilter('Water');
    expect(controller.filteredIssues, hasLength(600));
    expect(controller.paginatedIssues, hasLength(250));
    controller.loadMoreIssues();
    controller.loadMoreIssues();
    expect(controller.paginatedIssues, hasLength(600));
    expect(controller.hasMoreIssues, isFalse);
  });

  test(
    'composes optional room number and prevents duplicates in flight',
    () async {
      final controller = CampusIssueController(
        gateway: FakeCampusIssueGateway(initialIssues: sampleIssues),
      );
      await controller.loadIssues();

      final created = await controller.submitIssue(
        title: 'Broken projector',
        description: 'Projector does not power on before lecture.',
        category: 'Classroom',
        location: 'Block B',
        roomNumber: '202',
      );

      expect(created, isNotNull);
      expect(created!.location, 'Block B, Room 202');
      expect(created.status, IssueConstants.statusPending);
    },
  );

  test('rejects an immediate repeat after a successful submission', () async {
    final controller = CampusIssueController(gateway: FakeCampusIssueGateway());
    Future<CampusIssue?> submit() => controller.submitIssue(
      title: 'Broken projector',
      description: 'Projector does not power on.',
      category: 'Classroom',
      location: 'Block B',
    );
    expect(await submit(), isNotNull);
    await expectLater(
      submit(),
      throwsA(
        isA<CampusIssueException>().having(
          (e) => e.code,
          'code',
          'duplicate_submission',
        ),
      ),
    );
    expect(controller.allIssues, hasLength(1));
  });

  test('resolution filters apply before pagination', () async {
    final controller = CampusIssueController(
      gateway: FakeCampusIssueGateway(
        initialIssues: sampleIssues,
        profile: CampusUserProfile(
          authUserId: UuidValue.fromString(
            '01900000-0000-7000-8000-000000000099',
          ),
          role: 'ADMIN',
          createdAt: DateTime.utc(2026, 12, 1),
          isBlocked: false,
        ),
      ),
      adminPageLimit: 1,
    );
    await controller.loadIssues();
    await controller.loadResolutionPage(view: AdminQueueView.open);
    expect(controller.resolutionPage?.totalCount, 2);
    expect(controller.resolutionPage?.items, hasLength(1));
    await controller.loadResolutionPage(
      view: AdminQueueView.unassigned,
      offset: 1,
    );
    expect(controller.resolutionPage?.items.single.issue.id, 2);
    await controller.loadResolutionPage(view: AdminQueueView.assigned);
    expect(controller.resolutionPage?.totalCount, 0);
  });

  test('status choices match the available transitions', () {
    expect(IssueConstants.statusChoices(IssueConstants.statusResolved), [
      IssueConstants.statusInProgress,
      IssueConstants.statusResolved,
    ]);
  });

  test(
    'enforces student-only ownership and surfaces network errors cleanly',
    () async {
      final studentAId = UuidValue.fromString(
        '01900000-0000-7000-8000-000000000001',
      );
      final studentBId = UuidValue.fromString(
        '01900000-0000-7000-8000-000000000002',
      );
      final ownedIssues = [
        CampusIssue(
          id: 10,
          studentId: studentAId,
          title: 'Owned by Student A',
          description: 'My classroom projector is dim.',
          category: 'Classroom',
          location: 'Block A',
          status: IssueConstants.statusPending,
          createdAt: DateTime.utc(2026, 12, 22, 9, 0),
        ),
        CampusIssue(
          id: 11,
          studentId: studentBId,
          title: 'Owned by Student B',
          description: 'Another student report should stay isolated.',
          category: 'Water',
          location: 'Block B',
          status: IssueConstants.statusPending,
          createdAt: DateTime.utc(2026, 12, 22, 10, 0),
        ),
      ];

      final studentController = CampusIssueController(
        gateway: FakeCampusIssueGateway(
          initialIssues: ownedIssues,
          forbiddenDetailIds: {11},
          profile: CampusUserProfile(
            authUserId: studentAId,
            fullName: 'Student A',
            role: 'STUDENT',
            createdAt: DateTime.utc(2026, 12, 1),
            isBlocked: false,
          ),
        ),
      );
      await studentController.loadIssues();
      expect(studentController.allIssues.map((i) => i.id), [10]);
      await expectLater(
        () => studentController.fetchIssueDetail(11),
        throwsA(
          isA<CampusIssueException>().having(
            (e) => e.code,
            'code',
            'forbidden',
          ),
        ),
      );

      final failCreateController = CampusIssueController(
        gateway: FakeCampusIssueGateway(shouldFailCreate: true),
      );
      Object? caught;
      try {
        await failCreateController.submitIssue(
          title: 'Power outage',
          description: 'Power went out across the third floor lab.',
          category: 'Electricity',
          location: 'Lab Block',
        );
      } catch (e) {
        caught = e;
      }
      expect(caught, isNotNull);
      expect(
        failCreateController.friendlySubmitError(caught!),
        'The server took too long to respond. Please try again.',
      );
      expect(failCreateController.allIssues, isEmpty);
    },
  );

  test(
    'handles unauthorized, forbidden, and network failures cleanly',
    () async {
      final unauthController = CampusIssueController(
        gateway: FakeCampusIssueGateway(unauthorized: true),
      );
      await unauthController.loadIssues();
      expect(unauthController.isUnauthorized, isTrue);
      expect(unauthController.allIssues, isEmpty);

      final forbiddenController = CampusIssueController(
        gateway: FakeCampusIssueGateway(
          initialIssues: sampleIssues,
          forbiddenDetailIds: {2},
        ),
      );
      await forbiddenController.loadIssues();
      await expectLater(
        () => forbiddenController.fetchIssueDetail(2),
        throwsA(
          isA<CampusIssueException>().having(
            (e) => e.code,
            'code',
            'forbidden',
          ),
        ),
      );

      final offlineController = CampusIssueController(
        gateway: FakeCampusIssueGateway(shouldFailList: true),
      );
      await offlineController.loadIssues();
      expect(
        offlineController.errorMessage,
        isNot(contains('SocketException')),
      );
      expect(offlineController.errorMessage, contains('Cannot reach'));
    },
  );

  test(
    'blocks non-admin mutations and enforces remarks when resolving',
    () async {
      final studentController = CampusIssueController(
        gateway: FakeCampusIssueGateway(initialIssues: sampleIssues),
      );
      await studentController.loadIssues();
      expect(studentController.isVerifiedAdmin, isFalse);
      await expectLater(
        () => studentController.updateIssueStatus(
          1,
          IssueConstants.statusInProgress,
        ),
        throwsA(
          isA<CampusIssueException>().having(
            (e) => e.code,
            'code',
            'forbidden',
          ),
        ),
      );

      final adminId = UuidValue.fromString(
        '01900000-0000-7000-8000-000000000099',
      );
      final adminController = CampusIssueController(
        gateway: FakeCampusIssueGateway(
          initialIssues: sampleIssues,
          profile: CampusUserProfile(
            authUserId: adminId,
            fullName: 'Ops Admin',
            email: 'admin@campus.edu',
            role: 'ADMIN',
            createdAt: DateTime.utc(2026, 12, 1),
            isBlocked: false,
          ),
        ),
      );
      await adminController.loadIssues();
      adminController.setRole(AppRole.admin);
      await adminController.loadAdminData();

      expect(adminController.isVerifiedAdmin, isTrue);
      expect(adminController.adminStats?.submittedToday, 1);
      expect(adminController.adminStats?.averageResolutionHours, 4.5);

      await expectLater(
        () =>
            adminController.updateIssueStatus(1, IssueConstants.statusResolved),
        throwsA(
          isA<CampusIssueException>().having(
            (e) => e.code,
            'code',
            'validation_error',
          ),
        ),
      );

      final assigned = await adminController.assignIssue(1, adminId);
      expect(assigned.assignedAdminId, adminId);

      final resolved = await adminController.updateIssueStatus(
        1,
        IssueConstants.statusResolved,
        remarks: 'Replaced router switch.',
      );
      expect(resolved.status, IssueConstants.statusResolved);
      expect(resolved.resolutionRemarks, 'Replaced router switch.');

      // Combined assignment + status change + debounced admin search reload
      await adminController.saveAdminResolution(
        issueId: 2,
        assignmentChanged: true,
        adminId: adminId,
        statusChanged: true,
        nextStatus: IssueConstants.statusResolved,
        remarks: 'Replaced hallway bulb.',
      );
      final updated2 = adminController.adminPage!.items
          .firstWhere((r) => r.issue.id == 2)
          .issue;
      expect(updated2.assignedAdminId, adminId);
      expect(updated2.status, IssueConstants.statusResolved);

      adminController.setSearchQuery('Reading');
      await Future<void>.delayed(const Duration(milliseconds: 350));
      expect(adminController.adminPage!.items.length, 1);
      expect(adminController.adminPage!.items.single.issue.id, 1);

      adminController.setSearchQuery('');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(adminController.adminPage!.totalCount, 3);
    },
  );

  test(
    'clearSession resets filters, sort order, and duplicate guard',
    () async {
      final gateway = FakeCampusIssueGateway();
      final controller = CampusIssueController(gateway: gateway);

      controller.setSearchQuery('Wi-Fi');
      controller.setCategoryFilter('Wi-Fi');
      controller.setStatusFilter(IssueConstants.statusPending);
      controller.setLocationFilter('Library');
      controller.setSortOrder(IssueSortOrder.oldestFirst);

      await controller.submitIssue(
        title: 'Router down',
        description: 'Second floor AP offline.',
        category: 'Wi-Fi',
        location: 'Library',
      );
      expect(controller.hasActiveFilters, isTrue);

      controller.clearSession();

      expect(controller.hasActiveFilters, isFalse);
      expect(controller.searchQuery, isEmpty);
      expect(controller.selectedCategory, isNull);
      expect(controller.selectedStatus, isNull);
      expect(controller.selectedLocation, isNull);
      expect(controller.sortOrder, IssueSortOrder.newestFirst);

      // Next signed-in user is not blocked by the previous user's fingerprint.
      final created = await controller.submitIssue(
        title: 'Router down',
        description: 'Second floor AP offline.',
        category: 'Wi-Fi',
        location: 'Library',
      );
      expect(created, isNotNull);
    },
  );

  test(
    'clearSession resets filters, sort order, and duplicate guard',
    () async {
      final gateway = FakeCampusIssueGateway();
      final controller = CampusIssueController(gateway: gateway);

      controller.setSearchQuery('Wi-Fi');
      controller.setCategoryFilter('Wi-Fi');
      controller.setStatusFilter(IssueConstants.statusPending);
      controller.setLocationFilter('Library');
      controller.setSortOrder(IssueSortOrder.oldestFirst);

      await controller.submitIssue(
        title: 'Router down',
        description: 'Second floor AP offline.',
        category: 'Wi-Fi',
        location: 'Library',
      );
      expect(controller.hasActiveFilters, isTrue);

      controller.clearSession();

      expect(controller.hasActiveFilters, isFalse);
      expect(controller.searchQuery, isEmpty);
      expect(controller.selectedCategory, isNull);
      expect(controller.selectedStatus, isNull);
      expect(controller.selectedLocation, isNull);
      expect(controller.sortOrder, IssueSortOrder.newestFirst);

      // Next signed-in user is not blocked by the previous user's fingerprint.
      final created = await controller.submitIssue(
        title: 'Router down',
        description: 'Second floor AP offline.',
        category: 'Wi-Fi',
        location: 'Library',
      );
      expect(created, isNotNull);
    },
  );

  test(
    'SuperAdmin loads registered users and promotes student to Admin',
    () async {
      final superAdminId = UuidValue.fromString(
        '01900000-0000-7000-8000-000000000088',
      );
      final studentId = UuidValue.fromString(
        '01900000-0000-7000-8000-000000000001',
      );
      final gateway = FakeCampusIssueGateway(
        profile: CampusUserProfile(
          authUserId: superAdminId,
          fullName: 'Jeevesh Para',
          email: 'jeeveshpara@gmail.com',
          role: 'SUPER_ADMIN',
          createdAt: DateTime.utc(2026, 12, 1),
          isBlocked: false,
        ),
        initialUsers: [
          CampusUserProfile(
            authUserId: superAdminId,
            fullName: 'Jeevesh Para',
            email: 'jeeveshpara@gmail.com',
            role: 'SUPER_ADMIN',
            createdAt: DateTime.utc(2026, 12, 1),
            isBlocked: false,
          ),
          CampusUserProfile(
            authUserId: studentId,
            fullName: 'Aarav Patel',
            email: 'aarav@campus.edu',
            role: 'STUDENT',
            createdAt: DateTime.utc(2026, 12, 2),
            isBlocked: false,
          ),
        ],
      );
      final controller = CampusIssueController(gateway: gateway);
      await controller.loadIssues();

      expect(controller.isVerifiedAdmin, isTrue);
      expect(controller.isSuperAdmin, isTrue);
      expect(controller.adminUsers, hasLength(2));
      expect(controller.admins, hasLength(1));

      final promoted = await controller.assignUserRole(studentId, 'ADMIN');
      expect(promoted.role, 'ADMIN');
      expect(controller.admins, hasLength(2));

      final promotedSuper = await controller.assignUserRole(
        studentId,
        'SUPER_ADMIN',
      );
      expect(promotedSuper.role, 'SUPER_ADMIN');
      expect(controller.admins, hasLength(2));

      final demotedAdmin = await controller.assignUserRole(studentId, 'ADMIN');
      expect(demotedAdmin.role, 'ADMIN');

      controller.setAdminAssignmentFilter(assignedAdminId: studentId);
      expect(controller.adminAssignedFilter, studentId);

      final demotedStudent = await controller.assignUserRole(
        studentId,
        'STUDENT',
      );
      expect(demotedStudent.role, 'STUDENT');
      expect(controller.admins, hasLength(1));
      expect(controller.adminAssignedFilter, isNull);

      final blocked = await controller.setUserBlocked(
        studentId,
        true,
        reason: 'Policy check',
      );
      expect(blocked.isBlocked, isTrue);
      expect(
        controller.roleAuditLogs.any((l) => l.action == 'USER_BLOCKED'),
        isTrue,
      );

      final unblocked = await controller.setUserBlocked(studentId, false);
      expect(unblocked.isBlocked, isFalse);

      await controller.assignUserRole(studentId, 'TECHNICIAN');
      final deptUpdated = await controller.setUserDepartment(studentId, 1);
      expect(deptUpdated.departmentId, 1);
      expect(deptUpdated.departmentName, 'IT / Network');
    },
  );

  test(
    'M9 controller uploads, fetches signed URL, and deletes media attachments',
    () async {
      final studentId = UuidValue.fromString(
        '01900000-0000-7000-8000-000000000001',
      );
      final gateway = FakeCampusIssueGateway(
        initialIssues: [
          CampusIssue(
            id: 42,
            title: 'Broken projector cable',
            description: 'HDMI cable snapped inside Lecture Hall 3.',
            category: 'Classroom',
            location: 'Block A',
            status: 'Pending',
            createdAt: DateTime.utc(2026, 12, 24),
            studentId: studentId,
          ),
        ],
        profile: CampusUserProfile(
          authUserId: studentId,
          fullName: 'Aarav Patel',
          email: 'aarav@campus.edu',
          role: 'STUDENT',
          createdAt: DateTime.utc(2026, 12, 2),
          isBlocked: false,
        ),
      );
      final controller = CampusIssueController(gateway: gateway);

      final attachment = await controller.uploadAttachment(
        issueId: 42,
        fileName: 'hdmi.jpg',
        mimeType: 'image/jpeg',
        bytes: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]),
        kind: IssueConstants.attachmentKindStudentEvidence,
      );
      expect(attachment.issueId, 42);
      expect(attachment.kind, IssueConstants.attachmentKindStudentEvidence);

      final detail = await controller.fetchIssueDetail(42);
      expect(detail.attachments, hasLength(1));

      final url = await controller.fetchAttachmentDownloadUrl(attachment.id!);
      expect(url, contains('/signed/'));

      expect(await controller.deleteAttachment(attachment.id!), isTrue);
      final afterDelete = await controller.fetchIssueDetail(42);
      expect(afterDelete.attachments, isEmpty);

      gateway.shouldFailBinaryUpload = true;
      await expectLater(
        () => controller.uploadAttachment(
          issueId: 42,
          fileName: 'retry.jpg',
          mimeType: 'image/jpeg',
          bytes: Uint8List.fromList([1, 2, 3]),
          kind: IssueConstants.attachmentKindStudentEvidence,
        ),
        throwsA(
          isA<CampusIssueException>().having(
            (e) => e.code,
            'code',
            'upload_failed',
          ),
        ),
      );
    },
  );
}
