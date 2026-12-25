import 'dart:math';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../auth/campus_fix_auth.dart';
import '../generated/protocol.dart';
import '../notifications/notification_dispatch_service.dart';
import '../organizations/tenant_service.dart';
import 'campus_fix_ops_service.dart';
import 'campus_issue_constants.dart';
import 'campus_issue_validator.dart';

/// Secure media attachment endpoint backed by Serverpod's private CloudStorage
/// (DatabaseCloudStorage locally and GCP signed URLs on Serverpod Cloud).
class AttachmentEndpoint extends Endpoint {
  static final Random _random = Random.secure();

  /// Validates complaint access and file constraints, then returns a short-lived
  /// signed/direct [AttachmentUploadRequest] for `FileUploader`.
  Future<AttachmentUploadRequest> requestUploadUrl(
    Session session,
    int issueId,
    String fileName,
    String mimeType,
    int sizeBytes,
    String kind,
  ) async {
    final userId = requireAuthUserId(session);
    final cleanKind = CampusIssueValidator.requireValidAttachmentKind(kind);
    final cleanMime = CampusIssueValidator.requireValidAttachmentMimeType(
      mimeType,
    );
    final cleanSize = CampusIssueValidator.requireValidAttachmentSize(
      sizeBytes,
      cleanMime,
    );
    final cleanFileName = CampusIssueValidator.requireValidAttachmentFileName(
      fileName,
    );

    final issue = await _requireWritableIssueForKind(
      session,
      issueId: issueId,
      userId: userId,
      kind: cleanKind,
    );

    final existingCount = await IssueAttachment.db.count(
      session,
      where: (t) => t.issueId.equals(issue.id!),
    );
    if (existingCount >= CampusIssueConstants.maxAttachmentsPerIssue) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'A maximum of ${CampusIssueConstants.maxAttachmentsPerIssue} attachments per complaint is allowed.',
      );
    }

    final prefix = CampusIssueValidator.buildAttachmentPrefix(
      issue.id!,
      cleanKind,
    );
    final token = _randomHex(12);
    final now = DateTime.now().toUtc();
    final storagePath =
        '$prefix${now.microsecondsSinceEpoch}_${token}_$cleanFileName';
    final maxBytes = CampusIssueValidator.maxBytesForAttachmentMimeType(
      cleanMime,
    );
    const uploadWindow = Duration(minutes: 10);

    final uploadDescription = await session.storage.createUploadDescription(
      storageId: CampusIssueConstants.attachmentStorageId,
      path: storagePath,
      options: UploadOptions(
        expirationDuration: uploadWindow,
        maxFileSize: maxBytes,
        contentLength: cleanSize,
        preventOverwrite: true,
        metadata: FileMetadata(contentType: cleanMime),
      ),
    );

    return AttachmentUploadRequest(
      storageId: CampusIssueConstants.attachmentStorageId,
      storagePath: storagePath,
      uploadDescription: uploadDescription,
      expiresAt: now.add(uploadWindow),
      maxFileSize: maxBytes,
    );
  }

  /// Verifies that the direct upload finished in cloud storage, persists the
  /// [IssueAttachment] record, and logs an audit entry in complaint history.
  Future<IssueAttachment> confirmUpload(
    Session session,
    int issueId,
    String storagePath,
    String fileName,
    String mimeType,
    int sizeBytes,
    String kind,
  ) async {
    final userId = requireAuthUserId(session);
    final cleanKind = CampusIssueValidator.requireValidAttachmentKind(kind);
    final cleanMime = CampusIssueValidator.requireValidAttachmentMimeType(
      mimeType,
    );
    final cleanSize = CampusIssueValidator.requireValidAttachmentSize(
      sizeBytes,
      cleanMime,
    );
    final cleanFileName = CampusIssueValidator.requireValidAttachmentFileName(
      fileName,
    );
    CampusIssueValidator.requireMatchingAttachmentExtension(
      cleanFileName,
      cleanMime,
    );
    final cleanPath = CampusIssueValidator.requireValidAttachmentStoragePath(
      storagePath,
      issueId: issueId,
      kind: cleanKind,
    );

    final issue = await _requireWritableIssueForKind(
      session,
      issueId: issueId,
      userId: userId,
      kind: cleanKind,
    );

    final existing = await IssueAttachment.db.findFirstRow(
      session,
      where: (t) =>
          t.storageId.equals(CampusIssueConstants.attachmentStorageId) &
          t.storagePath.equals(cleanPath),
    );
    if (existing != null) {
      if (existing.issueId == issue.id && existing.uploaderId == userId) {
        return existing;
      }
      throw CampusIssueException(
        code: 'validation_error',
        message: 'This attachment path is already registered.',
      );
    }

    final existingCount = await IssueAttachment.db.count(
      session,
      where: (t) => t.issueId.equals(issue.id!),
    );
    if (existingCount >= CampusIssueConstants.maxAttachmentsPerIssue) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'A maximum of ${CampusIssueConstants.maxAttachmentsPerIssue} attachments per complaint is allowed.',
      );
    }

    final verified = await session.storage.verifyUpload(
      storageId: CampusIssueConstants.attachmentStorageId,
      path: cleanPath,
    );
    if (!verified) {
      throw CampusIssueException(
        code: 'upload_not_verified',
        message:
            'The uploaded media file could not be verified in storage. Please upload again.',
      );
    }

    final now = DateTime.now().toUtc();
    final uploaderName = await _resolveDisplayName(
      session,
      userId,
      fallback: isSessionStaff(session) ? 'Staff' : 'Student',
    );
    final label = cleanKind == CampusIssueConstants.attachmentKindAdminProof
        ? 'Resolution proof'
        : 'Evidence';

    final saved = await session.db.transaction((transaction) async {
      final attachment = await IssueAttachment.db.insertRow(
        session,
        IssueAttachment(
          issueId: issue.id!,
          uploaderId: userId,
          uploaderName: uploaderName,
          kind: cleanKind,
          storageId: CampusIssueConstants.attachmentStorageId,
          storagePath: cleanPath,
          fileName: cleanFileName,
          mimeType: cleanMime,
          sizeBytes: cleanSize,
          createdAt: now,
        ),
        transaction: transaction,
      );

      issue.updatedAt = now;
      await CampusIssue.db.updateRow(
        session,
        issue,
        columns: (t) => [t.updatedAt],
        transaction: transaction,
      );

      await ComplaintStatusHistory.db.insertRow(
        session,
        ComplaintStatusHistory(
          issueId: issue.id!,
          previousStatus: issue.status,
          newStatus: issue.status,
          updatedBy: userId,
          updatedByName: uploaderName,
          remarks: '$label attached: $cleanFileName',
          changedAt: now,
        ),
        transaction: transaction,
      );

      return attachment;
    });

    await NotificationDispatchService.notifyIssueChange(
      session,
      eventType: 'ATTACHMENT_ADDED',
      issue: issue,
      summary: '$label attached to Complaint #${issue.id}: $cleanFileName',
      actorUserId: userId,
      actorDisplayName: uploaderName,
      sendExternalNotifications:
          cleanKind == CampusIssueConstants.attachmentKindAdminProof,
    );
    return saved;
  }

  /// Lists attachments for [issueId] when the caller is allowed to view it.
  Future<List<IssueAttachment>> listForIssue(
    Session session,
    int issueId,
  ) async {
    final userId = requireAuthUserId(session);
    await _requireReadableIssue(session, issueId: issueId, userId: userId);
    return IssueAttachment.db.find(
      session,
      where: (t) => t.issueId.equals(issueId),
      orderBy: (t) => t.createdAt,
    );
  }

  /// Returns a temporary signed/authorized download URL for [attachmentId].
  Future<String> getDownloadUrl(
    Session session,
    int attachmentId,
  ) async {
    final userId = requireAuthUserId(session);
    final attachment = await IssueAttachment.db.findById(session, attachmentId);
    if (attachment == null) {
      throw CampusIssueException(
        code: 'not_found',
        message: 'Attachment #$attachmentId was not found.',
      );
    }

    await _requireReadableIssue(
      session,
      issueId: attachment.issueId,
      userId: userId,
    );

    final uri = await session.storage.temporaryDownloadUrl(
      storageId: attachment.storageId,
      path: attachment.storagePath,
      options: TemporaryDownloadUrlOptions(
        expirationDuration: const Duration(minutes: 15),
        downloadFileName: attachment.fileName,
        contentType: attachment.mimeType,
      ),
    );
    return uri.toString();
  }

  /// Removes [attachmentId] from cloud storage and database when permitted.
  Future<bool> deleteAttachment(
    Session session,
    int attachmentId,
  ) async {
    final userId = requireAuthUserId(session);
    final attachment = await IssueAttachment.db.findById(session, attachmentId);
    if (attachment == null) {
      throw CampusIssueException(
        code: 'not_found',
        message: 'Attachment #$attachmentId was not found.',
      );
    }

    final issue = await _requireReadableIssue(
      session,
      issueId: attachment.issueId,
      userId: userId,
    );
    if (issue.deletedAt != null) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Complaint #${issue.id} is archived and its attachments cannot be deleted.',
      );
    }

    final isAdmin = isSessionAdmin(session);
    final isOwnStaffUpload =
        isSessionTechnician(session) &&
        attachment.uploaderId == userId &&
        (attachment.kind == CampusIssueConstants.attachmentKindAdminProof ||
            attachment.kind ==
                CampusIssueConstants.attachmentKindStudentEvidence);
    final isPendingStudentOwner =
        issue.studentId == userId &&
        attachment.uploaderId == userId &&
        attachment.kind == CampusIssueConstants.attachmentKindStudentEvidence &&
        issue.status == CampusIssueConstants.statusPending;

    if (!isAdmin && !isOwnStaffUpload && !isPendingStudentOwner) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'You do not have permission to delete this attachment.',
      );
    }

    try {
      await session.storage.deleteFile(
        storageId: attachment.storageId,
        path: attachment.storagePath,
      );
    } on CloudStorageFileNotFoundException {
      // File may already be missing from storage; proceed with DB cleanup.
    }

    final now = DateTime.now().toUtc();
    final actorName = await _resolveDisplayName(
      session,
      userId,
      fallback: isSessionStaff(session) ? 'Staff' : 'Student',
    );

    await session.db.transaction((transaction) async {
      await IssueAttachment.db.deleteRow(
        session,
        attachment,
        transaction: transaction,
      );
      issue.updatedAt = now;
      await CampusIssue.db.updateRow(
        session,
        issue,
        columns: (t) => [t.updatedAt],
        transaction: transaction,
      );
      await ComplaintStatusHistory.db.insertRow(
        session,
        ComplaintStatusHistory(
          issueId: issue.id!,
          previousStatus: issue.status,
          newStatus: issue.status,
          updatedBy: userId,
          updatedByName: actorName,
          remarks: 'Removed attachment: ${attachment.fileName}',
          changedAt: now,
        ),
        transaction: transaction,
      );
    });

    await NotificationDispatchService.notifyIssueChange(
      session,
      eventType: 'ATTACHMENT_REMOVED',
      issue: issue,
      summary:
          'Attachment removed from Complaint #${issue.id}: ${attachment.fileName}',
      actorUserId: userId,
      actorDisplayName: actorName,
      sendExternalNotifications: false,
    );
    return true;
  }

  Future<CampusIssue> _requireReadableIssue(
    Session session, {
    required int issueId,
    required UuidValue userId,
  }) async {
    final callerOrgId = (await TenantService.requireCallerMembership(
      session,
      userId,
    )).organization.id!;
    final issue = await CampusIssue.db.findById(session, issueId);
    if (issue == null ||
        (issue.deletedAt != null && !isSessionAdmin(session))) {
      throw CampusIssueException(
        code: 'not_found',
        message: 'Complaint #$issueId was not found.',
      );
    }
    if (issue.organizationId != callerOrgId) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'You do not have permission to access this complaint.',
      );
    }

    final isAdmin = isSessionAdmin(session);
    final canTech =
        isSessionTechnician(session) &&
        await CampusFixOpsService.canTechnicianAccessIssue(
          session,
          userId,
          issue,
        );
    if (!isAdmin && !canTech && issue.studentId != userId) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'You do not have permission to access this complaint.',
      );
    }
    return issue;
  }

  Future<CampusIssue> _requireWritableIssueForKind(
    Session session, {
    required int issueId,
    required UuidValue userId,
    required String kind,
  }) async {
    final issue = await _requireReadableIssue(
      session,
      issueId: issueId,
      userId: userId,
    );
    if (issue.deletedAt != null) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Complaint #$issueId is archived and cannot be modified.',
      );
    }

    final isAdmin = isSessionAdmin(session);
    final isTech =
        isSessionTechnician(session) &&
        await CampusFixOpsService.canTechnicianAccessIssue(
          session,
          userId,
          issue,
        );
    final isStaff = isAdmin || isTech;

    if (kind == CampusIssueConstants.attachmentKindAdminProof && !isStaff) {
      throw CampusIssueException(
        code: 'forbidden',
        message:
            'Only administrators or assigned technicians can attach resolution proof.',
      );
    }

    if (kind == CampusIssueConstants.attachmentKindStudentEvidence) {
      if (!isStaff && issue.studentId != userId) {
        throw CampusIssueException(
          code: 'forbidden',
          message: 'You can only attach evidence to your own complaints.',
        );
      }
      if (!isStaff && issue.status == CampusIssueConstants.statusResolved) {
        throw CampusIssueException(
          code: 'validation_error',
          message:
              'Cannot add student evidence to a resolved complaint. Reopen the ticket if needed.',
        );
      }
    }

    return issue;
  }

  Future<String> _resolveDisplayName(
    Session session,
    UuidValue authUserId, {
    String fallback = 'User',
  }) async {
    final profile = await AuthServices.instance.userProfiles
        .maybeFindUserProfileByUserId(session, authUserId);
    final fullName = profile?.fullName?.trim();
    if (fullName != null && fullName.isNotEmpty) return fullName;
    final userName = profile?.userName?.trim();
    if (userName != null && userName.isNotEmpty) return userName;
    return fallback;
  }

  String _randomHex(int length) {
    const chars = '0123456789abcdef';
    return List.generate(
      length,
      (_) => chars[_random.nextInt(chars.length)],
    ).join();
  }
}
