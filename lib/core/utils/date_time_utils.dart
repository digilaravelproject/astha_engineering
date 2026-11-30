import 'package:intl/intl.dart';

class DateTimeUtils {
  DateTimeUtils._();

  // Pattern: "23 Nov 2026"
  static String formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd MMM yyyy').format(date);
  }

  // Pattern: "Monday, 23 Nov 2026"
  static String formatFullDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('EEEE, dd MMM yyyy').format(date);
  }

  // Pattern: "Nov 2026"
  static String formatMonthYear(DateTime? date) {
    if (date == null) return '';
    return DateFormat('MMM yyyy').format(date);
  }

  // Pattern: "10:30 AM"
  static String formatTime(DateTime? date) {
    if (date == null) return '';
    return DateFormat('hh:mm a').format(date);
  }

  // Relative Time "14m ago", "2h ago", "Yesterday"
  static String timeAgo(DateTime? date) {
    if (date == null) return '';
    final difference = DateTime.now().difference(date);
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays == 1) return 'Yesterday';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    return formatDate(date);
  }
}
