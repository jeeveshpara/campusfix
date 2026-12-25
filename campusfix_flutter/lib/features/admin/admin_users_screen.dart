// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:campusfix_client/campusfix_client.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/workspace_heading.dart';
import '../../state/campus_issue_controller.dart';

/// Admin directory screen listing registered students and administrators,
/// with role assignment controls (`ADMIN` promotion and `SUPER_ADMIN`
/// governance).
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key, required this.controller});

  final CampusIssueController controller;

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _searchController = TextEditingController();
  String? _roleFilter;
  bool _onlyBlocked = false;
  String _searchQuery = '';
  UuidValue? _updatingUserId;
  bool _showAuditLog = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          widget.controller.isVerifiedAdmin &&
          widget.controller.adminUsers.isEmpty &&
          !widget.controller.isLoadingUsers) {
        widget.controller.loadAdminUsers();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CampusUserProfile> _filteredUsers(List<CampusUserProfile> users) {
    final q = _searchQuery.trim().toLowerCase();
    return users.where((user) {
      if (_onlyBlocked && !user.isBlocked) {
        return false;
      }
      if (_roleFilter == 'ADMIN_OR_SUPER') {
        final r = user.role.toUpperCase();
        if (r != 'ADMIN' && r != 'SUPER_ADMIN') return false;
      } else if (_roleFilter != null &&
          user.role.toUpperCase() != _roleFilter) {
        return false;
      }
      if (q.isNotEmpty) {
        final nameMatch = user.fullName?.toLowerCase().contains(q) ?? false;
        final emailMatch = user.email?.toLowerCase().contains(q) ?? false;
        if (!nameMatch && !emailMatch) return false;
      }
      return true;
    }).toList();
  }

  Future<void> _confirmAndChangeRole(
    CampusUserProfile user,
    String nextRole,
  ) async {
    if (_updatingUserId != null) return;
    final displayName = (user.fullName?.trim().isNotEmpty ?? false)
        ? user.fullName!.trim()
        : (user.email?.trim().isNotEmpty ?? false)
        ? user.email!.trim()
        : 'this user';

    final nextLabel = _roleDisplayLabel(nextRole);
    final actionVerb = nextRole == 'STUDENT' ? 'Demote' : 'Assign';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$actionVerb $nextLabel Role'),
        content: Text(
          nextRole == 'STUDENT'
              ? 'Change $displayName from ${_roleDisplayLabel(user.role)} to Student? Their active sessions will be signed out.'
              : nextRole == 'SUPER_ADMIN'
              ? 'Grant SuperAdmin privileges to $displayName? They will have full authority over all admins, students, and complaints.'
              : 'Assign Administrator privileges to $displayName? They will gain access to the Admin dashboard, user directory, and complaint management.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Confirm $nextLabel'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _updatingUserId = user.authUserId);
    try {
      await widget.controller.assignUserRole(user.authUserId, nextRole);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text('$displayName is now $nextLabel.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            widget.controller.friendlyErrorMessage(
              error,
              fallback: 'Unable to update user role.',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _updatingUserId = null);
      }
    }
  }

  Future<void> _confirmAndToggleBlock(CampusUserProfile user) async {
    if (_updatingUserId != null) return;
    final displayName = _displayName(user);
    final nextBlocked = !user.isBlocked;

    final result = await showDialog<({bool confirmed, String reason})>(
      context: context,
      builder: (_) => _SuspendUserDialog(
        displayName: displayName,
        nextBlocked: nextBlocked,
      ),
    );
    if (result == null || !result.confirmed || !mounted) return;
    final reason = result.reason;

    setState(() => _updatingUserId = user.authUserId);
    try {
      await widget.controller.setUserBlocked(
        user.authUserId,
        nextBlocked,
        reason: reason.isEmpty ? null : reason,
      );
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            nextBlocked
                ? '$displayName has been suspended.'
                : '$displayName has been unblocked.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text(widget.controller.friendlyErrorMessage(error)),
        ),
      );
    } finally {
      if (mounted) setState(() => _updatingUserId = null);
    }
  }

  Future<void> _updateDepartment(
    CampusUserProfile user,
    int? departmentId,
  ) async {
    if (_updatingUserId != null) return;
    setState(() => _updatingUserId = user.authUserId);
    try {
      await widget.controller.setUserDepartment(user.authUserId, departmentId);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text('Updated department for ${_displayName(user)}.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.controller.friendlyErrorMessage(error))),
      );
    } finally {
      if (mounted) setState(() => _updatingUserId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final users = controller.adminUsers;
    final filtered = _filteredUsers(users);

    final totalUsers = users.length;
    final studentCount = users
        .where((u) => u.role.toUpperCase() == 'STUDENT')
        .length;
    final adminCount = users.where((u) {
      final r = u.role.toUpperCase();
      return r == 'ADMIN' || r == 'SUPER_ADMIN';
    }).length;
    final superAdminCount = users
        .where((u) => u.role.toUpperCase() == 'SUPER_ADMIN')
        .length;

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return RefreshIndicator(
      onRefresh: () => controller.loadAdminUsers(showLoading: false),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              WorkspaceHeading(
                section: 'Access control',
                title: 'Users & Administrators',
                description:
                    'Manage students, technicians, departments, and admin governance.',
                action: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () =>
                          setState(() => _showAuditLog = !_showAuditLog),
                      icon: const Icon(Icons.policy_outlined, size: 18),
                      label: Text(
                        _showAuditLog ? 'Hide Audit Log' : 'Audit Log',
                      ),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: controller.isLoadingUsers
                          ? null
                          : () => controller.loadAdminUsers(),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Refresh Users'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 780
                      ? 3
                      : constraints.maxWidth >= 500
                      ? 2
                      : 1;
                  const spacing = 12.0;
                  final itemWidth =
                      (constraints.maxWidth - (columns - 1) * spacing) /
                      columns;
                  final cards = [
                    StatCard(
                      label: 'Total Registered',
                      value: '$totalUsers',
                      icon: Icons.groups_rounded,
                      accentColor: scheme.primary,
                      subtitle: 'All CampusFix accounts',
                      onTap: () => setState(() {
                        _roleFilter = null;
                        _onlyBlocked = false;
                      }),
                    ),
                    StatCard(
                      label: 'Registered Students',
                      value: '$studentCount',
                      icon: Icons.school_rounded,
                      accentColor: scheme.tertiary,
                      subtitle: 'Student reporters',
                      onTap: () => setState(() {
                        _roleFilter = 'STUDENT';
                        _onlyBlocked = false;
                      }),
                    ),
                    StatCard(
                      label: 'Administrators',
                      value: '$adminCount',
                      icon: Icons.admin_panel_settings_rounded,
                      accentColor: scheme.secondary,
                      subtitle: superAdminCount == 1
                          ? 'Includes 1 SuperAdmin'
                          : 'Includes $superAdminCount SuperAdmins',
                      onTap: () => setState(() {
                        _roleFilter = 'ADMIN_OR_SUPER';
                        _onlyBlocked = false;
                      }),
                    ),
                  ];
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final card in cards)
                        SizedBox(width: itemWidth, child: card),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search users by name or email...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _searchQuery.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear search',
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                ),
                        ),
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            FilterChip(
                              label: const Text('All Users'),
                              selected: _roleFilter == null && !_onlyBlocked,
                              onSelected: (_) => setState(() {
                                _roleFilter = null;
                                _onlyBlocked = false;
                              }),
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              avatar: const Icon(
                                Icons.school_outlined,
                                size: 16,
                              ),
                              label: const Text('Students'),
                              selected: _roleFilter == 'STUDENT',
                              onSelected: (_) => setState(
                                () => _roleFilter = _roleFilter == 'STUDENT'
                                    ? null
                                    : 'STUDENT',
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              avatar: const Icon(
                                Icons.engineering_outlined,
                                size: 16,
                              ),
                              label: const Text('Technicians'),
                              selected: _roleFilter == 'TECHNICIAN',
                              onSelected: (_) => setState(
                                () => _roleFilter = _roleFilter == 'TECHNICIAN'
                                    ? null
                                    : 'TECHNICIAN',
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              avatar: const Icon(
                                Icons.admin_panel_settings_outlined,
                                size: 16,
                              ),
                              label: const Text('Admins'),
                              selected: _roleFilter == 'ADMIN',
                              onSelected: (_) => setState(
                                () => _roleFilter = _roleFilter == 'ADMIN'
                                    ? null
                                    : 'ADMIN',
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              avatar: const Icon(
                                Icons.workspace_premium_outlined,
                                size: 16,
                              ),
                              label: const Text('SuperAdmins'),
                              selected: _roleFilter == 'SUPER_ADMIN',
                              onSelected: (_) => setState(
                                () => _roleFilter = _roleFilter == 'SUPER_ADMIN'
                                    ? null
                                    : 'SUPER_ADMIN',
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              avatar: const Icon(
                                Icons.block_rounded,
                                size: 16,
                              ),
                              label: const Text('Suspended Only'),
                              selected: _onlyBlocked,
                              onSelected: (_) =>
                                  setState(() => _onlyBlocked = !_onlyBlocked),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (_showAuditLog) ...[
                _GovernanceAuditCard(logs: controller.roleAuditLogs),
                const SizedBox(height: AppSpacing.md),
              ],
              if (controller.isLoadingUsers && users.isEmpty)
                const LoadingView(message: 'Loading registered users...')
              else if (controller.usersErrorMessage != null && users.isEmpty)
                ErrorStateView(
                  message: controller.usersErrorMessage!,
                  onRetry: controller.loadAdminUsers,
                )
              else if (filtered.isEmpty)
                EmptyStateView(
                  icon: Icons.person_search_rounded,
                  title: 'No matching users',
                  message: users.isEmpty
                      ? 'No registered accounts were found.'
                      : 'Try clearing the role filter or search query.',
                  actionLabel:
                      (_roleFilter != null ||
                          _onlyBlocked ||
                          _searchQuery.isNotEmpty)
                      ? 'Clear filters'
                      : null,
                  onAction:
                      (_roleFilter != null ||
                          _onlyBlocked ||
                          _searchQuery.isNotEmpty)
                      ? () {
                          _searchController.clear();
                          setState(() {
                            _roleFilter = null;
                            _onlyBlocked = false;
                            _searchQuery = '';
                          });
                        }
                      : null,
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 780) {
                      return _DesktopUsersTable(
                        users: filtered,
                        departments: controller.departments,
                        currentUserId: controller.currentProfile?.authUserId,
                        isCallerSuperAdmin: controller.isSuperAdmin,
                        updatingUserId: _updatingUserId,
                        onChangeRole: _confirmAndChangeRole,
                        onToggleBlock: _confirmAndToggleBlock,
                        onChangeDepartment: _updateDepartment,
                      );
                    }
                    return Column(
                      children: [
                        for (final user in filtered) ...[
                          _MobileUserCard(
                            user: user,
                            departments: controller.departments,
                            isCurrentUser:
                                user.authUserId ==
                                controller.currentProfile?.authUserId,
                            isCallerSuperAdmin: controller.isSuperAdmin,
                            isUpdating: _updatingUserId == user.authUserId,
                            onChangeRole: _confirmAndChangeRole,
                            onToggleBlock: _confirmAndToggleBlock,
                            onChangeDepartment: _updateDepartment,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopUsersTable extends StatelessWidget {
  const _DesktopUsersTable({
    required this.users,
    required this.departments,
    required this.currentUserId,
    required this.isCallerSuperAdmin,
    required this.updatingUserId,
    required this.onChangeRole,
    required this.onToggleBlock,
    required this.onChangeDepartment,
  });

  final List<CampusUserProfile> users;
  final List<CampusDepartment> departments;
  final UuidValue? currentUserId;
  final bool isCallerSuperAdmin;
  final UuidValue? updatingUserId;
  final Future<void> Function(CampusUserProfile user, String nextRole)
  onChangeRole;
  final Future<void> Function(CampusUserProfile user) onToggleBlock;
  final Future<void> Function(CampusUserProfile user, int? departmentId)
  onChangeDepartment;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          horizontalMargin: 16,
          columnSpacing: 16,
          dataRowMinHeight: 56,
          dataRowMaxHeight: double.infinity,
          columns: const [
            DataColumn(label: Text('User')),
            DataColumn(label: Text('Email')),
            DataColumn(label: Text('Role')),
            DataColumn(label: Text('Department')),
            DataColumn(label: Text('Actions')),
          ],
          rows: [
            for (final user in users)
              DataRow(
                cells: [
                  DataCell(
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 170),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              _displayName(user),
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (user.authUserId == currentUserId) ...[
                            const SizedBox(width: 6),
                            const _YouChip(),
                          ],
                          if (user.isBlocked) ...[
                            const SizedBox(width: 6),
                            const _BlockedChip(),
                          ],
                        ],
                      ),
                    ),
                  ),
                  DataCell(
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 190),
                      child: Text(
                        user.email?.trim() ?? 'No email',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  DataCell(_RoleBadge(role: user.role)),
                  DataCell(
                    _DepartmentSelector(
                      user: user,
                      departments: departments,
                      isEnabled:
                          updatingUserId == null &&
                          (isCallerSuperAdmin ||
                              user.role.toUpperCase() != 'SUPER_ADMIN'),
                      onChanged: (deptId) => onChangeDepartment(user, deptId),
                    ),
                  ),
                  DataCell(
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: _UserRoleActions(
                          user: user,
                          isCurrentUser: user.authUserId == currentUserId,
                          isCallerSuperAdmin: isCallerSuperAdmin,
                          isUpdating: updatingUserId == user.authUserId,
                          onChangeRole: onChangeRole,
                          onToggleBlock: onToggleBlock,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _MobileUserCard extends StatelessWidget {
  const _MobileUserCard({
    required this.user,
    required this.departments,
    required this.isCurrentUser,
    required this.isCallerSuperAdmin,
    required this.isUpdating,
    required this.onChangeRole,
    required this.onToggleBlock,
    required this.onChangeDepartment,
  });

  final CampusUserProfile user;
  final List<CampusDepartment> departments;
  final bool isCurrentUser;
  final bool isCallerSuperAdmin;
  final bool isUpdating;
  final Future<void> Function(CampusUserProfile user, String nextRole)
  onChangeRole;
  final Future<void> Function(CampusUserProfile user) onToggleBlock;
  final Future<void> Function(CampusUserProfile user, int? departmentId)
  onChangeDepartment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        _displayName(user),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (isCurrentUser) const _YouChip(),
                      if (user.isBlocked) const _BlockedChip(),
                    ],
                  ),
                ),
                _RoleBadge(role: user.role),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              user.email?.trim() ?? 'No email address',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Joined ${IssueConstants.formatTimestamp(user.createdAt)}',
              style: theme.textTheme.bodySmall,
            ),
            if (departments.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              _DepartmentSelector(
                user: user,
                departments: departments,
                isEnabled:
                    !isUpdating &&
                    (isCallerSuperAdmin ||
                        user.role.toUpperCase() != 'SUPER_ADMIN'),
                onChanged: (deptId) => onChangeDepartment(user, deptId),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            _UserRoleActions(
              user: user,
              isCurrentUser: isCurrentUser,
              isCallerSuperAdmin: isCallerSuperAdmin,
              isUpdating: isUpdating,
              onChangeRole: onChangeRole,
              onToggleBlock: onToggleBlock,
            ),
          ],
        ),
      ),
    );
  }
}

class _UserRoleActions extends StatelessWidget {
  const _UserRoleActions({
    required this.user,
    required this.isCurrentUser,
    required this.isCallerSuperAdmin,
    required this.isUpdating,
    required this.onChangeRole,
    required this.onToggleBlock,
  });

  final CampusUserProfile user;
  final bool isCurrentUser;
  final bool isCallerSuperAdmin;
  final bool isUpdating;
  final Future<void> Function(CampusUserProfile user, String nextRole)
  onChangeRole;
  final Future<void> Function(CampusUserProfile user) onToggleBlock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final role = user.role.toUpperCase();

    if (isUpdating) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    if (isCurrentUser) {
      return Text(
        'Signed in',
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    if (role == 'SUPER_ADMIN' && !isCallerSuperAdmin) {
      return Text(
        'Protected',
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    final blockButton = TextButton.icon(
      onPressed: () => onToggleBlock(user),
      icon: Icon(
        user.isBlocked ? Icons.lock_open_rounded : Icons.block_rounded,
        size: 16,
        color: user.isBlocked
            ? theme.colorScheme.primary
            : theme.colorScheme.error,
      ),
      label: Text(
        user.isBlocked ? 'Unblock' : 'Suspend',
        style: TextStyle(
          color: user.isBlocked
              ? theme.colorScheme.primary
              : theme.colorScheme.error,
        ),
      ),
    );

    if (role == 'STUDENT') {
      return Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          FilledButton.tonalIcon(
            onPressed: () => onChangeRole(user, 'ADMIN'),
            icon: const Icon(Icons.admin_panel_settings_outlined, size: 16),
            label: const Text('Make Admin'),
          ),
          OutlinedButton.icon(
            onPressed: () => onChangeRole(user, 'TECHNICIAN'),
            icon: const Icon(Icons.engineering_outlined, size: 16),
            label: const Text('Make Technician'),
          ),
          if (isCallerSuperAdmin)
            OutlinedButton.icon(
              onPressed: () => onChangeRole(user, 'SUPER_ADMIN'),
              icon: const Icon(Icons.workspace_premium_outlined, size: 16),
              label: const Text('Make SuperAdmin'),
            ),
          blockButton,
        ],
      );
    }

    if (role == 'TECHNICIAN') {
      return Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          FilledButton.tonalIcon(
            onPressed: () => onChangeRole(user, 'ADMIN'),
            icon: const Icon(Icons.admin_panel_settings_outlined, size: 16),
            label: const Text('Make Admin'),
          ),
          if (isCallerSuperAdmin)
            OutlinedButton.icon(
              onPressed: () => onChangeRole(user, 'SUPER_ADMIN'),
              icon: const Icon(Icons.workspace_premium_outlined, size: 16),
              label: const Text('Make SuperAdmin'),
            ),
          TextButton.icon(
            onPressed: () => onChangeRole(user, 'STUDENT'),
            icon: const Icon(Icons.person_remove_outlined, size: 16),
            label: const Text('Make Student'),
          ),
          blockButton,
        ],
      );
    }

    if (role == 'ADMIN') {
      return Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          if (isCallerSuperAdmin)
            OutlinedButton.icon(
              onPressed: () => onChangeRole(user, 'SUPER_ADMIN'),
              icon: const Icon(Icons.workspace_premium_outlined, size: 16),
              label: const Text('Make SuperAdmin'),
            ),
          OutlinedButton.icon(
            onPressed: () => onChangeRole(user, 'TECHNICIAN'),
            icon: const Icon(Icons.engineering_outlined, size: 16),
            label: const Text('Make Technician'),
          ),
          TextButton.icon(
            onPressed: () => onChangeRole(user, 'STUDENT'),
            icon: const Icon(Icons.person_remove_outlined, size: 16),
            label: const Text('Make Student'),
          ),
          blockButton,
        ],
      );
    }

    // SUPER_ADMIN (caller is SUPER_ADMIN)
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        OutlinedButton.icon(
          onPressed: () => onChangeRole(user, 'ADMIN'),
          icon: const Icon(Icons.shield_outlined, size: 16),
          label: const Text('Make Admin'),
        ),
        OutlinedButton.icon(
          onPressed: () => onChangeRole(user, 'TECHNICIAN'),
          icon: const Icon(Icons.engineering_outlined, size: 16),
          label: const Text('Make Technician'),
        ),
        TextButton.icon(
          onPressed: () => onChangeRole(user, 'STUDENT'),
          icon: const Icon(Icons.person_remove_outlined, size: 16),
          label: const Text('Make Student'),
        ),
        blockButton,
      ],
    );
  }
}

class _DepartmentSelector extends StatelessWidget {
  const _DepartmentSelector({
    required this.user,
    required this.departments,
    required this.isEnabled,
    required this.onChanged,
  });

  final CampusUserProfile user;
  final List<CampusDepartment> departments;
  final bool isEnabled;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final role = user.role.toUpperCase();
    if (role == 'STUDENT' || departments.isEmpty) {
      return Text(
        user.departmentName ?? '—',
        style: Theme.of(context).textTheme.bodySmall,
      );
    }
    return DropdownButton<int?>(
      value: departments.any((d) => d.id == user.departmentId)
          ? user.departmentId
          : null,
      underline: const SizedBox.shrink(),
      isDense: true,
      hint: const Text('Unassigned'),
      items: [
        const DropdownMenuItem<int?>(
          value: null,
          child: Text('Unassigned'),
        ),
        for (final dept in departments)
          if (dept.id != null)
            DropdownMenuItem<int?>(
              value: dept.id,
              child: Text(dept.name),
            ),
      ],
      onChanged: isEnabled ? onChanged : null,
    );
  }
}

class _GovernanceAuditCard extends StatefulWidget {
  const _GovernanceAuditCard({required this.logs});

  final List<RoleAuditLog> logs;

  @override
  State<_GovernanceAuditCard> createState() => _GovernanceAuditCardState();
}

class _GovernanceAuditCardState extends State<_GovernanceAuditCard> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final logs = widget.logs;
    final visibleLogs = _showAll ? logs : logs.take(15).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Immutable Governance Audit Log',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (logs.length > 15)
                  TextButton(
                    onPressed: () => setState(() => _showAll = !_showAll),
                    child: Text(
                      _showAll ? 'Show recent 15' : 'Show all (${logs.length})',
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            if (visibleLogs.isEmpty)
              Text(
                'No governance audit entries recorded yet.',
                style: theme.textTheme.bodySmall,
              )
            else
              for (final log in visibleLogs)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    '${IssueConstants.formatTimestamp(log.createdAt)} • '
                    '${log.actorDisplayName} → ${log.targetDisplayName}: '
                    '${log.action} (${log.previousValue ?? '—'} → ${log.newValue ?? '—'})'
                    '${log.reason != null ? ' — ${log.reason}' : ''}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _SuspendUserDialog extends StatefulWidget {
  const _SuspendUserDialog({
    required this.displayName,
    required this.nextBlocked,
  });

  final String displayName;
  final bool nextBlocked;

  @override
  State<_SuspendUserDialog> createState() => _SuspendUserDialogState();
}

class _SuspendUserDialogState extends State<_SuspendUserDialog> {
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.nextBlocked ? 'Suspend User' : 'Unblock User'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.nextBlocked
                ? 'Suspend ${widget.displayName}? Active sessions will be revoked immediately.'
                : 'Restore access for ${widget.displayName}?',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _reasonController,
            decoration: const InputDecoration(
              labelText: 'Audit reason (optional)',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(
            context,
          ).pop((confirmed: true, reason: _reasonController.text.trim())),
          child: Text(widget.nextBlocked ? 'Suspend' : 'Unblock'),
        ),
      ],
    );
  }
}

