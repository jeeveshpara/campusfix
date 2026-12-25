// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:campusfix_client/campusfix_client.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/issue_constants.dart';
import '../media/attachment_picker_helper.dart';
import '../platform/external_link_opener.dart';
import '../theme/design_tokens.dart';
import '../../state/campus_issue_controller.dart';

typedef MediaPickCallback =
    Future<PickedMediaAttachment?> Function({
      required bool allowVideo,
      ImageSource? photoSource,
    });

/// Shared media attachment gallery + upload controls for students (evidence)
/// and operations staff (after-fix resolution proof).
class IssueAttachmentsCard extends StatefulWidget {
  const IssueAttachmentsCard({
    super.key,
    required this.issue,
    required this.attachments,
    required this.controller,
    required this.isAdminWorkspace,
    required this.onChanged,
    this.isLoading = false,
    this.pickMediaOverride,
  });

  final CampusIssue issue;
  final List<IssueAttachment> attachments;
  final CampusIssueController controller;
  final bool isAdminWorkspace;
  final VoidCallback onChanged;
  final bool isLoading;
  final MediaPickCallback? pickMediaOverride;

  @override
  State<IssueAttachmentsCard> createState() => _IssueAttachmentsCardState();
}

class _IssueAttachmentsCardState extends State<IssueAttachmentsCard> {
  bool _uploading = false;
  int? _busyAttachmentId;

  bool get _isOwnerStudent {
    final uid = widget.controller.currentProfile?.authUserId;
    return uid != null && widget.issue.studentId == uid;
  }

  bool get _canStudentUpload {
    return !widget.isAdminWorkspace &&
        _isOwnerStudent &&
        widget.issue.deletedAt == null &&
        widget.issue.status != IssueConstants.statusResolved &&
        widget.attachments.length < IssueConstants.maxAttachmentsPerIssue;
  }

  bool get _canStaffUploadProof {
    return widget.isAdminWorkspace &&
        widget.controller.isOperationsStaff &&
        widget.issue.deletedAt == null &&
        widget.attachments.length < IssueConstants.maxAttachmentsPerIssue;
  }

  bool _canDelete(IssueAttachment att) {
    if (widget.issue.deletedAt != null) return false;
    final uid = widget.controller.currentProfile?.authUserId;
    final role = widget.controller.currentProfile?.role.toUpperCase();
    if (role == 'ADMIN' || role == 'SUPER_ADMIN') return true;
    if (role == 'TECHNICIAN' &&
        att.uploaderId == uid &&
        att.kind == IssueConstants.attachmentKindAdminProof) {
      return true;
    }
    return _isOwnerStudent &&
        att.uploaderId == uid &&
        att.kind == IssueConstants.attachmentKindStudentEvidence &&
        widget.issue.status == IssueConstants.statusPending;
  }

