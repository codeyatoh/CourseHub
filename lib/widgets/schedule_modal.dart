import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import '../providers/schedule_provider.dart';

class ScheduleModal extends StatefulWidget {
  final Schedule? editData;
  final Function(Schedule) onSave;

  const ScheduleModal({super.key, this.editData, required this.onSave});

  @override
  State<ScheduleModal> createState() => _ScheduleModalState();
}

class _ScheduleModalState extends State<ScheduleModal> {
  late TextEditingController _subjectController;
  late TextEditingController _instructorController;
  late TextEditingController _roomController;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late String _color;
  late List<String> _selectedDays;

  final List<String> _daysOfWeek = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    _subjectController = TextEditingController(
      text: widget.editData?.subject ?? '',
    );
    _instructorController = TextEditingController(
      text: widget.editData?.instructor ?? '',
    );
    _roomController = TextEditingController(text: widget.editData?.room ?? '');
    _color = widget.editData?.color ?? 'pink';
    _selectedDays = widget.editData?.days ?? [];

    if (widget.editData != null) {
      final startParts = widget.editData!.startTime.split(':');
      final endParts = widget.editData!.endTime.split(':');
      _startTime = TimeOfDay(
        hour: int.parse(startParts[0]),
        minute: int.parse(startParts[1]),
      );
      _endTime = TimeOfDay(
        hour: int.parse(endParts[0]),
        minute: int.parse(endParts[1]),
      );
    } else {
      _startTime = const TimeOfDay(hour: 9, minute: 0);
      _endTime = const TimeOfDay(hour: 10, minute: 30);
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _instructorController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 448),
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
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
                            ? 'Edit Class'
                            : 'Add New Class',
                        style: AppTextStyles.cardTitle,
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
                _buildLabel('Subject Name'),
                TextField(
                  controller: _subjectController,
                  decoration: _inputDecoration('e.g., Mathematics'),
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: 16),
                _buildLabel('Instructor Name'),
                TextField(
                  controller: _instructorController,
                  decoration: _inputDecoration('e.g., Dr. Sarah Johnson'),
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: 16),
                _buildLabel('Days of Week'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _daysOfWeek.map((day) {
                    final isSelected = _selectedDays.contains(day);
                    return InkWell(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedDays.remove(day);
                          } else {
                            _selectedDays.add(day);
                          }
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? const LinearGradient(
                                  colors: [
                                    AppColors.softPink,
                                    AppColors.pastelPurple,
                                  ],
                                )
                              : null,
                          color: isSelected
                              ? null
                              : AppColors.softPink.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppColors.deepPlum.withValues(
                                      alpha: 0.1,
                                    ),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          day.substring(0, 3),
                          style: AppTextStyles.bodySmall.copyWith(
                            color: isSelected
                                ? AppColors.deepPlum
                                : AppColors.deepPlum.withValues(alpha: 0.5),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (_selectedDays.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Please select at least one day',
                      style: AppTextStyles.caption.copyWith(color: Colors.red),
                    ),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Start Time'),
                          InkWell(
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: _startTime,
                              );
                              if (picked != null) {
                                setState(() => _startTime = picked);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.softPink,
                                  width: 2,
                                ),
                              ),
                              child: Text(
                                _startTime.format(context),
                                style: AppTextStyles.body,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('End Time'),
                          InkWell(
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: _endTime,
                              );
                              if (picked != null) {
                                setState(() => _endTime = picked);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.softPink,
                                  width: 2,
                                ),
                              ),
                              child: Text(
                                _endTime.format(context),
                                style: AppTextStyles.body,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildLabel('Room'),
                TextField(
                  controller: _roomController,
                  decoration: _inputDecoration('e.g., Room 204'),
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: 16),
                _buildLabel('Color Theme'),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _color = 'pink'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            gradient: _color == 'pink'
                                ? const LinearGradient(
                                    colors: [
                                      AppColors.softPink,
                                      AppColors.lightRose,
                                    ],
                                  )
                                : null,
                            color: _color == 'pink'
                                ? null
                                : AppColors.softPink.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: _color == 'pink'
                                ? [
                                    BoxShadow(
                                      color: AppColors.deepPlum.withValues(
                                        alpha: 0.1,
                                      ),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              'Pink',
                              style: AppTextStyles.body.copyWith(
                                fontWeight: FontWeight.bold,
                                color: _color == 'pink'
                                    ? AppColors.deepPlum
                                    : AppColors.deepPlum.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _color = 'purple'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            gradient: _color == 'purple'
                                ? const LinearGradient(
                                    colors: [
                                      AppColors.pastelPurple,
                                      AppColors.softPink,
                                    ],
                                  )
                                : null,
                            color: _color == 'purple'
                                ? null
                                : AppColors.pastelPurple.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: _color == 'purple'
                                ? [
                                    BoxShadow(
                                      color: AppColors.deepPlum.withValues(
                                        alpha: 0.1,
                                      ),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              'Purple',
                              style: AppTextStyles.body.copyWith(
                                fontWeight: FontWeight.bold,
                                color: _color == 'purple'
                                    ? AppColors.deepPlum
                                    : AppColors.deepPlum.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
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
                      child: ElevatedButton(
                        onPressed: () {
                          if (_subjectController.text.isNotEmpty &&
                              _roomController.text.isNotEmpty &&
                              _selectedDays.isNotEmpty &&
                              _instructorController.text.isNotEmpty) {
                            widget.onSave(
                              Schedule(
                                id:
                                    widget.editData?.id ??
                                    DateTime.now().millisecondsSinceEpoch,
                                subject: _subjectController.text,
                                startTime: _formatTimeOfDay(_startTime),
                                endTime: _formatTimeOfDay(_endTime),
                                room: _roomController.text,
                                color: _color,
                                days: _selectedDays,
                                category: _subjectController.text,
                                instructor: _instructorController.text,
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
                              backgroundBuilder: (context, states, child) {
                                return Container(
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        AppColors.softPink,
                                        AppColors.pastelPurple,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: child,
                                );
                              },
                            ),
                        child: Text(
                          widget.editData != null ? 'Update' : 'Add Class',
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.deepPlum,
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
