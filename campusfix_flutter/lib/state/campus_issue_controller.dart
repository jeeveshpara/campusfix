import 'dart:async';
import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:campusfix_client/campusfix_client.dart';

import '../core/constants/issue_constants.dart';
import '../data/campus_issue_gateway.dart';

enum AdminQueueView { open, unassigned, assigned }

/// Immutable summary statistics computed from persisted complaints.
class CampusIssueSummary {
  const CampusIssueSummary({
    required this.total,
    required this.pending,
    required this.inProgress,
    required this.resolved,
    required this.byCategory,
    required this.byLocation,
  });

  const CampusIssueSummary.empty()
    : total = 0,
      pending = 0,
      inProgress = 0,
      resolved = 0,
      byCategory = const {},
      byLocation = const {};

  final int total;
  final int pending;
  final int inProgress;
  final int resolved;
  final Map<String, int> byCategory;
  final Map<String, int> byLocation;

  double get resolutionRate => total == 0 ? 0 : (resolved / total) * 100;
}

/// Manages CampusFix complaints, search/filtering, date filtering, pagination,
/// real status-history detail fetching, and verified Admin operations.
class CampusIssueController extends ChangeNotifier {
  CampusIssueController({
    CampusIssueGateway? gateway,
    this.pageSize = 10,
    this.adminPageLimit = 20,
  }) : _gateway = gateway ?? ServerpodCampusIssueGateway() {
    _visibleCount = pageSize;
  }

  final CampusIssueGateway _gateway;
  final int pageSize;
  final int adminPageLimit;

  List<CampusIssue> _issues = const [];
  CampusUserProfile? _currentProfile;
  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _hasLoaded = false;
  bool _isUnauthorized = false;
  String? _errorMessage;

  // Admin state (backed strictly by verified ADMIN endpoints).
  AdminIssuePage? _adminPage;
  CampusIssueStats? _adminStats;
  List<CampusIssue> _recentAdminIssues = const [];
  List<CampusUserProfile> _admins = const [];
  List<CampusUserProfile> _adminUsers = const [];
  List<CampusDepartment> _departments = const [];
  List<SlaPolicy> _slaPolicies = const [];
  List<RoleAuditLog> _roleAuditLogs = const [];
  bool _isLoadingAdmin = false;
  bool _isLoadingUsers = false;
  bool _isMutatingAdmin = false;
  bool _adminOnlyUnassigned = false;
  bool _adminOnlySlaBreached = false;
  String? _adminPriorityFilter;
  int? _adminDepartmentFilter;
  String _adminSortBy = 'newest';
  UuidValue? _adminAssignedFilter;
  int _adminOffset = 0;
  String? _adminErrorMessage;
  String? _usersErrorMessage;
  AdminIssuePage? _resolutionPage;
  AdminQueueView _resolutionView = AdminQueueView.open;
  bool _isLoadingResolution = false;
  String? _resolutionError;
  int _resolutionRequest = 0;
  int _adminPageRequest = 0;
  int _adminDataRequest = 0;
  int _adminUsersRequest = 0;
  int _loadIssuesRequest = 0;
  Timer? _searchDebounce;
  Timer? _realtimeRefreshDebounce;
  StreamSubscription<CampusIssueEvent>? _realtimeSubscription;
  Timer? _realtimeReconnectTimer;
  bool _isRealtimeConnected = false;
  bool _isDisposed = false;

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  UserNotificationPreference? _notificationPreference;
  bool _isSavingPreferences = false;
  CampusIssueEvent? _latestRealtimeEvent;
  List<CampusIssueEvent> _recentRealtimeEvents = const [];
  TenantPublicConfig? _activeCampus;
  Organization? _myOrganization;
  List<Organization> _allOrganizations = const [];
  bool _isLoadingCampuses = false;
  String? _campusesErrorMessage;

  String _searchQuery = '';
  String? _selectedCategory;
  String? _selectedStatus;
  String? _selectedLocation;
  DateTimeRange? _selectedDateRange;
  IssueSortOrder _sortOrder = IssueSortOrder.newestFirst;
  AppRole _role = AppRole.student;
  late int _visibleCount;
  String? _lastSubmissionFingerprint;
  DateTime? _lastSuccessfulSubmissionAt;

  List<CampusIssue> get allIssues => List.unmodifiable(_issues);
  CampusUserProfile? get currentProfile => _currentProfile;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  bool get hasLoaded => _hasLoaded;
  bool get isUnauthorized => _isUnauthorized;
  String? get errorMessage => _errorMessage;

  // Verified server-backed role check (never trusts local UI toggles alone).
  bool get isVerifiedAdmin {
    final role = _currentProfile?.role.toUpperCase();
    return role == 'ADMIN' || role == 'SUPER_ADMIN';
  }

  bool get isTechnician => _currentProfile?.role.toUpperCase() == 'TECHNICIAN';

  bool get isOperationsStaff => isVerifiedAdmin || isTechnician;

  bool get isSuperAdmin => _currentProfile?.role.toUpperCase() == 'SUPER_ADMIN';
  AdminIssuePage? get adminPage => _adminPage;
  CampusIssueStats? get adminStats => _adminStats;
  List<CampusIssue> get recentAdminIssues => _recentAdminIssues;
  List<CampusUserProfile> get admins => List.unmodifiable(_admins);
  List<CampusUserProfile> get adminUsers => List.unmodifiable(_adminUsers);
  List<CampusDepartment> get departments => List.unmodifiable(_departments);
  List<SlaPolicy> get slaPolicies => List.unmodifiable(_slaPolicies);
  List<RoleAuditLog> get roleAuditLogs => List.unmodifiable(_roleAuditLogs);
  bool get isRealtimeConnected => _isRealtimeConnected;
  UserNotificationPreference? get notificationPreference =>
      _notificationPreference;
  bool get isSavingPreferences => _isSavingPreferences;
  CampusIssueEvent? get latestRealtimeEvent => _latestRealtimeEvent;
  List<CampusIssueEvent> get recentRealtimeEvents =>
      List.unmodifiable(_recentRealtimeEvents);
  TenantPublicConfig? get activeCampus => _activeCampus;
  Organization? get myOrganization => _myOrganization;
  List<Organization> get allOrganizations =>
      List.unmodifiable(_allOrganizations);
  bool get isLoadingCampuses => _isLoadingCampuses;
  String? get campusesErrorMessage => _campusesErrorMessage;

