import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import '../utils/date_time.dart';

class AssignmentCard extends StatelessWidget {
  final String title;
  final String course;
  final String dueDate;
  final bool completed;

  const AssignmentCard({
    super.key,
    required this.title,
    required this.course,
    required this.dueDate,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    final date = DateTime.parse(dueDate);
    final priority = DateTimeUtils.calculatePriority(date);

    Color bgColor;
    Color textColor;
    Color borderColor;
    IconData icon;
    String label;

    switch (priority) {
      case Priority.urgent:
        bgColor = Colors.red.shade100;
        textColor = Colors.red.shade600;
        borderColor = Colors.red.shade200;
        icon = LucideIcons.alertCircle;
        label = 'Urgent';
        break;
      case Priority.upcoming:
        bgColor = AppColors.pastelPurple.withValues(alpha: 0.3);
        textColor = AppColors.deepPlum;
        borderColor = AppColors.pastelPurple;
        icon = LucideIcons.clock;
        label = 'Upcoming';
        break;
      case Priority.planned:
        bgColor = AppColors.softPink.withValues(alpha: 0.3);
        textColor = AppColors.deepPlum;
        borderColor = AppColors.softPink;
        icon = LucideIcons.checkSquare;
        label = 'Planned';
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Opacity(
        opacity: completed ? 0.6 : 1.0,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        decoration: completed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Due: ${DateTimeUtils.formatDueDate(date)}',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: borderColor, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 12, color: textColor),
                    const SizedBox(width: 4),
                    Text(
                      label,
                      style: AppTextStyles.caption.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
