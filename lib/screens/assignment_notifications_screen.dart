import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import '../providers/assignment_provider.dart';
import '../providers/schedule_provider.dart';
import '../widgets/assignment_card.dart';
import '../widgets/assignment_modal.dart';
import '../widgets/delete_confirm_modal.dart';
import '../widgets/bottom_nav.dart';
import '../utils/date_time.dart';

class AssignmentNotificationsScreen extends StatefulWidget {
  const AssignmentNotificationsScreen({super.key});

  @override
  State<AssignmentNotificationsScreen> createState() =>
      _AssignmentNotificationsScreenState();
}

class _AssignmentNotificationsScreenState
    extends State<AssignmentNotificationsScreen> {
  String _activeFilter = 'all'; // 'all', 'urgent', 'upcoming', 'completed'

  @override
  Widget build(BuildContext context) {
    final assignmentProvider = Provider.of<AssignmentProvider>(context);
    final scheduleProvider = Provider.of<ScheduleProvider>(context);

    final availableSubjects =
        scheduleProvider.schedules.map((s) => s.subject).toSet().toList()
          ..sort();

    final filteredAssignments = assignmentProvider.assignments.where((a) {
      if (_activeFilter == 'all') return true;
      if (_activeFilter == 'completed') return a.completed;

      final priority = DateTimeUtils.calculatePriority(
        DateTime.parse(a.dueDate),
      );
      if (_activeFilter == 'urgent') {
        return priority == Priority.urgent && !a.completed;
      }
      if (_activeFilter == 'upcoming') {
        return priority == Priority.upcoming && !a.completed;
      }

      return true;
    }).toList();

    filteredAssignments.sort((a, b) {
      if (a.completed && !b.completed) return 1;
      if (!a.completed && b.completed) return -1;
      return DateTime.parse(a.dueDate).compareTo(DateTime.parse(b.dueDate));
    });

    final pendingCount = assignmentProvider.assignments
        .where((a) => !a.completed)
        .length;
    final urgentCount = assignmentProvider.assignments
        .where(
          (a) =>
              !a.completed &&
              DateTimeUtils.calculatePriority(DateTime.parse(a.dueDate)) ==
                  Priority.urgent,
        )
        .length;
    final upcomingCount = assignmentProvider.assignments
        .where(
          (a) =>
              !a.completed &&
              DateTimeUtils.calculatePriority(DateTime.parse(a.dueDate)) ==
                  Priority.upcoming,
        )
        .length;
    final completedCount = assignmentProvider.assignments
        .where((a) => a.completed)
        .length;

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
                                      color: AppColors.pastelPurple.withValues(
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
                                      LucideIcons.bell,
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
                                          'Assignments',
                                          style: AppTextStyles.sectionTitle,
                                        ),
                                        Text(
                                          '$pendingCount tasks pending',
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
                                builder: (context) => AssignmentModal(
                                  availableSubjects: availableSubjects,
                                  onSave: (assignment) => assignmentProvider
                                      .addAssignment(assignment),
                                ),
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.softPink.withValues(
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

                        // Filters
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterButton('All Tasks', 'all', 0),
                              const SizedBox(width: 12),
                              _buildFilterButton(
                                'Urgent',
                                'urgent',
                                urgentCount,
                                color: Colors.red,
                              ),
                              const SizedBox(width: 12),
                              _buildFilterButton(
                                'Upcoming',
                                'upcoming',
                                upcomingCount,
                                color: AppColors.pastelPurple,
                              ),
                              const SizedBox(width: 12),
                              _buildFilterButton(
                                'Completed',
                                'completed',
                                completedCount,
                                color: Colors.green,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Assignment List
                        if (filteredAssignments.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 48),
                              child: Column(
                                children: [
                                  Icon(
                                    LucideIcons.bell,
                                    size: 64,
                                    color: AppColors.deepPlum.withValues(
                                      alpha: 0.3,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    _activeFilter == 'all'
                                        ? 'No assignments yet. Add your first task!'
                                        : 'No assignments found',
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
                            itemCount: filteredAssignments.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 16),
                            itemBuilder: (context, index) {
                              final assignment = filteredAssignments[index];
                              return Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    width: 2,
                                  ),
                                ),
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              Flexible(
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 4,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.softPink
                                                        .withValues(alpha: 0.4),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          999,
                                                        ),
                                                    border: Border.all(
                                                      color: Colors.white
                                                          .withValues(
                                                            alpha: 0.5,
                                                          ),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    assignment.category,
                                                    style: AppTextStyles.caption
                                                        .copyWith(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    maxLines: 1,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Row(
                                          children: [
                                            InkWell(
                                              onTap: () => assignmentProvider
                                                  .toggleComplete(
                                                    assignment.id,
                                                  ),
                                              child: Container(
                                                padding: const EdgeInsets.all(
                                                  6,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.8),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Icon(
                                                  assignment.completed
                                                      ? LucideIcons.checkCircle
                                                      : LucideIcons.circle,
                                                  size: 20,
                                                  color: assignment.completed
                                                      ? Colors.green
                                                      : AppColors.deepPlum
                                                            .withValues(
                                                              alpha: 0.4,
                                                            ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            InkWell(
                                              onTap: () => showDialog(
                                                context: context,
                                                builder: (context) =>
                                                    AssignmentModal(
                                                      editData: assignment,
                                                      availableSubjects:
                                                          availableSubjects,
                                                      onSave: (a) =>
                                                          assignmentProvider
                                                              .updateAssignment(
                                                                a,
                                                              ),
                                                    ),
                                              ),
                                              child: Container(
                                                padding: const EdgeInsets.all(
                                                  6,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.8),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: const Icon(
                                                  LucideIcons.edit,
                                                  size: 16,
                                                  color: AppColors.deepPlum,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            InkWell(
                                              onTap: () => showDialog(
                                                context: context,
                                                builder: (context) =>
                                                    DeleteConfirmModal(
                                                      title:
                                                          'Delete Assignment',
                                                      message:
                                                          'Are you sure you want to delete this assignment?',
                                                      onConfirm: () =>
                                                          assignmentProvider
                                                              .deleteAssignment(
                                                                assignment.id,
                                                              ),
                                                    ),
                                              ),
                                              child: Container(
                                                padding: const EdgeInsets.all(
                                                  6,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.8),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Icon(
                                                  LucideIcons.trash2,
                                                  size: 16,
                                                  color: Colors.red.shade500,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    AssignmentCard(
                                      title: assignment.title,
                                      course: assignment.course,
                                      dueDate: assignment.dueDate,
                                      completed: assignment.completed,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),

                        if (assignmentProvider.assignments.any(
                              (a) => a.completed,
                            ) &&
                            _activeFilter != 'completed') ...[
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.softPink.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.5),
                                width: 2,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  LucideIcons.bell,
                                  size: 20,
                                  color: AppColors.deepPlum,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    "You've completed ${assignmentProvider.assignments.where((a) => a.completed).length} assignment(s)! 🎉",
                                    style: AppTextStyles.body.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const BottomNav(currentPath: '/assignments'),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton(
    String label,
    String value,
    int count, {
    Color? color,
  }) {
    final isSelected = _activeFilter == value;
    return InkWell(
      onTap: () => setState(() => _activeFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
        child: Row(
          children: [
            Text(
              label,
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.bold,
                color: isSelected
                    ? AppColors.deepPlum
                    : AppColors.deepPlum.withValues(alpha: 0.7),
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: (color ?? AppColors.deepPlum).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  count.toString(),
                  style: AppTextStyles.caption.copyWith(
                    color: color ?? AppColors.deepPlum,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