  List<String> get activeCategories {
    final custom = _activeCampus?.categories;
    if (custom != null && custom.isNotEmpty) return custom;
    return IssueConstants.categories;
  }

  List<String> get activeBuildings =>
      _activeCampus?.buildings ?? const <String>[];

  bool get isLoadingAdmin => _isLoadingAdmin;
  bool get isLoadingUsers => _isLoadingUsers;
  bool get isMutatingAdmin => _isMutatingAdmin;
  bool get adminOnlyUnassigned => _adminOnlyUnassigned;
  bool get adminOnlySlaBreached => _adminOnlySlaBreached;
  String? get adminPriorityFilter => _adminPriorityFilter;
  int? get adminDepartmentFilter => _adminDepartmentFilter;
  String get adminSortBy => _adminSortBy;
  UuidValue? get adminAssignedFilter => _adminAssignedFilter;
  int get adminOffset => _adminOffset;
  String? get adminErrorMessage => _adminErrorMessage;
  String? get usersErrorMessage => _usersErrorMessage;
  AdminIssuePage? get resolutionPage => _resolutionPage;
  AdminQueueView get resolutionView => _resolutionView;
  bool get isLoadingResolution => _isLoadingResolution;
  String? get resolutionError => _resolutionError;

  Future<void> loadResolutionPage({
    AdminQueueView? view,
    int offset = 0,
    bool showLoading = true,
  }) async {
    if (!isOperationsStaff) return;
    final viewChanged = view != null && view != _resolutionView;
    final request = ++_resolutionRequest;
    _resolutionView = view ?? _resolutionView;
    _isLoadingResolution = true;
    _resolutionError = null;
    if (showLoading && (viewChanged || _resolutionPage == null)) {
      _resolutionPage = null;
    }
    notifyListeners();
    try {
      final page = await _gateway.listAllDetailed(
        openOnly: _resolutionView != AdminQueueView.assigned,
        onlyUnassigned: _resolutionView == AdminQueueView.unassigned,
        onlyAssigned: _resolutionView == AdminQueueView.assigned,
        limit: adminPageLimit,
        offset: offset < 0 ? 0 : offset,
      );
      if (request == _resolutionRequest &&
          page.offset > 0 &&
          page.offset >= page.totalCount) {
        final lastOffset = page.totalCount == 0
            ? 0
            : ((page.totalCount - 1) ~/ adminPageLimit) * adminPageLimit;
        await loadResolutionPage(offset: lastOffset, showLoading: showLoading);
        return;
      }
      if (request == _resolutionRequest) _resolutionPage = page;
    } catch (error) {
      if (request == _resolutionRequest) {
        _resolutionError = friendlyErrorMessage(
          error,
          fallback: 'Unable to load the resolution queue. Please try again.',
        );
      }
    } finally {
      if (request == _resolutionRequest) {
        _isLoadingResolution = false;
        notifyListeners();
      }
    }
  }

  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  String? get selectedStatus => _selectedStatus;
  String? get selectedLocation => _selectedLocation;
  DateTimeRange? get selectedDateRange => _selectedDateRange;
  DateTime? get _selectedRangeEnd {
    final end = _selectedDateRange?.end;
    if (end == null) return null;
    return DateTime(
      end.year,
      end.month,
      end.day + 1,
    ).subtract(const Duration(microseconds: 1));
  }

  IssueSortOrder get sortOrder => _sortOrder;
  AppRole get role => _role;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedCategory != null ||
      _selectedStatus != null ||
      _selectedLocation != null ||
      _selectedDateRange != null ||
      _adminOnlyUnassigned ||
      _adminOnlySlaBreached ||
      _adminPriorityFilter != null ||
      _adminDepartmentFilter != null ||
      _adminAssignedFilter != null;

  int get activeFilterCount {
    var count = 0;
    if (_searchQuery.trim().isNotEmpty) count++;
    if (_selectedCategory != null) count++;
    if (_selectedStatus != null) count++;
    if (_selectedLocation != null) count++;
    if (_selectedDateRange != null) count++;
    if (_adminOnlyUnassigned) count++;
    if (_adminOnlySlaBreached) count++;
    if (_adminPriorityFilter != null) count++;
    if (_adminDepartmentFilter != null) count++;
    if (_adminAssignedFilter != null) count++;
    return count;
  }