class _BlockedChip extends StatelessWidget {
  const _BlockedChip();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        'Suspended',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: scheme.onErrorContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role});

  final String role;

  @override
  Widget build(BuildContext context) {
    final normalized = role.toUpperCase();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final (label, icon, bg, fg) = switch (normalized) {
      'SUPER_ADMIN' => (
        'SuperAdmin',
        Icons.workspace_premium_rounded,
        isDark ? const Color(0xFF78350F) : const Color(0xFFFEF3C7),
        isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
      ),
      'ADMIN' => (
        'Admin',
        Icons.admin_panel_settings_rounded,
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      'TECHNICIAN' => (
        'Technician',
        Icons.engineering_rounded,
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      _ => (
        'Student',
        Icons.school_rounded,
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _YouChip extends StatelessWidget {
  const _YouChip();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        'You',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

String _displayName(CampusUserProfile user) {
  final fullName = user.fullName?.trim();
  if (fullName != null && fullName.isNotEmpty) return fullName;
  final email = user.email?.trim();
  if (email != null && email.isNotEmpty) {
    final at = email.indexOf('@');
    if (at > 0) return email.substring(0, at);
    return email;
  }
  return 'Registered User';
}

String _roleDisplayLabel(String role) => switch (role.toUpperCase()) {
  'SUPER_ADMIN' => 'SuperAdmin',
  'ADMIN' => 'Admin',
  'TECHNICIAN' => 'Technician',
  _ => 'Student',
};
