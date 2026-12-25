import 'dart:typed_data';

import 'package:campusfix_client/campusfix_client.dart';

import '../client.dart';

/// Abstraction over Serverpod RPC calls so UI state logic is testable without
/// modifying generated client code or requiring a live server in tests.
abstract interface class CampusIssueGateway {
  Future<List<CampusIssue>> listIssues();

  Future<List<CampusIssue>> listMyIssues({
    String? status,
    String? category,
    String? location,
    String? query,
  });

  Future<CampusIssue> createIssue({
    required String title,
    required String description,
    required String category,
    required String location,
    String? priority,
  });

  Future<List<SimilarIssueHint>> findSimilarIssues(
    String title,
    String location,
  );

  Future<CampusIssue> toggleUpvote(int issueId);

  Future<CampusIssue> submitSatisfactionRating(
    int issueId,
    int rating, {
    String? comment,
  });

  Future<CampusIssue> reopenIssue(int issueId, String reason);

  Future<CampusIssueDetail> getDetail(int id);

  Future<CampusUserProfile?> getCurrentProfile();

  // Operations & Admin endpoints (strictly enforced server-side).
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
  });

  Future<CampusIssueStats> getAdminStats();

  Future<List<CampusUserProfile>> listAdmins();

  Future<List<CampusUserProfile>> listAssignableStaff();

  Future<List<CampusDepartment>> listDepartments();

  Future<List<CampusUserProfile>> listUsers({String? role, String? query});

  Future<CampusUserProfile> setUserRole(
    UuidValue targetAuthUserId,
    String role,
  );

  Future<CampusUserProfile> setUserBlocked(
    UuidValue targetAuthUserId,
    bool blocked, {
    String? reason,
  });

  Future<CampusUserProfile> setUserDepartment(
    UuidValue targetAuthUserId,
    int? departmentId,
  );

  Future<List<RoleAuditLog>> listRoleAuditLogs({
    int limit = 50,
    int offset = 0,
  });

  Future<CampusIssue> assignIssue(int id, UuidValue? adminId);

  Future<CampusIssue> reassignDepartment(
    int id,
    int departmentId, {
    String? remarks,
  });

  Future<CampusIssue> updateIssueStatus(
    int id,
    String newStatus, {
    String? remarks,
  });

  Future<CampusIssue> addIssueRemark(int id, String remark);

  Future<List<SlaPolicy>> listSlaPolicies();

  Future<SlaPolicy> upsertSlaPolicy({
    required String category,
    required String priority,
    required int firstResponseMinutes,
    required int resolutionMinutes,
    required int escalateUnassignedMinutes,
  });

  Future<int> runSlaScanNow();

  Future<AttachmentUploadRequest> requestAttachmentUpload(
    int issueId,
    String fileName,
    String mimeType,
    int sizeBytes,
    String kind,
  );

  Future<bool> uploadBytesToSignedUrl(
    String uploadDescription,
    Uint8List bytes,
  );

  Future<IssueAttachment> confirmAttachmentUpload(
    int issueId,
    String storagePath,
    String fileName,
    String mimeType,
    int sizeBytes,
    String kind,
  );

  Future<String> getAttachmentDownloadUrl(int attachmentId);

  Future<bool> deleteAttachment(int attachmentId);

  Stream<CampusIssueEvent> watchIssueUpdates();

  Future<UserNotificationPreference> getNotificationPreferences();

  Future<UserNotificationPreference> updateNotificationPreferences({
    required bool emailEnabled,
    required bool pushEnabled,
    required bool realtimeEnabled,
  });

  Future<UserDeviceToken> registerDeviceToken(
    String fcmToken,
    String platform, {
    String? deviceLabel,
  });

  Future<bool> unregisterDeviceToken(String fcmToken);

  Future<TenantPublicConfig> resolveCampus({String? host, String? slug});

  Future<List<TenantPublicConfig>> listActiveCampuses();

  Future<Organization> getMyOrganization();

  Future<List<Organization>> listAllOrganizations();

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
  });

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
  });
}

/// Default gateway backed by the generated Serverpod [Client].
class ServerpodCampusIssueGateway implements CampusIssueGateway {
  ServerpodCampusIssueGateway({Client? apiClient})
    : _client = apiClient ?? client;

  final Client _client;

  @override
  Future<List<CampusIssue>> listIssues() {
    return _client.campusIssue.list();
  }

