// ignore: deprecated_member_use
import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:campusfix_client/campusfix_client.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/media/attachment_picker_helper.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/issue_attachments_card.dart';
import '../../core/widgets/workspace_heading.dart';
import '../../state/campus_issue_controller.dart';

/// Complaint submission screen with building/location, optional room number,
/// duplicate-submit protection, and real compressed media attachment uploads.
class SubmitIssueScreen extends StatefulWidget {
  const SubmitIssueScreen({
    super.key,
    required this.controller,
    this.onSubmitted,
    this.pickMediaOverride,
  });

  final CampusIssueController controller;
  final ValueChanged<CampusIssue>? onSubmitted;
  final MediaPickCallback? pickMediaOverride;

  @override
  State<SubmitIssueScreen> createState() => _SubmitIssueScreenState();
}

class _SubmitIssueScreenState extends State<SubmitIssueScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _buildingController = TextEditingController();
  final _roomController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedCategory = IssueConstants.categories.first;
  String _selectedPriority = IssueConstants.priorityMedium;
  bool _localSubmitting = false;
  Timer? _hintDebounce;
  List<SimilarIssueHint> _similarHints = const [];
  final Set<int> _upvotedHintIds = <int>{};
  final List<PickedMediaAttachment> _pendingAttachments = [];

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_scheduleDuplicateCheck);
    _buildingController.addListener(_scheduleDuplicateCheck);
  }

  @override
  void dispose() {
    _hintDebounce?.cancel();
    _titleController.removeListener(_scheduleDuplicateCheck);
    _buildingController.removeListener(_scheduleDuplicateCheck);
    _titleController.dispose();
    _buildingController.dispose();
    _roomController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _scheduleDuplicateCheck() {
    _hintDebounce?.cancel();
    final title = _titleController.text.trim();
    final location = _buildingController.text.trim();
    if (title.length < 4 && location.length < 3) {
      if (_similarHints.isNotEmpty) {
        setState(() => _similarHints = const []);
      }
      return;
    }
    _hintDebounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        final hints = await widget.controller.findSimilarIssues(
          title,
          location,
        );
        if (!mounted) return;
        setState(() => _similarHints = hints);
      } catch (_) {
        // Non-blocking hint lookup.
      }
    });
  }

  Future<void> _upvoteHint(SimilarIssueHint hint) async {
    try {
      final updated = await widget.controller.toggleUpvote(hint.issueId);
      if (!mounted) return;
      setState(() {
        if (_upvotedHintIds.contains(hint.issueId)) {
          _upvotedHintIds.remove(hint.issueId);
        } else {
          _upvotedHintIds.add(hint.issueId);
        }
        _similarHints = _similarHints
            .map(
              (h) => h.issueId == hint.issueId
                  ? SimilarIssueHint(
                      issueId: h.issueId,
                      title: h.title,
                      location: h.location,
                      status: h.status,
                      upvoteCount: updated.upvoteCount ?? h.upvoteCount,
                      createdAt: h.createdAt,
                    )
                  : h,
            )
            .toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Updated vote for #${hint.issueId} (${updated.upvoteCount ?? 0} total).',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.controller.friendlyErrorMessage(error)),
        ),
      );
    }
  }

  Future<void> _pickPendingMedia({ImageSource? photoSource}) async {
    if (_pendingAttachments.length >=
        IssueConstants.maxAttachmentsPerSubmission) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Maximum ${IssueConstants.maxAttachmentsPerSubmission} files can be attached during submission.',
          ),
        ),
      );
      return;
    }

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
      setState(() => _pendingAttachments.add(picked));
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
          content: Text('Could not pick attachment: $error'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _submit() async {
    if (_localSubmitting || widget.controller.isSubmitting) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _localSubmitting = true);
    try {
      final created = await widget.controller.submitIssue(
        title: _titleController.text,
        description: _descriptionController.text,
        category: _selectedCategory,
        location: _buildingController.text,
        roomNumber: _roomController.text,
        priority: _selectedPriority,
      );

      if (!mounted || created == null) return;

      var uploadedCount = 0;
      var failedUploads = 0;
      if (_pendingAttachments.isNotEmpty && created.id != null) {
        for (final media in _pendingAttachments) {
          try {
            await widget.controller.uploadAttachment(
              issueId: created.id!,
              fileName: media.fileName,
              mimeType: media.mimeType,
              bytes: media.bytes,
              kind: IssueConstants.attachmentKindStudentEvidence,
            );
            uploadedCount++;
          } catch (_) {
            failedUploads++;
          }
        }
        if (mounted && uploadedCount > 0) {
          unawaited(widget.controller.loadIssues(showLoading: false));
        }
      }

      if (!mounted) return;
      _titleController.clear();
      _buildingController.clear();
      _roomController.clear();
      _descriptionController.clear();
      setState(() {
        _selectedCategory = IssueConstants.categories.first;
        _selectedPriority = IssueConstants.priorityMedium;
        _similarHints = const [];
        _pendingAttachments.clear();
      });

      final statusText = failedUploads > 0
          ? 'Complaint #${created.id} submitted ($uploadedCount file(s) uploaded, $failedUploads failed — retry in Details).'
          : uploadedCount > 0
          ? 'Complaint #${created.id} submitted with $uploadedCount attachment(s).'
          : 'Complaint ${created.id != null ? '#${created.id} ' : ''}submitted with Pending status.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(statusText),
          backgroundColor: failedUploads > 0
              ? Theme.of(context).colorScheme.tertiary
              : IssueConstants.statusColor(
                  IssueConstants.statusResolved,
                  Theme.of(context).brightness,
                ),
          action: widget.onSubmitted != null
              ? SnackBarAction(
                  label: 'Track',
                  textColor: Colors.white,
                  onPressed: () => widget.onSubmitted!(created),
                )
              : null,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.controller.friendlySubmitError(error)),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _localSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final isSubmitting = _localSubmitting || widget.controller.isSubmitting;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            const WorkspaceHeading(
              section: 'Student workspace',
              title: 'Report a Campus Issue',
              description:
                  'Provide clear details so maintenance teams can locate and resolve the problem quickly.',
            ),
            const SizedBox(height: AppSpacing.lg),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 860;
                final formCard = Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Complaint Title *',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _titleController,
                            enabled: !isSubmitting,
                            maxLength: IssueConstants.maxTitleLength,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              hintText:
                                  'e.g. Wi-Fi down on 2nd floor reading area',
                              prefixIcon: Icon(Icons.title_rounded),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter a complaint title.';
                              }
                              if (value.trim().length < 4) {
                                return 'Title should be at least 4 characters.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          Text(
                            'Category *',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final category in IssueConstants.categories)
                                ChoiceChip(
                                  avatar: Icon(
                                    IssueConstants.categoryIcon(category),
                                    size: 16,
                                    color: _selectedCategory == category
                                        ? scheme.onPrimaryContainer
                                        : IssueConstants.categoryColor(
                                            category,
                                            brightness,
                                          ),
                                  ),
                                  label: Text(category),
                                  selected: _selectedCategory == category,
                                  onSelected: isSubmitting
                                      ? null
                                      : (selected) {
                                          if (selected) {
                                            setState(() {
                                              _selectedCategory = category;
                                            });
                                          }
                                        },
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          Text(
                            'Priority Level *',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final priority in IssueConstants.priorities)
                                ChoiceChip(
                                  avatar: Icon(
                                    IssueConstants.priorityIcon(priority),
                                    size: 16,
                                    color: IssueConstants.priorityColor(
                                      priority,
                                      brightness,
                                    ),
                                  ),
                                  label: Text(priority),
                                  selected: _selectedPriority == priority,
                                  onSelected: isSubmitting
                                      ? null
                                      : (selected) {
                                          if (selected) {
                                            setState(
                                              () =>
                                                  _selectedPriority = priority,
                                            );
                                          }
                                        },
                                ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          if (_similarHints.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: scheme.secondaryContainer.withValues(
                                  alpha: 0.4,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                                border: Border.all(
                                  color: scheme.secondary.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.lightbulb_outline_rounded,
                                        size: 18,
                                        color: scheme.secondary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Similar open issue already reported nearby',
                                          style: theme.textTheme.titleSmall,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Upvote an existing report with "Me Too" to boost its priority instead of creating a duplicate.',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 10),
                                  for (final hint in _similarHints) ...[
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '#${hint.issueId} ${hint.title}',
                                                  style: theme
                                                      .textTheme
                                                      .labelLarge,
                                                ),
                                                Text(
                                                  '${hint.location} • ${hint.status}',
                                                  style:
                                                      theme.textTheme.bodySmall,
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          OutlinedButton.icon(
                                            onPressed: () => _upvoteHint(hint),
                                            icon: Icon(
                                              _upvotedHintIds.contains(
                                                    hint.issueId,
                                                  )
                                                  ? Icons.thumb_up_alt_rounded
                                                  : Icons.thumb_up_outlined,
                                              size: 15,
                                            ),
                                            label: Text(
                                              'Me Too (${hint.upvoteCount})',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          LayoutBuilder(
                            builder: (context, fieldConstraints) {
                              final narrowFields =
                                  fieldConstraints.maxWidth < 520;
                              final buildingField = Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Campus Building / Location *',
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _buildingController,
                                    enabled: !isSubmitting,
                                    maxLength: 90,
                                    textInputAction: TextInputAction.next,
                                    decoration: const InputDecoration(
                                      hintText: 'e.g. Central Library',
                                      prefixIcon: Icon(
                                        Icons.location_on_outlined,
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Please enter the building or location.';
                                      }
                                      if (value.trim().length < 2) {
                                        return 'Location should be at least 2 characters.';
                                      }
                                      return null;
                                    },
                                  ),
                                  if (widget
                                      .controller
                                      .activeBuildings
                                      .isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        for (final b
                                            in widget.controller.activeBuildings
                                                .take(5))
                                          ActionChip(
                                            label: Text(b),
                                            visualDensity:
                                                VisualDensity.compact,
                                            onPressed: isSubmitting
                                                ? null
                                                : () => setState(
                                                    () =>
                                                        _buildingController
                                                                .text =
                                                            b,
                                                  ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ],
                              );

                              final roomField = Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Room Number (Optional)',
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _roomController,
                                    enabled: !isSubmitting,
                                    maxLength: 20,
                                    textInputAction: TextInputAction.next,
                                    decoration: const InputDecoration(
                                      hintText: 'e.g. 204',
                                      prefixIcon: Icon(
                                        Icons.meeting_room_outlined,
                                      ),
                                    ),
                                  ),
                                ],
                              );

                              if (narrowFields) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    buildingField,
                                    const SizedBox(height: 12),
                                    roomField,
                                  ],
                                );
                              }

                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 3, child: buildingField),
                                  const SizedBox(width: 12),
                                  Expanded(flex: 2, child: roomField),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 12),

                          Text(
                            'Description *',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _descriptionController,
                            enabled: !isSubmitting,
                            maxLength: IssueConstants.maxDescriptionLength,
                            maxLines: 5,
                            decoration: const InputDecoration(
                              hintText:
                                  'Describe what happened, when you noticed it, and any safety impact...',
                              alignLabelWithHint: true,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please describe the issue.';
                              }
                              if (value.trim().length < 10) {
                                return 'Please provide at least 10 characters of detail.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(color: scheme.outlineVariant),
                            ),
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
                                        'Evidence Photos / Video (Optional)',
                                        style: theme.textTheme.titleSmall,
                                      ),
                                    ),
                                    Text(
                                      '${_pendingAttachments.length}/${IssueConstants.maxAttachmentsPerSubmission}',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Images are compressed automatically (up to 5 MB; videos up to 20 MB) and stored securely.',
                                  style: theme.textTheme.bodySmall,
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    OutlinedButton.icon(
                                      key: const ValueKey(
                                        'pick-attachment-file-button',
                                      ),
                                      onPressed: isSubmitting
                                          ? null
                                          : () => _pickPendingMedia(),
                                      icon: const Icon(
                                        Icons.attach_file_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Attach Photo / Video'),
                                    ),
                                    OutlinedButton.icon(
                                      key: const ValueKey(
                                        'pick-attachment-photo-button',
                                      ),
                                      onPressed: isSubmitting
                                          ? null
                                          : () => _pickPendingMedia(
                                              photoSource: ImageSource.gallery,
                                            ),
                                      icon: const Icon(
                                        Icons.photo_library_outlined,
                                        size: 18,
                                      ),
                                      label: const Text('Photo Gallery'),
                                    ),
                                  ],
                                ),
                                if (_pendingAttachments.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: [
                                      for (
                                        var i = 0;
                                        i < _pendingAttachments.length;
                                        i++
                                      )
                                        Container(
                                          width: 190,
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: scheme.surface,
                                            borderRadius: BorderRadius.circular(
                                              AppRadius.sm,
                                            ),
                                            border: Border.all(
                                              color: scheme.outlineVariant,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              if (_pendingAttachments[i]
                                                  .isImage)
                                                ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                  child: Image.memory(
                                                    _pendingAttachments[i]
                                                        .bytes,
                                                    width: 40,
                                                    height: 40,
                                                    fit: BoxFit.cover,
                                                  ),
                                                )
                                              else
                                                Container(
                                                  width: 40,
                                                  height: 40,
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    color:
                                                        scheme.primaryContainer,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          6,
                                                        ),
                                                  ),
                                                  child: Icon(
                                                    Icons.videocam_rounded,
                                                    color: scheme
                                                        .onPrimaryContainer,
                                                    size: 20,
                                                  ),
                                                ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      _pendingAttachments[i]
                                                          .fileName,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: theme
                                                          .textTheme
                                                          .labelMedium,
                                                    ),
                                                    Text(
                                                      AttachmentPickerHelper.formatBytes(
                                                        _pendingAttachments[i]
                                                            .sizeBytes,
                                                      ),
                                                      style: theme
                                                          .textTheme
                                                          .bodySmall,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              IconButton(
                                                tooltip: 'Remove attachment',
                                                visualDensity:
                                                    VisualDensity.compact,
                                                onPressed: isSubmitting
                                                    ? null
                                                    : () => setState(
                                                        () =>
                                                            _pendingAttachments
                                                                .removeAt(i),
                                                      ),
                                                icon: const Icon(
                                                  Icons.close_rounded,
                                                  size: 16,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          Text(
                            'Priority Level *',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final priority in IssueConstants.priorities)
                                ChoiceChip(
                                  avatar: Icon(
                                    IssueConstants.priorityIcon(priority),
                                    size: 16,
                                    color: IssueConstants.priorityColor(
                                      priority,
                                      brightness,
                                    ),
                                  ),
                                  label: Text(priority),
                                  selected: _selectedPriority == priority,
                                  onSelected: isSubmitting
                                      ? null
                                      : (selected) {
                                          if (selected) {
                                            setState(
                                              () =>
                                                  _selectedPriority = priority,
                                            );
                                          }
                                        },
                                ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          if (_similarHints.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: scheme.secondaryContainer.withValues(
                                  alpha: 0.4,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                                border: Border.all(
                                  color: scheme.secondary.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.lightbulb_outline_rounded,
                                        size: 18,
                                        color: scheme.secondary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Similar open issue already reported nearby',
                                          style: theme.textTheme.titleSmall,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Upvote an existing report with "Me Too" to boost its priority instead of creating a duplicate.',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 10),
                                  for (final hint in _similarHints) ...[
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '#${hint.issueId} ${hint.title}',
                                                  style: theme
                                                      .textTheme
                                                      .labelLarge,
                                                ),
                                                Text(
                                                  '${hint.location} • ${hint.status}',
                                                  style:
                                                      theme.textTheme.bodySmall,
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          OutlinedButton.icon(
                                            onPressed: () => _upvoteHint(hint),
                                            icon: Icon(
                                              _upvotedHintIds.contains(
                                                    hint.issueId,
                                                  )
                                                  ? Icons.thumb_up_alt_rounded
                                                  : Icons.thumb_up_outlined,
                                              size: 15,
                                            ),
                                            label: Text(
                                              'Me Too (${hint.upvoteCount})',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: isSubmitting ? null : _submit,
                              icon: isSubmitting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.send_rounded),
                              label: Text(
                                isSubmitting
                                    ? 'Submitting...'
                                    : 'Submit Complaint',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );

                final tipsCard = Card(
                  color: scheme.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.lightbulb_outline_rounded,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Tips for faster fixes',
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const _TipRow(
                          text:
                              'Enter the building name and optional room number so staff find the spot immediately.',
                        ),
                        const SizedBox(height: 10),
                        const _TipRow(
                          text:
                              'Mention whether the issue affects a single seat or the entire floor/block.',
                        ),
                        const SizedBox(height: 10),
                        const _TipRow(
                          text:
                              'New complaints start in Pending status with an automatic backend history record.',
                        ),
                      ],
                    ),
                  ),
                );

                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: formCard),
                      const SizedBox(width: 20),
                      Expanded(flex: 2, child: tipsCard),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    formCard,
                    const SizedBox(height: 16),
                    tipsCard,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TipRow extends StatelessWidget {
  const _TipRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.check_circle_outline_rounded,
          size: 16,
          color: theme.colorScheme.secondary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
