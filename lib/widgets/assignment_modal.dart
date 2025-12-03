import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import '../providers/assignment_provider.dart';
import '../utils/date_time.dart';

class AssignmentModal extends StatefulWidget {
  final Assignment? editData;
  final List<String> availableSubjects;
  final Function(Assignment) onSave;

  const AssignmentModal({
    super.key,
    this.editData,
    required this.availableSubjects,
    required this.onSave,
  });

  @override
  State<AssignmentModal> createState() => _AssignmentModalState();
}

class _AssignmentModalState extends State<AssignmentModal> {
  late TextEditingController _titleController;
  late String _course;
  late DateTime _dueDate;
  late bool _completed;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.editData?.title ?? '',
    );
    _course = widget.editData?.course ?? '';
    _dueDate = widget.editData != null
        ? DateTime.parse(widget.editData!.dueDate)
        : DateTime.now();
    _completed = widget.editData?.completed ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final priority = DateTimeUtils.calculatePriority(_dueDate);
    String priorityLabel = '';
    String priorityDesc = '';
    Color priorityColor = Colors.transparent;
    Color priorityBorder = Colors.transparent;
    Color priorityText = Colors.transparent;

    switch (priority) {
      case Priority.urgent:
        priorityLabel = 'Urgent';
        priorityDesc = 'Due within 2 days';
        priorityColor = Colors.red.shade100;
        priorityBorder = Colors.red.shade200;
        priorityText = Colors.red.shade600;
        break;
      case Priority.upcoming:
        priorityLabel = 'Upcoming';
        priorityDesc = 'Due within a week';
        priorityColor = AppColors.pastelPurple.withValues(alpha: 0.3);
        priorityBorder = AppColors.pastelPurple;
        priorityText = AppColors.deepPlum;
        break;
      case Priority.planned:
        priorityLabel = 'Planned';
        priorityDesc = 'Due beyond a week';
        priorityColor = AppColors.softPink.withValues(alpha: 0.3);
        priorityBorder = AppColors.softPink;
        priorityText = AppColors.deepPlum;
        break;
    }

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 448),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.editData != null
                          ? 'Edit Assignment'
                          : 'Add New Assignment',
                      style: AppTextStyles.cardTitle,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      LucideIcons.x,
                      color: AppColors.deepPlum.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildLabel('Assignment Title'),
              TextField(
                controller: _titleController,
                decoration: _inputDecoration('e.g., Math Homework Chapter 5'),
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 16),
              _buildLabel('Subject'),
              widget.availableSubjects.isNotEmpty
                  ? DropdownButtonFormField<String>(
                      isExpanded: true,
                      dropdownColor: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      icon: const Icon(
                        LucideIcons.chevronDown,
                        color: AppColors.deepPlum,
                        size: 20,
                      ),
                      elevation: 4,
                      initialValue: _course.isNotEmpty ? _course : null,
                      items: widget.availableSubjects.map((s) {
                        return DropdownMenuItem(
                          value: s,
                          child: Text(
                            s,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.deepPlum,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _course = val ?? ''),
                      decoration: _inputDecoration('Select a subject'),
                      style: AppTextStyles.body,
                    )
                  : Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.softPink.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.softPink.withValues(alpha: 0.5),
                          width: 2,
                        ),
                      ),
                      child: Text(
                        'No subjects available. Add classes in Schedule first.',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.deepPlum.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
              const SizedBox(height: 16),
              _buildLabel('Due Date'),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _dueDate,
                    firstDate: DateTime.now().subtract(
                      const Duration(days: 365),
                    ),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) setState(() => _dueDate = picked);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.softPink, width: 2),
                  ),
                  child: Text(
                    DateTimeUtils.formatDueDate(_dueDate),
                    style: AppTextStyles.body,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.softPink.withValues(alpha: 0.2),
                      AppColors.pastelPurple.withValues(alpha: 0.2),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.5),
                    width: 2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          LucideIcons.calendar,
                          size: 16,
                          color: AppColors.deepPlum,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Auto Priority',
                          style: AppTextStyles.bodySmall.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: priorityColor,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: priorityBorder, width: 2),
                          ),
                          child: Text(
                            priorityLabel,
                            style: AppTextStyles.caption.copyWith(
                              color: priorityText,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            priorityDesc,
                            style: AppTextStyles.caption,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(
                            color: AppColors.softPink,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.softPink, AppColors.pastelPurple],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ElevatedButton(
                        onPressed:
                            widget.availableSubjects.isEmpty && _course.isEmpty
                            ? null
                            : () {
                                if (_titleController.text.isNotEmpty &&
                                    _course.isNotEmpty) {
                                  widget.onSave(
                                    Assignment(
                                      id:
                                          widget.editData?.id ??
                                          DateTime.now().millisecondsSinceEpoch,
                                      title: _titleController.text,
                                      course: _course,
                                      dueDate: _dueDate.toIso8601String(),
                                      completed: _completed,
                                      category: _course,
                                    ),
                                  );
                                  Navigator.pop(context);
                                }
                              },
                        style:
                            ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ).copyWith(
                              backgroundColor: WidgetStateProperty.resolveWith((
                                states,
                              ) {
                                if (states.contains(WidgetState.disabled)) {
                                  return Colors.grey.shade300;
                                }
                                return Colors.transparent;
                              }),
                            ),
                        child: Text(
                          widget.editData != null ? 'Update' : 'Add Task',
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.deepPlum,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.body.copyWith(
        color: AppColors.deepPlum.withValues(alpha: 0.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.softPink, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.pastelPurple, width: 2),
      ),
      filled: true,
      fillColor: Colors.white,
    );
  }
}