  /// Distinct campus locations derived from persisted issues (sorted A-Z).
  List<String> get availableLocations {
    final unique = <String>{};
    for (final issue in _issues) {
      final loc = issue.location.trim();
      if (loc.isNotEmpty) unique.add(loc);
    }
    if (_adminStats != null) {
      unique.addAll(_adminStats!.byLocation.keys);
    }
    return unique.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  /// Filtered and sorted issues according to active criteria.
  List<CampusIssue> get filteredIssues {
    final q = _searchQuery.trim().toLowerCase();
    final range = _selectedDateRange;
    final rangeStart = range != null
        ? DateTime(range.start.year, range.start.month, range.start.day)
        : null;
    final rangeEnd = range != null
        ? DateTime(range.end.year, range.end.month, range.end.day + 1)
        : null;

    final filtered = _issues.where((issue) {
      if (_selectedCategory != null && issue.category != _selectedCategory) {
        return false;
      }
      if (_selectedStatus != null && issue.status != _selectedStatus) {
        return false;
      }
      if (_selectedLocation != null &&
          issue.location.trim().toLowerCase() !=
              _selectedLocation!.trim().toLowerCase()) {
        return false;
      }
      if (rangeStart != null && rangeEnd != null) {
        final localCreated = issue.createdAt.toLocal();
        if (localCreated.isBefore(rangeStart) ||
            !localCreated.isBefore(rangeEnd)) {
          return false;
        }
      }
      if (q.isNotEmpty) {
        final inTitle = issue.title.toLowerCase().contains(q);
        final inDesc = issue.description.toLowerCase().contains(q);
        final inLoc = issue.location.toLowerCase().contains(q);
        final inCat = issue.category.toLowerCase().contains(q);
        final inId = issue.id != null && '#${issue.id}'.contains(q);
        if (!inTitle && !inDesc && !inLoc && !inCat && !inId) {
          return false;
        }
      }
      return true;
    }).toList();

    switch (_sortOrder) {
      case IssueSortOrder.newestFirst:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case IssueSortOrder.oldestFirst:
        filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      case IssueSortOrder.byStatus:
        filtered.sort((a, b) {
          final rankDiff = IssueConstants.statusStepIndex(
            a.status,
          ).compareTo(IssueConstants.statusStepIndex(b.status));
          if (rankDiff != 0) return rankDiff;
          return b.createdAt.compareTo(a.createdAt);
        });
    }

    return filtered;
  }

  /// Paginated slice of [filteredIssues] for efficient Student rendering.
  List<CampusIssue> get paginatedIssues {
    final all = filteredIssues;
    if (all.length <= _visibleCount) return all;
    return all.take(_visibleCount).toList();
  }

  bool get hasMoreIssues => filteredIssues.length > _visibleCount;

  void loadMoreIssues() {
    if (!hasMoreIssues) return;
    _visibleCount += pageSize;
    notifyListeners();
  }

  /// Recent issues sorted newest-first regardless of active filters.
  List<CampusIssue> recentIssues({int limit = 5}) {
    final sorted = List<CampusIssue>.from(_issues)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(limit).toList();
  }

  CampusIssueSummary get summary {
    if (_adminStats != null && _role == AppRole.admin) {
      final s = _adminStats!;
      return CampusIssueSummary(
        total: s.total,
        pending: s.pending,
        inProgress: s.inProgress,
        resolved: s.resolved,
        byCategory: s.byCategory,
        byLocation: s.byLocation,
      );
    }

    if (_issues.isEmpty) return const CampusIssueSummary.empty();

    var pending = 0;
    var inProgress = 0;
    var resolved = 0;
    final byCategory = <String, int>{
      for (final category in activeCategories) category: 0,
    };
    final byLocation = <String, int>{};

    for (final issue in _issues) {
      switch (issue.status) {
        case IssueConstants.statusResolved:
          resolved++;
        case IssueConstants.statusInProgress:
          inProgress++;
        default:
          pending++;
      }

      byCategory[issue.category] = (byCategory[issue.category] ?? 0) + 1;

      final loc = issue.location.trim();
      if (loc.isNotEmpty) {
        byLocation[loc] = (byLocation[loc] ?? 0) + 1;
      }
    }

    final sortedLocations = byLocation.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return CampusIssueSummary(
      total: _issues.length,
      pending: pending,
      inProgress: inProgress,
      resolved: resolved,
      byCategory: byCategory,
      byLocation: {for (final entry in sortedLocations) entry.key: entry.value},
    );
  }

  /// Loads authenticated user profile (when signed in) and scoped complaints.
  Future<void> loadIssues({
    bool showLoading = true,
    AppRole? targetRoleWhenVerified,
  }) async {
    final request = ++_loadIssuesRequest;
    if (showLoading) {
      _isLoading = true;
      _errorMessage = null;
      _isUnauthorized = false;
      notifyListeners();
    }

    try {
      final profile = await _gateway.getCurrentProfile();
      if (request != _loadIssuesRequest) return;
      _currentProfile = profile;
      if (profile != null) {
        _role = isOperationsStaff ? AppRole.admin : AppRole.student;
      } else if (targetRoleWhenVerified == AppRole.student) {
        _role = AppRole.student;
      }

      if (isOperationsStaff && _role == AppRole.admin) {
        _issues = const [];
        await loadAdminData(showLoading: false);
        if (request != _loadIssuesRequest) return;
      } else {
        final fetched = await _gateway.listMyIssues();
        if (request != _loadIssuesRequest) return;
        _issues = fetched;
      }
      _hasLoaded = true;
      _isUnauthorized = false;
      _errorMessage = null;
      _visibleCount = pageSize;
      unawaited(loadNotificationPreferences());
      unawaited(
        resolveActiveCampus(slug: _currentProfile?.organizationSlug),
      );
      startRealtimeUpdates();

      if (_selectedLocation != null &&
          !availableLocations.any(
            (loc) => loc.toLowerCase() == _selectedLocation!.toLowerCase(),
          )) {
        _selectedLocation = null;
      }
    } on CampusIssueException catch (error) {
      if (request != _loadIssuesRequest) return;
      if (error.code == 'unauthorized') {
        _isUnauthorized = true;
        _hasLoaded = false;
        _currentProfile = null;
        _issues = const [];
      }
      _errorMessage = error.message;
    } catch (error) {
      if (request != _loadIssuesRequest) return;
      _errorMessage = _friendlyError(
        error,
        fallback:
            'Unable to load complaints. Please check your connection and try again.',
      );
    } finally {
      if (request == _loadIssuesRequest) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Loads live backend staff stats, department list, assignable staff, and
  /// paginated table (plus Users, SLA policies, and audit log for Admins).
  Future<void> loadAdminData({bool showLoading = true}) async {
    if (!isOperationsStaff) {
      _adminStats = null;
      _adminPage = null;
      _admins = const [];
      _adminUsers = const [];
      _departments = const [];
      _slaPolicies = const [];
      _roleAuditLogs = const [];
      _adminErrorMessage = 'Operations staff privileges are required.';
      notifyListeners();
      return;
    }

    final request = ++_adminDataRequest;
    if (showLoading) {
      _isLoadingAdmin = true;
      _adminErrorMessage = null;
      notifyListeners();
    }

    try {
      final baseResults = await Future.wait<Object?>([
        _gateway.getAdminStats(),
        _gateway.listAssignableStaff(),
        _gateway.listDepartments(),
        _gateway.listAllDetailed(
          status: _selectedStatus,
          category: _selectedCategory,
          location: _selectedLocation,
          query: _searchQuery.trim().isEmpty ? null : _searchQuery.trim(),
          priority: _adminPriorityFilter,
          departmentId: _adminDepartmentFilter,
          onlyUnassigned: _adminOnlyUnassigned,
          onlySlaBreached: _adminOnlySlaBreached,
          assignedAdminId: _adminAssignedFilter,
          startDate: _selectedDateRange?.start,
          endDate: _selectedRangeEnd,
          sortBy: _adminSortBy,
          limit: adminPageLimit,
          offset: _adminOffset,
        ),
        _gateway.listAllDetailed(limit: 4),
      ]);
      if (request != _adminDataRequest || _isDisposed) return;

      _adminStats = baseResults[0] as CampusIssueStats;
      _admins = baseResults[1] as List<CampusUserProfile>;
      _departments = baseResults[2] as List<CampusDepartment>;
      _adminPage = baseResults[3] as AdminIssuePage;
      _recentAdminIssues = (baseResults[4] as AdminIssuePage).items
          .map((row) => row.issue)
          .toList();

      if (isVerifiedAdmin) {
        final adminExtras = await Future.wait<Object?>([
          _gateway.listUsers(),
          _gateway.listSlaPolicies(),
          _gateway.listRoleAuditLogs(),
        ]);
        if (request != _adminDataRequest || _isDisposed) return;
        _adminUsers = adminExtras[0] as List<CampusUserProfile>;
        _slaPolicies = adminExtras[1] as List<SlaPolicy>;
        _roleAuditLogs = adminExtras[2] as List<RoleAuditLog>;
      } else {
        _adminUsers = const [];
        _slaPolicies = const [];
        _roleAuditLogs = const [];
      }

      _adminErrorMessage = null;
      _usersErrorMessage = null;
      if (_resolutionPage != null) {
        await loadResolutionPage(
          offset: _resolutionPage!.offset,
          showLoading: false,
        );
      }
    } on CampusIssueException catch (error) {
      if (request == _adminDataRequest) {
        _adminErrorMessage = error.message;
      }
    } catch (error) {
      if (request == _adminDataRequest) {
        _adminErrorMessage = _friendlyError(
          error,
          fallback: 'Unable to load administrator data. Please try again.',
        );
      }
    } finally {
      if (request == _adminDataRequest) {
        _isLoadingAdmin = false;
        notifyListeners();
      }
    }
  }

  /// Loads a specific server-side page for the Admin complaint table.
  Future<void> loadAdminPage({int? offset}) async {
    if (!isOperationsStaff) return;
    final request = ++_adminPageRequest;
    if (offset != null) _adminOffset = offset < 0 ? 0 : offset;

    _isLoadingAdmin = true;
    _adminErrorMessage = null;
    notifyListeners();

    try {
      final page = await _gateway.listAllDetailed(
        status: _selectedStatus,
        category: _selectedCategory,
        location: _selectedLocation,
        query: _searchQuery.trim().isEmpty ? null : _searchQuery.trim(),
        priority: _adminPriorityFilter,
        departmentId: _adminDepartmentFilter,
        onlyUnassigned: _adminOnlyUnassigned,
        onlySlaBreached: _adminOnlySlaBreached,
        assignedAdminId: _adminAssignedFilter,
        startDate: _selectedDateRange?.start,
        endDate: _selectedRangeEnd,
        sortBy: _adminSortBy,
        limit: adminPageLimit,
        offset: _adminOffset,
      );
      if (request == _adminPageRequest &&
          page.offset > 0 &&
          page.offset >= page.totalCount) {
        final lastOffset = page.totalCount == 0
            ? 0
            : ((page.totalCount - 1) ~/ adminPageLimit) * adminPageLimit;
        _adminOffset = lastOffset;
        await loadAdminPage(offset: lastOffset);
        return;
      }
      if (request == _adminPageRequest) {
        _adminPage = page;
      }
    } on CampusIssueException catch (error) {
      if (request == _adminPageRequest) {
        _adminErrorMessage = error.message;
      }
    } catch (error) {
      if (request == _adminPageRequest) {
        _adminErrorMessage = _friendlyError(
          error,
          fallback: 'Unable to load complaints page. Please try again.',
        );
      }
    } finally {
      if (request == _adminPageRequest) {
        _isLoadingAdmin = false;
        notifyListeners();
      }
    }
  }

  /// Applies assignment, department routing, status transition, and/or remarks
  /// updates sequentially before refreshing stats and queues once.
  Future<void> saveAdminResolution({
    required int issueId,
    bool assignmentChanged = false,
    UuidValue? adminId,
    bool departmentChanged = false,
    int? departmentId,
    bool statusChanged = false,
    String? nextStatus,
    String? remarks,
  }) async {
    if (!isOperationsStaff) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Operations staff privileges are required.',
      );
    }
    final cleanRemark = remarks?.trim() ?? '';
    if (statusChanged &&
        nextStatus == IssueConstants.statusResolved &&
        cleanRemark.isEmpty) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Resolution remarks are required when resolving a complaint.',
      );
    }