  Future<void> _pickAndUpload({
    required String kind,
    ImageSource? photoSource,
  }) async {
    final issueId = widget.issue.id;
    if (issueId == null || _uploading) return;

    try {
      final picked = widget.pickMediaOverride != null
          ? await widget.pickMediaOverride!(
              allowVideo: true,
              photoSource: photoSource,
            )
          : (photoSource != null
                ? await AttachmentPickerHelper.pickPhotoFromDevice(
                    source: photoSource,
                  )
                : await AttachmentPickerHelper.pickMediaFile(allowVideo: true));

      if (picked == null || !mounted) return;
      setState(() => _uploading = true);

      await widget.controller.uploadAttachment(
        issueId: issueId,
        fileName: picked.fileName,
        mimeType: picked.mimeType,
        bytes: picked.bytes,
        kind: kind,
      );
      if (!mounted) return;
      widget.onChanged();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            kind == IssueConstants.attachmentKindAdminProof
                ? 'After-fix proof "${picked.fileName}" uploaded.'
                : 'Evidence "${picked.fileName}" attached.',
          ),
        ),
      );
    } on FormatException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.controller.friendlyErrorMessage(error)),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _previewAttachment(IssueAttachment attachment) async {
    final attId = attachment.id;
    if (attId == null || _busyAttachmentId != null) return;
    setState(() => _busyAttachmentId = attId);
    try {
      final signedUrl = await widget.controller.fetchAttachmentDownloadUrl(
        attId,
      );
      if (!mounted) return;
      final isImage = attachment.mimeType.startsWith('image/');
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          final theme = Theme.of(dialogContext);
          return AlertDialog(
            title: Text(attachment.fileName, overflow: TextOverflow.ellipsis),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560, maxHeight: 480),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isImage)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: Image.network(
                          signedUrl,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return const SizedBox(
                              height: 180,
                              child: Center(child: CircularProgressIndicator()),
                            );
                          },
                          errorBuilder: (context, error, stack) => Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            color: theme.colorScheme.surfaceContainerHighest,
                            child: const Text(
                              'Unable to render inline image preview. Use the temporary link below.',
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.videocam_rounded,
                              size: 32,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${attachment.mimeType} • '
                                '${AttachmentPickerHelper.formatBytes(attachment.sizeBytes)}',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Temporary Private Download URL (expires in 15 min):',
                      style: theme.textTheme.labelMedium,
                    ),
                    const SizedBox(height: 4),
                    SelectableText(
                      signedUrl,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              OutlinedButton.icon(
                onPressed: () async {
                  final opened = await openExternalUrl(signedUrl);
                  if (!opened && dialogContext.mounted) {
                    await Clipboard.setData(ClipboardData(text: signedUrl));
                    if (!dialogContext.mounted) return;
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Could not launch external viewer — link copied instead.',
                        ),
                      ),
                    );
                  }
                },
                icon: Icon(
                  isImage
                      ? Icons.open_in_new_rounded
                      : Icons.play_circle_outline_rounded,
                  size: 16,
                ),
                label: Text(isImage ? 'Open / Download' : 'Play / Download'),
              ),
              TextButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: signedUrl));
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      const SnackBar(
                        content: Text('Signed download link copied.'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.copy_rounded, size: 16),
                label: const Text('Copy Link'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.controller.friendlyErrorMessage(error)),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _busyAttachmentId = null);
    }
  }

  Future<void> _deleteAttachment(IssueAttachment attachment) async {
    final attId = attachment.id;
    if (attId == null || _busyAttachmentId != null) return;
    setState(() => _busyAttachmentId = attId);
    try {
      await widget.controller.deleteAttachment(attId);
      if (!mounted) return;
      widget.onChanged();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Removed "${attachment.fileName}".')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.controller.friendlyErrorMessage(error)),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _busyAttachmentId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final evidence = widget.attachments
        .where((a) => a.kind == IssueConstants.attachmentKindStudentEvidence)
        .toList();
    final proofs = widget.attachments
        .where((a) => a.kind == IssueConstants.attachmentKindAdminProof)
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.perm_media_outlined,
                  size: 18,
                  color: scheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Media & Proof Attachments (${widget.attachments.length})',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (_uploading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Stored privately in cloud storage and served via short-lived signed URLs.',
              style: theme.textTheme.bodySmall,
            ),
            if (_canStudentUpload || _canStaffUploadProof) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_canStaffUploadProof) ...[
                    FilledButton.tonalIcon(
                      key: const ValueKey('upload-admin-proof-button'),
                      onPressed: _uploading
                          ? null
                          : () => _pickAndUpload(
                              kind: IssueConstants.attachmentKindAdminProof,
                            ),
                      icon: const Icon(Icons.verified_outlined, size: 18),
                      label: const Text('Upload After-Fix Proof'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _uploading
                          ? null
                          : () => _pickAndUpload(
                              kind: IssueConstants.attachmentKindAdminProof,
                              photoSource: ImageSource.camera,
                            ),
                      icon: const Icon(Icons.photo_camera_outlined, size: 18),
                      label: const Text('Capture Proof Photo'),
                    ),
                  ],
                  if (_canStudentUpload) ...[
                    FilledButton.tonalIcon(
                      key: const ValueKey('upload-student-evidence-button'),
                      onPressed: _uploading
                          ? null
                          : () => _pickAndUpload(
                              kind:
                                  IssueConstants.attachmentKindStudentEvidence,
                            ),
                      icon: const Icon(Icons.attach_file_rounded, size: 18),
                      label: const Text('Add Photo / Video'),
                    ),
                  ],
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            if (widget.isLoading && widget.attachments.isEmpty)
              const LinearProgressIndicator()
            else if (widget.attachments.isEmpty)
              Text(
                'No photos or videos attached yet.',
                style: theme.textTheme.bodyMedium,
              )
            else ...[
              if (proofs.isNotEmpty) ...[
                Text(
                  'After-Fix Proof (${proofs.length})',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                for (final att in proofs)
                  _AttachmentTile(
                    attachment: att,
                    isProof: true,
                    busy: _busyAttachmentId == att.id,
                    canDelete: _canDelete(att),
                    onPreview: () => _previewAttachment(att),
                    onDelete: () => _deleteAttachment(att),
                  ),
                if (evidence.isNotEmpty) const SizedBox(height: AppSpacing.md),
              ],
              if (evidence.isNotEmpty) ...[
                Text(
                  'Student Evidence (${evidence.length})',
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 6),
                for (final att in evidence)
                  _AttachmentTile(
                    attachment: att,
                    isProof: false,
                    busy: _busyAttachmentId == att.id,
                    canDelete: _canDelete(att),
                    onPreview: () => _previewAttachment(att),
                    onDelete: () => _deleteAttachment(att),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _AttachmentTile extends StatelessWidget {
  const _AttachmentTile({
    required this.attachment,
    required this.isProof,
    required this.busy,
    required this.canDelete,
    required this.onPreview,
    required this.onDelete,
  });

  final IssueAttachment attachment;
  final bool isProof;
  final bool busy;
  final bool canDelete;
  final VoidCallback onPreview;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isVideo = attachment.mimeType.startsWith('video/');

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isProof
            ? scheme.primaryContainer.withValues(alpha: 0.25)
            : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: isProof
              ? scheme.primary.withValues(alpha: 0.35)
              : scheme.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isVideo ? Icons.videocam_rounded : Icons.image_outlined,
            color: isProof ? scheme.primary : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attachment.fileName,
                  style: theme.textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${AttachmentPickerHelper.formatBytes(attachment.sizeBytes)} • '
                  '${attachment.uploaderName ?? (isProof ? 'Staff' : 'Student')} • '
                  '${IssueConstants.formatTimestamp(attachment.createdAt)}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (busy)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else ...[
            TextButton(
              onPressed: onPreview,
              child: const Text('View'),
            ),
            if (canDelete)
              IconButton(
                tooltip: 'Delete attachment',
                onPressed: onDelete,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: scheme.error,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
