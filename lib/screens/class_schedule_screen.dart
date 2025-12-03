import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import '../providers/schedule_provider.dart';
import '../widgets/schedule_card.dart';
import '../widgets/schedule_modal.dart';
import '../widgets/delete_confirm_modal.dart';
import '../widgets/bottom_nav.dart';
import '../utils/date_time.dart';

class ClassScheduleScreen extends StatefulWidget {
  const ClassScheduleScreen({super.key});

  @override
  State<ClassScheduleScreen> createState() => _ClassScheduleScreenState();
}

class _ClassScheduleScreenState extends State<ClassScheduleScreen> {
  String _view = 'daily'; // 'daily' or 'weekly'

  @override
  Widget build(BuildContext context) {
    final scheduleProvider = Provider.of<ScheduleProvider>(context);
    final today = DateFormat('EEEE').format(DateTime.now());

    final displaySchedules = _view == 'daily'
        ? scheduleProvider.schedules
              .where((s) => s.days.contains(today))
              .toList()
        : scheduleProvider.schedules;

    displaySchedules.sort((a, b) {
      final startA = a.startTime.split(':');
      final startB = b.startTime.split(':');
      final minA = int.parse(startA[0]) * 60 + int.parse(startA[1]);
      final minB = int.parse(startB[0]) * 60 + int.parse(startB[1]);
      return minA.compareTo(minB);
    });

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1536),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.softPink.withValues(
                                        alpha: 0.4,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.5,
                                        ),
                                        width: 2,
                                      ),
                                    ),
                                    child: const Icon(
                                      LucideIcons.calendar,
                                      color: AppColors.deepPlum,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Class Schedule',
                                          style: AppTextStyles.sectionTitle,
                                        ),
                                        Text(
                                          DateFormat(
                                            'EEEE, MMMM d',
                                          ).format(DateTime.now()),
                                          style: AppTextStyles.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            InkWell(
                              onTap: () => showDialog(
                                context: context,
                                builder: (context) => ScheduleModal(
                                  onSave: (schedule) =>
                                      scheduleProvider.addSchedule(schedule),
                                ),
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.pastelPurple.withValues(
                                    alpha: 0.4,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  LucideIcons.plus,
                                  color: AppColors.deepPlum,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // View Toggle
                        Row(
                          children: [
                            _buildViewToggle(
                              'Today (${today.substring(0, 3)})',
                              'daily',
                            ),
                            const SizedBox(width: 12),
                            _buildViewToggle('All Classes', 'weekly'),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Schedule List
                        if (displaySchedules.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 48),
                              child: Column(
                                children: [
                                  Icon(
                                    LucideIcons.calendar,
                                    size: 64,
                                    color: AppColors.deepPlum.withValues(
                                      alpha: 0.3,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    _view == 'daily'
                                        ? 'No classes scheduled for $today'
                                        : 'No classes scheduled. Add your first class!',
                                    style: AppTextStyles.body.copyWith(
                                      color: AppColors.deepPlum.withValues(
                                        alpha: 0.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: displaySchedules.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 16),
                            itemBuilder: (context, index) {
                              final schedule = displaySchedules[index];
                              return ScheduleCard(
                                subject: schedule.subject,
                                time:
                                    '${DateTimeUtils.formatTime(int.parse(schedule.startTime.split(':')[0]), int.parse(schedule.startTime.split(':')[1]))} - ${DateTimeUtils.formatTime(int.parse(schedule.endTime.split(':')[0]), int.parse(schedule.endTime.split(':')[1]))}',
                                room: schedule.room,
                                color: schedule.color,
                                days: schedule.days
                                    .map((d) => d.substring(0, 3))
                                    .join(', '),
                                onTap: () => context.push(
                                  '/course-details',
                                  extra: schedule,
                                ),
                                onEdit: () => showDialog(
                                  context: context,
                                  builder: (context) => ScheduleModal(
                                    editData: schedule,
                                    onSave: (s) =>
                                        scheduleProvider.updateSchedule(s),
                                  ),
                                ),
                                onDelete: () => showDialog(
                                  context: context,
                                  builder: (context) => DeleteConfirmModal(
                                    title: 'Delete Class',
                                    message:
                                        'Are you sure you want to delete this class from your schedule?',
                                    onConfirm: () => scheduleProvider
                                        .deleteSchedule(schedule.id),
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const BottomNav(currentPath: '/schedule'),
          ],
        ),
      ),
    );
  }

  Widget _buildViewToggle(String label, String value) {
    final isSelected = _view == value;
    return InkWell(
      onTap: () => setState(() => _view = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.softPink.withValues(alpha: 0.6)
              : Colors.white.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.5),
            width: 2,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.body.copyWith(
            fontWeight: FontWeight.bold,
            color: isSelected
                ? AppColors.deepPlum
                : AppColors.deepPlum.withValues(alpha: 0.7),
          ),
        ),
      ),
    );
  }
}
