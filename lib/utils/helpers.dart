import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';

class AppHelpers {
  // Format date to readable string
  static String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  static String formatRelativeTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return DateFormat('dd MMM').format(date);
    }
  }

  static String formatDeadline(DateTime deadline) {
    final now = DateTime.now();
    final diff = deadline.difference(now);

    if (diff.isNegative) {
      return '${diff.inDays.abs()}d overdue';
    } else if (diff.inDays == 0) {
      return 'Due today';
    } else if (diff.inDays == 1) {
      return 'Due tomorrow';
    } else {
      return 'Due in ${diff.inDays}d';
    }
  }

  // Priority helpers
  static Color priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return AppColors.priorityHigh;
      case 'medium':
        return AppColors.priorityMedium;
      case 'low':
        return AppColors.priorityLow;
      default:
        return AppColors.textMuted;
    }
  }

  static Color priorityBgColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return AppColors.priorityHighBg;
      case 'medium':
        return AppColors.priorityMediumBg;
      case 'low':
        return AppColors.priorityLowBg;
      default:
        return AppColors.glassSurface;
    }
  }

  // Status helpers
  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.statusPending;
      case 'in_progress':
        return AppColors.statusInProgress;
      case 'completed':
        return AppColors.statusCompleted;
      case 'overdue':
        return AppColors.statusOverdue;
      case 'rejected':
        return AppColors.statusRejected;
      default:
        return AppColors.textMuted;
    }
  }

  static Color statusBgColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.statusPendingBg;
      case 'in_progress':
        return AppColors.statusInProgressBg;
      case 'completed':
        return AppColors.statusCompletedBg;
      case 'overdue':
        return AppColors.statusOverdueBg;
      case 'rejected':
        return AppColors.statusRejectedBg;
      default:
        return AppColors.glassSurface;
    }
  }

  static String statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'in_progress':
        return 'In Progress';
      case 'completed':
        return 'Completed';
      case 'overdue':
        return 'Overdue';
      case 'rejected':
        return 'Rejected';
      default:
        return status;
    }
  }

  static IconData statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.access_time_rounded;
      case 'in_progress':
        return Icons.sync_rounded;
      case 'completed':
        return Icons.check_circle_rounded;
      case 'overdue':
        return Icons.error_rounded;
      case 'rejected':
        return Icons.cancel_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  // Notification icon
  static IconData notificationIcon(String type) {
    switch (type) {
      case 'task_assigned':
        return Icons.assignment_add;
      case 'task_completed':
        return Icons.task_alt;
      case 'task_updated':
        return Icons.update;
      case 'deadline_reminder':
        return Icons.alarm;
      default:
        return Icons.notifications;
    }
  }

  static Color notificationColor(String type) {
    switch (type) {
      case 'task_assigned':
        return AppColors.primaryBlue;
      case 'task_completed':
        return AppColors.statusCompleted;
      case 'task_updated':
        return AppColors.priorityMedium;
      case 'deadline_reminder':
        return AppColors.priorityHigh;
      default:
        return AppColors.textMuted;
    }
  }

  // Priority icon
  static IconData priorityIcon(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Icons.keyboard_double_arrow_up_rounded;
      case 'medium':
        return Icons.drag_handle_rounded;
      case 'low':
        return Icons.keyboard_double_arrow_down_rounded;
      default:
        return Icons.drag_handle_rounded;
    }
  }

  // Show snackbar
  static void showSnackBar(BuildContext context, String message,
      {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? AppColors.priorityHigh : AppColors.statusCompleted,
      ),
    );
  }
}