    _isMutatingAdmin = true;
    notifyListeners();
    try {
      CampusIssue? updated;
      if (isVerifiedAdmin && departmentChanged && departmentId != null) {
        updated = await _gateway.reassignDepartment(issueId, departmentId);
      }
      if (isVerifiedAdmin && assignmentChanged) {
        updated = await _gateway.assignIssue(issueId, adminId);
      }
      if (statusChanged && nextStatus != null) {
        updated = await _gateway.updateIssueStatus(
          issueId,
          nextStatus,
          remarks: cleanRemark.isEmpty ? null : cleanRemark,
        );
      } else if (cleanRemark.isNotEmpty) {
        updated = await _gateway.addIssueRemark(issueId, cleanRemark);
      }
      if (updated != null) {
        _replaceIssueLocally(updated);
      }
      await loadAdminData(showLoading: false);
    } finally {
      _isMutatingAdmin = false;
      notifyListeners();
    }
  }

  /// Admin-only assignment update via Serverpod backend.
  Future<CampusIssue> assignIssue(int id, UuidValue? adminId) async {
    if (!isVerifiedAdmin) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Administrator privileges are required for assignment.',
      );
    }
    _isMutatingAdmin = true;
    notifyListeners();
    try {
      final updated = await _gateway.assignIssue(id, adminId);
      _replaceIssueLocally(updated);
      await loadAdminData(showLoading: false);
      return updated;
    } finally {
      _isMutatingAdmin = false;
      notifyListeners();
    }
  }

  /// Staff status update enforcing required remarks when resolving.
  Future<CampusIssue> updateIssueStatus(
    int id,
    String newStatus, {
    String? remarks,
  }) async {
    if (!isOperationsStaff) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Operations staff privileges are required to update status.',
      );
    }
    if (newStatus == IssueConstants.statusResolved &&
        (remarks == null || remarks.trim().isEmpty)) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Resolution remarks are required when resolving a complaint.',
      );
    }
    _isMutatingAdmin = true;
    notifyListeners();
    try {
      final updated = await _gateway.updateIssueStatus(
        id,
        newStatus,
        remarks: remarks,
      );
      _replaceIssueLocally(updated);
      await loadAdminData(showLoading: false);
      return updated;
    } finally {
      _isMutatingAdmin = false;
      notifyListeners();
    }
  }

  /// Staff remark addition via Serverpod backend.
  Future<CampusIssue> addIssueRemark(int id, String remark) async {
    if (!isOperationsStaff) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Operations staff privileges are required to add remarks.',
      );
    }
    _isMutatingAdmin = true;
    notifyListeners();
    try {
      final updated = await _gateway.addIssueRemark(id, remark);
      _replaceIssueLocally(updated);
      await loadAdminData(showLoading: false);
      return updated;
    } finally {
      _isMutatingAdmin = false;
      notifyListeners();
    }
  }

  void _replaceIssueLocally(CampusIssue updated) {
    final idx = _issues.indexWhere((i) => i.id == updated.id);
    if (idx != -1) {
      final copy = List<CampusIssue>.from(_issues);
      copy[idx] = updated;
      _issues = copy;
    }
  }

  /// Fetches real complaint details and `complaint_status_history`.
  Future<CampusIssueDetail> fetchIssueDetail(int id) {
    return _gateway.getDetail(id);
  }

  /// Requests a short-lived upload URL, uploads [bytes] directly via
  /// `FileUploader`, and confirms the stored [IssueAttachment] on the backend.
  Future<IssueAttachment> uploadAttachment({
    required int issueId,
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
    required String kind,
  }) async {
    final request = await _gateway.requestAttachmentUpload(
      issueId,
      fileName,
      mimeType,
      bytes.length,
      kind,
    );
    final uploaded = await _gateway.uploadBytesToSignedUrl(
      request.uploadDescription,
      bytes,
    );
    if (!uploaded) {
      throw CampusIssueException(
        code: 'upload_failed',
        message: 'Could not upload "$fileName" to storage. Please try again.',
      );
    }
    return _gateway.confirmAttachmentUpload(
      issueId,
      request.storagePath,
      fileName,
      mimeType,
      bytes.length,
      kind,
    );
  }

  /// Returns a temporary authorized download URL for [attachmentId].
  Future<String> fetchAttachmentDownloadUrl(int attachmentId) {
    return _gateway.getAttachmentDownloadUrl(attachmentId);
  }

  /// Deletes an authorized attachment and removes its cloud storage object.
  Future<bool> deleteAttachment(int attachmentId) {
    return _gateway.deleteAttachment(attachmentId);
  }

  /// Subscribes to Serverpod's scoped real-time WebSocket stream for live
  /// complaint, assignment, remark, SLA escalation, and proof updates.
  void startRealtimeUpdates() {
    if (_isDisposed || _isUnauthorized) return;
    if (_notificationPreference?.realtimeEnabled == false) return;
    if (_realtimeSubscription != null) return;

    _realtimeReconnectTimer?.cancel();
    _realtimeSubscription = _gateway.watchIssueUpdates().listen(
      (event) {
        _isRealtimeConnected = true;
        _applyRealtimeEvent(event);
      },
      onError: (_) {
        _handleRealtimeDisconnect(scheduleReconnect: true);
      },
      onDone: () {
        _handleRealtimeDisconnect(scheduleReconnect: true);
      },
      cancelOnError: true,
    );
    _isRealtimeConnected = true;
    notifyListeners();
  }

  void stopRealtimeUpdates() {
    _realtimeReconnectTimer?.cancel();
    _realtimeReconnectTimer = null;
    final sub = _realtimeSubscription;
    _realtimeSubscription = null;
    if (sub != null) {
      unawaited(sub.cancel());
    }
    if (_isRealtimeConnected) {
      _isRealtimeConnected = false;
      notifyListeners();
    }
  }

  void _handleRealtimeDisconnect({required bool scheduleReconnect}) {
    _realtimeSubscription = null;
    if (_isRealtimeConnected) {
      _isRealtimeConnected = false;
      notifyListeners();
    }
    if (scheduleReconnect &&
        !_isDisposed &&
        !_isUnauthorized &&
        _hasLoaded &&
        (_notificationPreference?.realtimeEnabled ?? true)) {
      _realtimeReconnectTimer?.cancel();
      _realtimeReconnectTimer = Timer(const Duration(seconds: 5), () {
        if (!_isDisposed && !_isUnauthorized && _hasLoaded) {
          startRealtimeUpdates();
        }
      });
    }
  }

  void _applyRealtimeEvent(CampusIssueEvent event) {
    _latestRealtimeEvent = event;
    _recentRealtimeEvents = [event, ..._recentRealtimeEvents].take(20).toList();

    if (_role == AppRole.student) {
      if (event.eventType == 'ARCHIVED') {
        _issues = _issues.where((i) => i.id != event.issue.id).toList();
      } else {
        final idx = _issues.indexWhere((i) => i.id == event.issue.id);
        if (idx == -1) {
          final ownStudentId = _currentProfile?.authUserId;
          if (event.issue.studentId == ownStudentId) {
            _issues = [event.issue, ..._issues];
          }
        } else {
          final copy = List<CampusIssue>.from(_issues);
          copy[idx] = event.issue;
          _issues = copy;
        }
      }
    }

    if (isOperationsStaff && _role == AppRole.admin) {
      _realtimeRefreshDebounce?.cancel();
      _realtimeRefreshDebounce = Timer(const Duration(milliseconds: 350), () {
        if (!_isDisposed && isOperationsStaff && _role == AppRole.admin) {
          unawaited(loadAdminData(showLoading: false));
        }
      });
    }
    notifyListeners();
  }

  void clearLatestRealtimeEvent({bool notify = false}) {
    if (_latestRealtimeEvent == null) return;
    _latestRealtimeEvent = null;
    if (notify) notifyListeners();
  }

  Future<void> loadNotificationPreferences() async {
    try {
      final pref = await _gateway.getNotificationPreferences();
      if (_isDisposed) return;
      _notificationPreference = pref;
      if (!pref.realtimeEnabled) {
        stopRealtimeUpdates();
      }
      notifyListeners();
    } catch (_) {
      // Non-blocking fallback to defaults when offline or unauthenticated.
    }
  }

  Future<UserNotificationPreference> saveNotificationPreferences({
    required bool emailEnabled,
    required bool pushEnabled,
    required bool realtimeEnabled,
  }) async {
    _isSavingPreferences = true;
    notifyListeners();
    try {
      final updated = await _gateway.updateNotificationPreferences(
        emailEnabled: emailEnabled,
        pushEnabled: pushEnabled,
        realtimeEnabled: realtimeEnabled,
      );
      _notificationPreference = updated;
      if (realtimeEnabled) {
        startRealtimeUpdates();
      } else {
        stopRealtimeUpdates();
      }
      return updated;
    } finally {
      _isSavingPreferences = false;
      notifyListeners();
    }
  }

  Future<UserDeviceToken> registerPushToken({
    required String fcmToken,
    required String platform,
    String? deviceLabel,
  }) {
    return _gateway.registerDeviceToken(
      fcmToken,
      platform,
      deviceLabel: deviceLabel,
    );
  }

  Future<bool> unregisterPushToken(String fcmToken) {
    return _gateway.unregisterDeviceToken(fcmToken);
  }

  Future<void> resolveActiveCampus({String? host, String? slug}) async {
    try {
      final config = await _gateway.resolveCampus(host: host, slug: slug);
      if (_isDisposed) return;
      _activeCampus = config;
      notifyListeners();
    } catch (_) {
      // Non-blocking fallback when offline or in tests without tenant data.
    }
  }

  Future<void> loadCampusManagementData() async {
    if (!isVerifiedAdmin) return;
    _isLoadingCampuses = true;
    _campusesErrorMessage = null;
    notifyListeners();
    try {
      final myOrg = await _gateway.getMyOrganization();
      final all = isSuperAdmin
          ? await _gateway.listAllOrganizations()
          : <Organization>[myOrg];
      if (_isDisposed) return;
      _myOrganization = myOrg;
      _allOrganizations = all;
    } catch (error) {
      if (_isDisposed) return;
      _campusesErrorMessage = friendlyErrorMessage(
        error,
        fallback: 'Unable to load campus workspaces.',
      );
    } finally {
      if (!_isDisposed) {
        _isLoadingCampuses = false;
        notifyListeners();
      }
    }
  }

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
    final created = await _gateway.createOrganization(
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
    _allOrganizations = [..._allOrganizations, created];
    notifyListeners();
    return created;
  }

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
    final updated = await _gateway.updateMyOrganization(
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
    _myOrganization = updated;
    _allOrganizations = _allOrganizations
        .map((o) => o.id == updated.id ? updated : o)
        .toList();
    unawaited(resolveActiveCampus(slug: updated.slug));
    notifyListeners();
    return updated;
  }

  /// Submits a new complaint while preventing duplicate concurrent submissions.
  Future<CampusIssue?> submitIssue({
    required String title,
    required String description,
    required String category,
    required String location,
    String? roomNumber,
    String? priority,
  }) async {
    if (_isSubmitting) return null;

    final cleanTitle = title.trim();
    final cleanDescription = description.trim();
    final cleanCategory = category.trim();
    final cleanBuilding = location.trim();
    final cleanRoom = roomNumber?.trim() ?? '';
    final composedLocation = cleanRoom.isEmpty
        ? cleanBuilding
        : '$cleanBuilding, Room $cleanRoom';

    final fingerprint =
        '${cleanTitle.toLowerCase()}|${cleanCategory.toLowerCase()}|${composedLocation.toLowerCase()}|${cleanDescription.toLowerCase()}';
    final lastSuccess = _lastSuccessfulSubmissionAt;
    if (_lastSubmissionFingerprint == fingerprint &&
        lastSuccess != null &&
        DateTime.now().difference(lastSuccess) < const Duration(seconds: 30)) {
      throw CampusIssueException(
        code: 'duplicate_submission',
        message:
            'This complaint was just submitted. Check My Complaints before submitting it again.',
      );
    }

    _isSubmitting = true;
    notifyListeners();

    try {
      final created = await _gateway.createIssue(
        title: cleanTitle,
        description: cleanDescription,
        category: cleanCategory,
        location: composedLocation,
        priority: priority,
      );
      _lastSubmissionFingerprint = fingerprint;
      _lastSuccessfulSubmissionAt = DateTime.now();
      _issues = [created, ..._issues];
      _hasLoaded = true;
      _isUnauthorized = false;
      _errorMessage = null;
      if (isOperationsStaff && _role == AppRole.admin) {
        unawaited(loadAdminData(showLoading: false));
      }
      return created;
    } on CampusIssueException catch (error) {
      if (error.code == 'unauthorized') {
        _isUnauthorized = true;
      }
      _errorMessage = error.message;
      rethrow;
    } catch (error) {
      _errorMessage = _friendlyError(
        error,
        fallback: 'Unable to submit complaint right now. Please try again.',
      );
      rethrow;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void setRole(AppRole newRole) {
    if (_role == newRole) return;
    _role = newRole;
    notifyListeners();
    if (_hasLoaded) unawaited(loadIssues());
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _visibleCount = pageSize;
    _adminOffset = 0;
    notifyListeners();
    _searchDebounce?.cancel();
    if (_role == AppRole.admin && isOperationsStaff) {
      if (query.trim().isEmpty) {
        unawaited(loadAdminPage(offset: 0));
      } else {
        _searchDebounce = Timer(const Duration(milliseconds: 300), () {
          if (_role == AppRole.admin && isOperationsStaff) {
            unawaited(loadAdminPage(offset: 0));
          }
        });
      }
    }
  }

  void setCategoryFilter(String? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    _visibleCount = pageSize;
    _adminOffset = 0;
    notifyListeners();
    if (_role == AppRole.admin && isOperationsStaff) {
      unawaited(loadAdminPage(offset: 0));
    }
  }

  void setStatusFilter(String? status) {
    if (_selectedStatus == status) return;
    _selectedStatus = status;
    _visibleCount = pageSize;
    _adminOffset = 0;
    notifyListeners();
    if (_role == AppRole.admin && isOperationsStaff) {
      unawaited(loadAdminPage(offset: 0));
    }
  }

  void setLocationFilter(String? location) {
    final normalized = _normalizeLocationSelection(location);
    if (_selectedLocation == normalized) return;
    _selectedLocation = normalized;
    _visibleCount = pageSize;
    _adminOffset = 0;
    notifyListeners();
    if (_role == AppRole.admin && isOperationsStaff) {
      unawaited(loadAdminPage(offset: 0));
    }
  }

  String? _normalizeLocationSelection(String? location) {
    if (location == null || location.trim().isEmpty) return null;
    for (final available in availableLocations) {
      if (available.toLowerCase() == location.trim().toLowerCase()) {
        return available;
      }
    }
    return location.trim();
  }

  void setDateRangeFilter(DateTimeRange? range) {
    if (_selectedDateRange == range) return;
    _selectedDateRange = range;
    _visibleCount = pageSize;
    _adminOffset = 0;
    notifyListeners();
    if (_role == AppRole.admin && isOperationsStaff) {
      unawaited(loadAdminPage(offset: 0));
    }
  }

  void setAdminAssignmentFilter({
    bool onlyUnassigned = false,
    UuidValue? assignedAdminId,
  }) {
    _adminOnlyUnassigned = onlyUnassigned;
    _adminAssignedFilter = onlyUnassigned ? null : assignedAdminId;
    _adminOffset = 0;
    notifyListeners();
    if (isOperationsStaff) unawaited(loadAdminPage(offset: 0));
  }

  void setSortOrder(IssueSortOrder order) {
    if (_sortOrder == order) return;
    _sortOrder = order;
    notifyListeners();
  }

  void applyQuickFilter({
    String? category,
    String? status,
    String? location,
    DateTimeRange? dateRange,
    bool onlyUnassigned = false,
    bool onlySlaBreached = false,
    String? priority,
    int? departmentId,
  }) {
    _searchQuery = '';
    _selectedCategory = category;
    _selectedStatus = status;
    _selectedLocation = _normalizeLocationSelection(location);
    _selectedDateRange = dateRange;
    _adminOnlyUnassigned = onlyUnassigned;
    _adminOnlySlaBreached = onlySlaBreached;
    _adminPriorityFilter = priority;
    _adminDepartmentFilter = departmentId;
    _adminSortBy = 'newest';
    _adminAssignedFilter = null;
    _visibleCount = pageSize;
    _adminOffset = 0;
    notifyListeners();
    if (_role == AppRole.admin && isOperationsStaff) {
      unawaited(loadAdminPage(offset: 0));
    }
  }

  void clearFilters() {
    if (!hasActiveFilters && _adminSortBy == 'newest') return;
    _searchQuery = '';
    _selectedCategory = null;
    _selectedStatus = null;
    _selectedLocation = null;
    _selectedDateRange = null;
    _adminOnlyUnassigned = false;
    _adminOnlySlaBreached = false;
    _adminPriorityFilter = null;
    _adminDepartmentFilter = null;
    _adminSortBy = 'newest';
    _adminAssignedFilter = null;
    _visibleCount = pageSize;
    _adminOffset = 0;
    notifyListeners();
    if (_role == AppRole.admin && isOperationsStaff) {
      unawaited(loadAdminPage(offset: 0));
    }
  }

  /// Loads all registered users (students, admins, superadmins) for the
  /// Admin Users directory.
  Future<void> loadAdminUsers({bool showLoading = true}) async {
    if (!isVerifiedAdmin) {
      _adminUsers = const [];
      _usersErrorMessage = 'Administrator privileges are required.';
      notifyListeners();
      return;
    }

    final request = ++_adminUsersRequest;
    if (showLoading) {
      _isLoadingUsers = true;
      _usersErrorMessage = null;
      notifyListeners();
    }

    try {
      final results = await Future.wait<Object?>([
        _gateway.listUsers(),
        _gateway.listAssignableStaff(),
        _gateway.listRoleAuditLogs(),
      ]);
      if (request != _adminUsersRequest || _isDisposed) return;
      _adminUsers = results[0] as List<CampusUserProfile>;
      _admins = results[1] as List<CampusUserProfile>;
      _roleAuditLogs = results[2] as List<RoleAuditLog>;
      if (_adminAssignedFilter != null &&
          !_admins.any((a) => a.authUserId == _adminAssignedFilter)) {
        _adminAssignedFilter = null;
      }
      _usersErrorMessage = null;
    } on CampusIssueException catch (error) {
      if (request == _adminUsersRequest) {
        _usersErrorMessage = error.message;
      }
    } catch (error) {
      if (request == _adminUsersRequest) {
        _usersErrorMessage = _friendlyError(
          error,
          fallback: 'Unable to load registered users. Please try again.',
        );
      }
    } finally {
      if (request == _adminUsersRequest) {
        _isLoadingUsers = false;
        notifyListeners();
      }
    }
  }

  /// Updates a user's role (`STUDENT`, `TECHNICIAN`, `ADMIN`, `SUPER_ADMIN`).
  Future<CampusUserProfile> assignUserRole(
    UuidValue targetAuthUserId,
    String role,
  ) async {
    if (!isVerifiedAdmin) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Administrator privileges are required.',
      );
    }
    _isMutatingAdmin = true;
    notifyListeners();
    try {
      final updated = await _gateway.setUserRole(targetAuthUserId, role);
      await loadAdminUsers(showLoading: false);
      return updated;
    } finally {
      _isMutatingAdmin = false;
      notifyListeners();
    }
  }

  /// Suspends (`blocked: true`) or restores (`blocked: false`) a user account.
  Future<CampusUserProfile> setUserBlocked(
    UuidValue targetAuthUserId,
    bool blocked, {
    String? reason,
  }) async {
    if (!isVerifiedAdmin) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Administrator privileges are required.',
      );
    }
    _isMutatingAdmin = true;
    notifyListeners();
    try {
      final updated = await _gateway.setUserBlocked(
        targetAuthUserId,
        blocked,
        reason: reason,
      );
      await loadAdminUsers(showLoading: false);
      return updated;
    } finally {
      _isMutatingAdmin = false;
      notifyListeners();
    }
  }

  /// Assigns a staff member / technician to an operational department.
  Future<CampusUserProfile> setUserDepartment(
    UuidValue targetAuthUserId,
    int? departmentId,
  ) async {
    if (!isVerifiedAdmin) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Administrator privileges are required.',
      );
    }
    _isMutatingAdmin = true;
    notifyListeners();
    try {
      final updated = await _gateway.setUserDepartment(
        targetAuthUserId,
        departmentId,
      );
      await loadAdminUsers(showLoading: false);
      return updated;
    } finally {
      _isMutatingAdmin = false;
      notifyListeners();
    }
  }

  /// Duplicate issue lookup helper for SubmitIssueScreen.
  Future<List<SimilarIssueHint>> findSimilarIssues(
    String title,
    String location,
  ) {
    return _gateway.findSimilarIssues(title, location);
  }

  /// Toggles an upvote ("Me Too") on an open issue.
  Future<CampusIssue> toggleUpvote(int issueId) async {
    final updated = await _gateway.toggleUpvote(issueId);
    _replaceIssueLocally(updated);
    notifyListeners();
    return updated;
  }

  /// Owning student rates resolution satisfaction (1–5 stars).
  Future<CampusIssue> submitSatisfactionRating(
    int issueId,
    int rating, {
    String? comment,
  }) async {
    final updated = await _gateway.submitSatisfactionRating(
      issueId,
      rating,
      comment: comment,
    );
    _replaceIssueLocally(updated);
    notifyListeners();
    return updated;
  }

  /// Owning student reopens a resolved complaint within the 7-day window.
  Future<CampusIssue> reopenIssue(int issueId, String reason) async {
    final updated = await _gateway.reopenIssue(issueId, reason);
    _replaceIssueLocally(updated);
    notifyListeners();
    return updated;
  }

  /// Triggers an immediate backend SLA breach & escalation scan.
  Future<int> runSlaScanNow() async {
    if (!isVerifiedAdmin) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Administrator privileges are required.',
      );
    }
    final count = await _gateway.runSlaScanNow();
    await loadAdminData(showLoading: false);
    return count;
  }

  /// Updates an SLA escalation target for a category + priority pair.
  Future<SlaPolicy> upsertSlaPolicy({
    required String category,
    required String priority,
    required int firstResponseMinutes,
    required int resolutionMinutes,
    required int escalateUnassignedMinutes,
  }) async {
    if (!isVerifiedAdmin) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Administrator privileges are required.',
      );
    }
    final saved = await _gateway.upsertSlaPolicy(
      category: category,
      priority: priority,
      firstResponseMinutes: firstResponseMinutes,
      resolutionMinutes: resolutionMinutes,
      escalateUnassignedMinutes: escalateUnassignedMinutes,
    );
    await loadAdminData(showLoading: false);
    return saved;
  }

  void setAdminPriorityFilter(String? priority) {
    if (_adminPriorityFilter == priority) return;
    _adminPriorityFilter = priority;
    _adminOffset = 0;
    notifyListeners();
    if (isOperationsStaff) unawaited(loadAdminPage(offset: 0));
  }

  void setAdminDepartmentFilter(int? departmentId) {
    if (_adminDepartmentFilter == departmentId) return;
    _adminDepartmentFilter = departmentId;
    _adminOffset = 0;
    notifyListeners();
    if (isOperationsStaff) unawaited(loadAdminPage(offset: 0));
  }

  void setAdminSlaBreachedFilter(bool onlyBreached) {
    if (_adminOnlySlaBreached == onlyBreached) return;
    _adminOnlySlaBreached = onlyBreached;
    _adminOffset = 0;
    notifyListeners();
    if (isOperationsStaff) unawaited(loadAdminPage(offset: 0));
  }

  void setAdminSortBy(String sortBy) {
    if (_adminSortBy == sortBy) return;
    _adminSortBy = sortBy;
    _adminOffset = 0;
    notifyListeners();
    if (isOperationsStaff) unawaited(loadAdminPage(offset: 0));
  }

  /// Updates the cached authenticated profile after a profile edit.
  void updateCurrentProfile(CampusUserProfile profile) {
    _currentProfile = profile;
    notifyListeners();
  }

  /// Clears user, complaint, and admin caches upon sign-out.
  void clearSession() {
    _searchDebounce?.cancel();
    _realtimeRefreshDebounce?.cancel();
    stopRealtimeUpdates();
    _loadIssuesRequest++;
    _adminDataRequest++;
    _adminUsersRequest++;
    _adminPageRequest++;
    _resolutionRequest++;
    _issues = const [];
    _currentProfile = null;
    _notificationPreference = null;
    _isSavingPreferences = false;
    _latestRealtimeEvent = null;
    _recentRealtimeEvents = const [];
    _activeCampus = null;
    _myOrganization = null;
    _allOrganizations = const [];
    _isLoadingCampuses = false;
    _campusesErrorMessage = null;
    _isLoading = false;
    _isSubmitting = false;
    _hasLoaded = false;
    _isUnauthorized = false;
    _errorMessage = null;
    _adminPage = null;
    _adminStats = null;
    _recentAdminIssues = const [];
    _admins = const [];
    _adminUsers = const [];
    _departments = const [];
    _slaPolicies = const [];
    _roleAuditLogs = const [];
    _isLoadingAdmin = false;
    _isLoadingUsers = false;
    _isMutatingAdmin = false;
    _adminOnlyUnassigned = false;
    _adminOnlySlaBreached = false;
    _adminPriorityFilter = null;
    _adminDepartmentFilter = null;
    _adminSortBy = 'newest';
    _adminAssignedFilter = null;
    _adminOffset = 0;
    _adminErrorMessage = null;
    _usersErrorMessage = null;
    _resolutionPage = null;
    _resolutionView = AdminQueueView.open;
    _isLoadingResolution = false;
    _resolutionError = null;
    _searchQuery = '';
    _selectedCategory = null;
    _selectedStatus = null;
    _selectedLocation = null;
    _selectedDateRange = null;
    _sortOrder = IssueSortOrder.newestFirst;
    _visibleCount = pageSize;
    _lastSubmissionFingerprint = null;
    _lastSuccessfulSubmissionAt = null;
    _role = AppRole.student;
    notifyListeners();
  }

  String friendlyErrorMessage(
    Object error, {
    String fallback = 'Something went wrong. Please try again.',
  }) {
    if (error is CampusIssueException) {
      return error.message;
    }
    return _friendlyError(error, fallback: fallback);
  }

  String friendlySubmitError(Object error) {
    return friendlyErrorMessage(
      error,
      fallback: 'Unable to submit complaint right now. Please try again.',
    );
  }

  String _friendlyError(Object error, {required String fallback}) {
    final text = error.toString().toLowerCase();
    if (error is TimeoutException || text.contains('timeout')) {
      return 'The server took too long to respond. Please try again.';
    }
    if (text.contains('socketexception') ||
        text.contains('connection refused') ||
        text.contains('failed host lookup') ||
        text.contains('clientexception') ||
        text.contains('xmlhttprequest error')) {
      return 'Cannot reach the CampusFix server. Make sure the backend is running and try again.';
    }
    return fallback;
  }

  @override
  void dispose() {
    _isDisposed = true;
    _searchDebounce?.cancel();
    _realtimeRefreshDebounce?.cancel();
    _realtimeReconnectTimer?.cancel();
    final sub = _realtimeSubscription;
    _realtimeSubscription = null;
    if (sub != null) {
      unawaited(sub.cancel());
    }
    super.dispose();
  }
}