  @override
  Future<List<CampusIssue>> listMyIssues({
    String? status,
    String? category,
    String? location,
    String? query,
  }) {
    return _client.campusIssue.listMyIssues(
      status: status,
      category: category,
      location: location,
      query: query,
    );
  }

  @override
  Future<CampusIssue> createIssue({
    required String title,
    required String description,
    required String category,
    required String location,
    String? priority,
  }) {
    return _client.campusIssue.create(
      title,
      description,
      category,
      location,
      priority: priority,
    );
  }

  @override
  Future<List<SimilarIssueHint>> findSimilarIssues(
    String title,
    String location,
  ) {
    return _client.campusIssue.findSimilarIssues(title, location);
  }

  @override
  Future<CampusIssue> toggleUpvote(int issueId) {
    return _client.campusIssue.toggleUpvote(issueId);
  }

  @override
  Future<CampusIssue> submitSatisfactionRating(
    int issueId,
    int rating, {
    String? comment,
  }) {
    return _client.campusIssue.submitSatisfactionRating(
      issueId,
      rating,
      comment: comment,
    );
  }

  @override
  Future<CampusIssue> reopenIssue(int issueId, String reason) {
    return _client.campusIssue.reopenIssue(issueId, reason);
  }

  @override
  Future<CampusIssueDetail> getDetail(int id) {
    return _client.campusIssue.getDetail(id);
  }

