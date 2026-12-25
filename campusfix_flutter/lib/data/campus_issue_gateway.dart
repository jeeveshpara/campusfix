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
  });

  Future<CampusIssueDetail> getDetail(int id);

  Future<CampusUserProfile?> getCurrentProfile();

  // Admin endpoints (strictly enforced server-side).
  Future<AdminIssuePage> listAllDetailed({
    String? status,
    String? category,
    String? location,
    String? query,
    bool onlyUnassigned = false,
    bool onlyAssigned = false,
    bool openOnly = false,
    UuidValue? assignedAdminId,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 20,
    int offset = 0,
  });

  Future<CampusIssueStats> getAdminStats();

  Future<List<CampusUserProfile>> listAdmins();

  Future<List<CampusUserProfile>> listUsers({String? role, String? query});

  Future<CampusUserProfile> setUserRole(
    UuidValue targetAuthUserId,
    String role,
  );

  Future<CampusIssue> assignIssue(int id, UuidValue? adminId);

  Future<CampusIssue> updateIssueStatus(
    int id,
    String newStatus, {
    String? remarks,
  });

  Future<CampusIssue> addIssueRemark(int id, String remark);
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
  }) {
    return _client.campusIssue.create(
      title,
      description,
      category,
      location,
    );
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
    bool onlyUnassigned = false,
    bool onlyAssigned = false,
    bool openOnly = false,
    UuidValue? assignedAdminId,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 20,
    int offset = 0,
  }) {
    return _client.campusIssue.listAllDetailed(
      status: status,
      category: category,
      location: location,
      query: query,
      onlyUnassigned: onlyUnassigned,
      onlyAssigned: onlyAssigned,
      openOnly: openOnly,
      assignedAdminId: assignedAdminId,
      startDate: startDate,
      endDate: endDate,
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
  Future<CampusIssue> assignIssue(int id, UuidValue? adminId) {
    return _client.campusIssue.assign(id, adminId);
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
}
