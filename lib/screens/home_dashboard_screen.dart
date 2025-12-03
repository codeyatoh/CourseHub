import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import '../providers/schedule_provider.dart';
import '../providers/assignment_provider.dart';
import '../utils/date_time.dart';
import '../widgets/bottom_nav.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  DateTime _currentTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Update time every minute
    Future.doWhile(() async {
      await Future.delayed(const Duration(minutes: 1));
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
        return true;
      }
      return false;
    });
  }

  String get _greeting {
    final hour = _currentTime.hour;
    if (hour < 12) return 'Good Morning! 🌸';
    if (hour < 18) return 'Good Afternoon! 🌸';
    return 'Good Evening! 🌸';
  }

  Schedule? _getCurrentClass(List<Schedule> schedules) {
    final now = TimeOfDay.fromDateTime(_currentTime);
    final today = DateFormat('EEEE').format(_currentTime);

    for (var schedule in schedules) {
      if (!schedule.days.contains(today)) continue;

      final startParts = schedule.startTime.split(':');
      final endParts = schedule.endTime.split(':');
      final start = TimeOfDay(
        hour: int.parse(startParts[0]),
        minute: int.parse(startParts[1]),
      );
      final end = TimeOfDay(
        hour: int.parse(endParts[0]),
        minute: int.parse(endParts[1]),
      );

      final nowMinutes = now.hour * 60 + now.minute;
      final startMinutes = start.hour * 60 + start.minute;
      final endMinutes = end.hour * 60 + end.minute;

      if (nowMinutes >= startMinutes && nowMinutes <= endMinutes) {
        return schedule;
      }
    }
    return null;
  }

  Schedule? _getNextClass(List<Schedule> schedules) {
    final now = TimeOfDay.fromDateTime(_currentTime);
    final today = DateFormat('EEEE').format(_currentTime);

    final todaysSchedules = schedules
        .where((s) => s.days.contains(today))
        .toList();

    todaysSchedules.sort((a, b) {
      final startA = a.startTime.split(':');
      final startB = b.startTime.split(':');
      final minA = int.parse(startA[0]) * 60 + int.parse(startA[1]);
      final minB = int.parse(startB[0]) * 60 + int.parse(startB[1]);
      return minA.compareTo(minB);
    });

    final nowMinutes = now.hour * 60 + now.minute;

    for (var schedule in todaysSchedules) {
      final startParts = schedule.startTime.split(':');
      final startMinutes =
          int.parse(startParts[0]) * 60 + int.parse(startParts[1]);

      if (startMinutes > nowMinutes) {
        return schedule;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final scheduleProvider = Provider.of<ScheduleProvider>(context);
    final assignmentProvider = Provider.of<AssignmentProvider>(context);

    final currentClass = _getCurrentClass(scheduleProvider.schedules);
    final nextClass = _getNextClass(scheduleProvider.schedules);

    final today = DateFormat('EEEE').format(_currentTime);
    final todaysSchedules = scheduleProvider.schedules
        .where((s) => s.days.contains(today))
        .toList();

    final upcomingAssignments =
        assignmentProvider.assignments.where((a) => !a.completed).toList()
          ..sort(
            (a, b) =>
                DateTime.parse(a.dueDate).compareTo(DateTime.parse(b.dueDate)),
          );

    final displayAssignments = upcomingAssignments.take(2).toList();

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
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _greeting,
                            style: AppTextStyles.pageTitle,
                          ),
                        ),
                        Text(
                          DateFormat('EEEE, MMMM d').format(_currentTime),
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.deepPlum.withValues(alpha: 0.7),
                          ),
                        ),
                        const SizedBox(height: 32),

                        if (currentClass != null) ...[
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.pastelPurple,
                                  AppColors.softPink,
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
                                Row(
                                  children: [
                                    const Icon(
                                      LucideIcons.clock,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Current Class',
                                      style: AppTextStyles.subtitle.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        currentClass.subject,
                                        style: AppTextStyles.cardTitle.copyWith(
                                          fontSize: 24,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${DateTimeUtils.formatTime(int.parse(currentClass.startTime.split(':')[0]), int.parse(currentClass.startTime.split(':')[1]))} - ${DateTimeUtils.formatTime(int.parse(currentClass.endTime.split(':')[0]), int.parse(currentClass.endTime.split(':')[1]))} • ${currentClass.room}',
                                        style: AppTextStyles.body.copyWith(
                                          color: AppColors.deepPlum.withValues(
                                            alpha: 0.8,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],

                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isDesktop = constraints.maxWidth >= 768;
                            if (isDesktop) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _buildDashboardCard(
                                      context,
                                      title: nextClass != null
                                          ? 'Next Class'
                                          : "Today's Schedule",
                                      subtitle: nextClass != null
                                          ? 'Your upcoming class'
                                          : 'View your classes for today',
                                      icon: LucideIcons.calendar,
                                      badgeText:
                                          '${todaysSchedules.length} classes today',
                                      gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          AppColors.softPink,
                                          AppColors.lightRose,
                                        ],
                                      ),
                                      onTap: () => context.go('/schedule'),
                                      content: nextClass != null
                                          ? _buildClassPreview(nextClass)
                                          : Column(
                                              children: todaysSchedules
                                                  .take(2)
                                                  .map(
                                                    (s) => _buildClassPreview(
                                                      s,
                                                      compact: true,
                                                    ),
                                                  )
                                                  .toList(),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 24),
                                  Expanded(
                                    child: _buildDashboardCard(
                                      context,
                                      title: 'Upcoming Assignments',
                                      subtitle: 'Track your pending tasks',
                                      icon: LucideIcons.bell,
                                      badgeText:
                                          '${assignmentProvider.assignments.where((a) => !a.completed).length} pending',
                                      gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          AppColors.pastelPurple,
                                          AppColors.softPink,
                                        ],
                                      ),
                                      onTap: () => context.go('/assignments'),
                                      content: displayAssignments.isNotEmpty
                                          ? Column(
                                              children: displayAssignments
                                                  .map(
                                                    (a) =>
                                                        _buildAssignmentPreview(
                                                          a,
                                                        ),
                                                  )
                                                  .toList(),
                                            )
                                          : Center(
                                              child: Text(
                                                'No upcoming assignments',
                                                style: AppTextStyles.body
                                                    .copyWith(
                                                      color: AppColors.deepPlum
                                                          .withValues(
                                                            alpha: 0.6,
                                                          ),
                                                    ),
                                              ),
                                            ),
                                    ),
                                  ),
                                ],
                              );
                            } else {
                              return Column(
                                children: [
                                  _buildDashboardCard(
                                    context,
                                    title: nextClass != null
                                        ? 'Next Class'
                                        : "Today's Schedule",
                                    subtitle: nextClass != null
                                        ? 'Your upcoming class'
                                        : 'View your classes for today',
                                    icon: LucideIcons.calendar,
                                    badgeText:
                                        '${todaysSchedules.length} classes today',
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppColors.softPink,
                                        AppColors.lightRose,
                                      ],
                                    ),
                                    onTap: () => context.go('/schedule'),
                                    content: nextClass != null
                                        ? _buildClassPreview(nextClass)
                                        : Column(
                                            children: todaysSchedules
                                                .take(2)
                                                .map(
                                                  (s) => _buildClassPreview(
                                                    s,
                                                    compact: true,
                                                  ),
                                                )
                                                .toList(),
                                          ),
                                  ),
                                  const SizedBox(height: 24),
                                  _buildDashboardCard(
                                    context,
                                    title: 'Upcoming Assignments',
                                    subtitle: 'Track your pending tasks',
                                    icon: LucideIcons.bell,
                                    badgeText:
                                        '${assignmentProvider.assignments.where((a) => !a.completed).length} pending',
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppColors.pastelPurple,
                                        AppColors.softPink,
                                      ],
                                    ),
                                    onTap: () => context.go('/assignments'),
                                    content: displayAssignments.isNotEmpty
                                        ? Column(
                                            children: displayAssignments
                                                .map(
                                                  (a) =>
                                                      _buildAssignmentPreview(
                                                        a,
                                                      ),
                                                )
                                                .toList(),
                                          )
                                        : Center(
                                            child: Text(
                                              'No upcoming assignments',
                                              style: AppTextStyles.body
                                                  .copyWith(
                                                    color: AppColors.deepPlum
                                                        .withValues(alpha: 0.6),
                                                  ),
                                            ),
                                          ),
                                  ),
                                ],
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const BottomNav(currentPath: '/home'),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required String badgeText,
    required Gradient gradient,
    required VoidCallback onTap,
    required Widget content,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: gradient,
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
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: AppColors.deepPlum, size: 32),
                ),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.deepPlum.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badgeText,
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(title, style: AppTextStyles.cardTitle),
            Text(
              subtitle,
              style: AppTextStyles.body.copyWith(
                color: AppColors.deepPlum.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 24),
            content,
          ],
        ),
      ),
    );
  }

  Widget _buildClassPreview(Schedule schedule, {bool compact = false}) {
    return Container(
      margin: EdgeInsets.only(bottom: compact ? 8 : 0),
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            schedule.subject,
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(
            '${DateTimeUtils.formatTime(int.parse(schedule.startTime.split(':')[0]), int.parse(schedule.startTime.split(':')[1]))} - ${DateTimeUtils.formatTime(int.parse(schedule.endTime.split(':')[0]), int.parse(schedule.endTime.split(':')[1]))} • ${schedule.room}',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.deepPlum.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssignmentPreview(Assignment assignment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            assignment.title,
            style: AppTextStyles.bodySmall.copyWith(
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  assignment.course,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.deepPlum.withValues(alpha: 0.7),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Due: ${DateTimeUtils.formatDueDate(DateTime.parse(assignment.dueDate))}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.deepPlum.withValues(alpha: 0.7),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