  @override
  Future<CampusUserProfile?> getCurrentProfile() async {
    if (!authSessionManager.isAuthenticated) return null;
    try {
      return await _client.userProfile.me();
    } on CampusIssueException catch (e) {
      if (e.code == 'unauthorized') return null;
      rethrow;
    }
  }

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
  }) {
    return _client.campusIssue.listAllDetailed(
      status: status,
      category: category,
      location: location,
      query: query,
      priority: priority,
      departmentId: departmentId,
      onlyUnassigned: onlyUnassigned,
      onlyAssigned: onlyAssigned,
      openOnly: openOnly,
      onlySlaBreached: onlySlaBreached,
      assignedAdminId: assignedAdminId,
      startDate: startDate,
      endDate: endDate,
      sortBy: sortBy,
      limit: limit,
      offset: offset,
    );
  }

  @override
  Future<CampusIssueStats> getAdminStats() {
    return _client.campusIssue.getStats();
  }

  @override
  Future<List<CampusUserProfile>> listAdmins() {
    return _client.userProfile.listAdmins();
  }

  @override
  Future<List<CampusUserProfile>> listAssignableStaff() {
    return _client.userProfile.listAssignableStaff();
  }

  @override
  Future<List<CampusDepartment>> listDepartments() {
    return _client.campusIssue.listDepartments();
  }

  @override
  Future<List<CampusUserProfile>> listUsers({String? role, String? query}) {
    return _client.userProfile.listUsers(role: role, query: query);
  }

  @override
  Future<CampusUserProfile> setUserRole(
    UuidValue targetAuthUserId,
    String role,
  ) {
    return _client.userProfile.setUserRole(targetAuthUserId, role);
  }

  @override
  Future<CampusUserProfile> setUserBlocked(
    UuidValue targetAuthUserId,
    bool blocked, {
    String? reason,
  }) {
    return _client.userProfile.setUserBlocked(
      targetAuthUserId,
      blocked,
      reason: reason,
    );
  }

  @override
  Future<CampusUserProfile> setUserDepartment(
    UuidValue targetAuthUserId,
    int? departmentId,
  ) {
    return _client.userProfile.setUserDepartment(
      targetAuthUserId,
      departmentId,
    );
  }

  @override
  Future<List<RoleAuditLog>> listRoleAuditLogs({
    int limit = 50,
    int offset = 0,
  }) {
    return _client.userProfile.listRoleAuditLogs(limit: limit, offset: offset);
  }

  @override
  Future<CampusIssue> assignIssue(int id, UuidValue? adminId) {
    return _client.campusIssue.assign(id, adminId);
  }

  @override
  Future<CampusIssue> reassignDepartment(
    int id,
    int departmentId, {
    String? remarks,
  }) {
    return _client.campusIssue.reassignDepartment(
      id,
      departmentId,
      remarks: remarks,
    );
  }

  @override
  Future<CampusIssue> updateIssueStatus(
    int id,
    String newStatus, {
    String? remarks,
  }) {
    return _client.campusIssue.updateStatus(
      id,
      newStatus,
      remarks: remarks,
    );
  }

  @override
  Future<CampusIssue> addIssueRemark(int id, String remark) {
    return _client.campusIssue.addRemark(id, remark);
  }

  @override
  Future<List<SlaPolicy>> listSlaPolicies() {
    return _client.campusIssue.listSlaPolicies();
  }

  @override
  Future<SlaPolicy> upsertSlaPolicy({
    required String category,
    required String priority,
    required int firstResponseMinutes,
    required int resolutionMinutes,
    required int escalateUnassignedMinutes,
  }) {
    return _client.campusIssue.upsertSlaPolicy(
      category: category,
      priority: priority,
      firstResponseMinutes: firstResponseMinutes,
      resolutionMinutes: resolutionMinutes,
      escalateUnassignedMinutes: escalateUnassignedMinutes,
    );
  }

  @override
  Future<int> runSlaScanNow() {
    return _client.campusIssue.runSlaScanNow();
  }

  @override
  Future<AttachmentUploadRequest> requestAttachmentUpload(
    int issueId,
    String fileName,
    String mimeType,
    int sizeBytes,
    String kind,
  ) {
    return _client.attachment.requestUploadUrl(
      issueId,
      fileName,
      mimeType,
      sizeBytes,
      kind,
    );
  }

  @override
  Future<bool> uploadBytesToSignedUrl(
    String uploadDescription,
    Uint8List bytes,
  ) {
    final uploader = FileUploader(uploadDescription);
    return uploader.uploadByteData(ByteData.sublistView(bytes));
  }

  @override
  Future<IssueAttachment> confirmAttachmentUpload(
    int issueId,
    String storagePath,
    String fileName,
    String mimeType,
    int sizeBytes,
    String kind,
  ) {
    return _client.attachment.confirmUpload(
      issueId,
      storagePath,
      fileName,
      mimeType,
      sizeBytes,
      kind,
    );
  }

  @override
  Future<String> getAttachmentDownloadUrl(int attachmentId) {
    return _client.attachment.getDownloadUrl(attachmentId);
  }

  @override
  Future<bool> deleteAttachment(int attachmentId) {
    return _client.attachment.deleteAttachment(attachmentId);
  }

  @override
  Stream<CampusIssueEvent> watchIssueUpdates() {
    return _client.notification.watchUpdates();
  }

  @override
  Future<UserNotificationPreference> getNotificationPreferences() {
    return _client.notification.getPreferences();
  }

  @override
  Future<UserNotificationPreference> updateNotificationPreferences({
    required bool emailEnabled,
    required bool pushEnabled,
    required bool realtimeEnabled,
  }) {
    return _client.notification.updatePreferences(
      emailEnabled: emailEnabled,
      pushEnabled: pushEnabled,
      realtimeEnabled: realtimeEnabled,
    );
  }

  @override
  Future<UserDeviceToken> registerDeviceToken(
    String fcmToken,
    String platform, {
    String? deviceLabel,
  }) {
    return _client.notification.registerDeviceToken(
      fcmToken,
      platform,
      deviceLabel: deviceLabel,
    );
  }

  @override
  Future<bool> unregisterDeviceToken(String fcmToken) {
    return _client.notification.unregisterDeviceToken(fcmToken);
  }

  @override
  Future<TenantPublicConfig> resolveCampus({String? host, String? slug}) {
    return _client.tenantConfig.resolveCampus(host: host, slug: slug);
  }

  @override
  Future<List<TenantPublicConfig>> listActiveCampuses() {
    return _client.tenantConfig.listActiveCampuses();
  }

  @override
  Future<Organization> getMyOrganization() {
    return _client.tenantConfig.getMyOrganization();
  }

  @override
  Future<List<Organization>> listAllOrganizations() {
    return _client.tenantConfig.listAllOrganizations();
  }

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
  }) {
    return _client.tenantConfig.createOrganization(
      name: name,
      slug: slug,
      allowedEmailDomains: allowedEmailDomains,
      requireDomainMatch: requireDomainMatch,
      autoVerifyAllowedDomains: autoVerifyAllowedDomains,
      categories: categories,
      buildings: buildings,
      adminEmails: adminEmails,
      primaryColorHex: primaryColorHex,
    );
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
  }) {
    return _client.tenantConfig.updateMyOrganization(
      name: name,
      allowedEmailDomains: allowedEmailDomains,
      requireDomainMatch: requireDomainMatch,
      autoVerifyAllowedDomains: autoVerifyAllowedDomains,
      categories: categories,
      buildings: buildings,
      adminEmails: adminEmails,
      primaryColorHex: primaryColorHex,
      isActive: isActive,
    );
  }
}
