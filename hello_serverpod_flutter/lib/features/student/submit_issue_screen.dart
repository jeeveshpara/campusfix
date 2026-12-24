// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';

import '../../core/constants/issue_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/workspace_heading.dart';
import '../../state/campus_issue_controller.dart';

/// Complaint submission screen with building/location, optional room number,
/// duplicate-submit protection, and honest image attachment status note.
class SubmitIssueScreen extends StatefulWidget {
  const SubmitIssueScreen({
    super.key,
    required this.controller,
    this.onSubmitted,
  });

  final CampusIssueController controller;
  final ValueChanged<CampusIssue>? onSubmitted;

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
  bool _localSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _buildingController.dispose();
    _roomController.dispose();
    _descriptionController.dispose();
    super.dispose();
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
      );

      if (!mounted || created == null) return;

      _titleController.clear();
      _buildingController.clear();
      _roomController.clear();
      _descriptionController.clear();
      setState(() {
        _selectedCategory = IssueConstants.categories.first;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Complaint ${created.id != null ? '#${created.id} ' : ''}submitted with Pending status.',
          ),
          backgroundColor: IssueConstants.statusColor(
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
                          const SizedBox(height: 20),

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

                          const DependencyNoticeBanner(
                            title: 'Image attachment (Optional)',
                            message:
                                'Photo uploads are not enabled yet because the '
                                'complaint schema has no image attachment column '
                                'or upload endpoint approved.',
                            icon: Icons.attach_file_rounded,
                          ),
                          const SizedBox(height: 20),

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
