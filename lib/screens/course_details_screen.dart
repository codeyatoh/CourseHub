import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import '../providers/schedule_provider.dart';
import '../providers/assignment_provider.dart';
import '../widgets/bottom_nav.dart';
import '../utils/date_time.dart';

class CourseDetailsScreen extends StatelessWidget {
  final Schedule? schedule;

  const CourseDetailsScreen({super.key, this.schedule});

  @override
  Widget build(BuildContext context) {
    final assignmentProvider = Provider.of<AssignmentProvider>(context);

    // If no schedule passed, try to get first one or show empty state
    // In a real app, you might want to handle this better or redirect
    if (schedule == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                LucideIcons.bookOpen,
                size: 64,
                color: AppColors.deepPlum.withValues(alpha: 0.3),
              ),
              const SizedBox(height: 16),
              Text(
                'No course selected',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.deepPlum.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/schedule'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.softPink,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text('Go to Schedule', style: AppTextStyles.body),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const BottomNav(currentPath: '/course-details'),
      );
    }

    final relatedAssignments = assignmentProvider.assignments
        .where((a) => a.course == schedule!.subject)
        .toList();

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
                        Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.softPink,
                                AppColors.lightRose,
                                AppColors.pastelPurple,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InkWell(
                                onTap: () => context.pop(),
                                child: Row(
                                  children: [
                                    const Icon(
                                      LucideIcons.arrowLeft,
                                      color: AppColors.deepPlum,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Back',
                                      style: AppTextStyles.bodySmall.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.4,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: const Icon(
                                      LucideIcons.bookOpen,
                                      size: 32,
                                      color: AppColors.deepPlum,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          schedule!.subject,
                                          style: AppTextStyles.heroTitle
                                              .copyWith(fontSize: 40),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          schedule!.category,
                                          style: AppTextStyles.body.copyWith(
                                            color: AppColors.deepPlum
                                                .withValues(alpha: 0.8),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Instructor Info
                        if (schedule!.instructor != null) ...[
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: AppColors.softPink,
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      LucideIcons.user,
                                      color: AppColors.deepPlum,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Instructor',
                                      style: AppTextStyles.cardTitle.copyWith(
                                        fontSize: 24,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  schedule!.instructor!,
                                  style: AppTextStyles.bodyLarge.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],

                        // Schedule Summary
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: AppColors.softPink,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    LucideIcons.calendar,
                                    color: AppColors.deepPlum,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Schedule',
                                    style: AppTextStyles.cardTitle.copyWith(
                                      fontSize: 24,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  const Icon(
                                    LucideIcons.clock,
                                    size: 16,
                                    color: AppColors.deepPlum,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      '${schedule!.days.join(', ')}: ${DateTimeUtils.formatTime(int.parse(schedule!.startTime.split(':')[0]), int.parse(schedule!.startTime.split(':')[1]))} - ${DateTimeUtils.formatTime(int.parse(schedule!.endTime.split(':')[0]), int.parse(schedule!.endTime.split(':')[1]))}',
                                      style: AppTextStyles.body,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.softPink.withValues(
                                    alpha: 0.2,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Room: ${schedule!.room}',
                                  style: AppTextStyles.body.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Assignments List
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: AppColors.softPink,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        LucideIcons.checkSquare,
                                        color: AppColors.deepPlum,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Assignments',
                                        style: AppTextStyles.cardTitle.copyWith(
                                          fontSize: 24,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '${relatedAssignments.length} total',
                                    style: AppTextStyles.caption,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              if (relatedAssignments.isEmpty)
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 24,
                                    ),
                                    child: Text(
                                      'No assignments for this course yet.',
                                      style: AppTextStyles.body.copyWith(
                                        color: AppColors.deepPlum.withValues(
                                          alpha: 0.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              else
                                ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: relatedAssignments.length,
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final assignment =
                                        relatedAssignments[index];
                                    return Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: assignment.completed
                                            ? AppColors.softPink.withValues(
                                                alpha: 0.1,
                                              )
                                            : AppColors.pastelPurple.withValues(
                                                alpha: 0.1,
                                              ),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: assignment.completed
                                              ? AppColors.softPink
                                              : AppColors.pastelPurple,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  assignment.title,
                                                  style: AppTextStyles.body
                                                      .copyWith(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        decoration:
                                                            assignment.completed
                                                            ? TextDecoration
                                                                  .lineThrough
                                                            : null,
                                                      ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                Text(
                                                  'Due: ${DateTimeUtils.formatDueDate(DateTime.parse(assignment.dueDate))}',
                                                  style: AppTextStyles.caption
                                                      .copyWith(
                                                        color: AppColors
                                                            .deepPlum
                                                            .withValues(
                                                              alpha: 0.7,
                                                            ),
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (assignment.completed)
                                            const Icon(
                                              LucideIcons.checkSquare,
                                              color: AppColors.deepPlum,
                                            ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const BottomNav(currentPath: '/course-details'),
          ],
        ),
      ),
    );
  }
}
