import 'package:intl/intl.dart';

enum Priority { urgent, upcoming, planned }

class DateTimeUtils {
  static Priority calculatePriority(DateTime dueDate) {
    final now = DateTime.now();
    final difference = dueDate.difference(now).inDays;

    if (difference < 0) return Priority.urgent; // Overdue
    if (difference <= 2) return Priority.urgent;
    if (difference <= 7) return Priority.upcoming;
    return Priority.planned;
  }

  static String formatDueDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final difference = target.difference(today).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Tomorrow';
    if (difference == -1) return 'Yesterday';
    if (difference < 0) return 'Overdue';
    if (difference <= 7) return 'In $difference days';

    return DateFormat('MMM d').format(date);
  }

  static String formatTime(int hours, int minutes) {
    final date = DateTime(2022, 1, 1, hours, minutes);
    return DateFormat('h:mm a').format(date);
  }

  static DateTime? parseTime(String timeString) {
    try {
      final parts = timeString.split(':');
      final hours = int.parse(parts[0]);
      final minutes = int.parse(parts[1]);
      return DateTime(2022, 1, 1, hours, minutes);
    } catch (e) {
      return null;
    }
  }
}
