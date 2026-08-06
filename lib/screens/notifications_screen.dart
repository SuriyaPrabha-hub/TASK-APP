import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../theme/app_colors.dart';
import '../utils/app_routes.dart';
import '../utils/helpers.dart';
import '../widgets/empty_state_widget.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final notifications = provider.notifications;
    final unread = notifications.where((n) => !n.isRead).length;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundWhite,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notifications',
              style: GoogleFonts.outfit(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
            if (unread > 0)
              Text(
                '$unread unread',
                style: GoogleFonts.outfit(
                  color: AppColors.primaryBlue,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: () =>
                  context.read<TaskProvider>().markAllNotificationsRead(),
              child: Text(
                'Mark all read',
                style: GoogleFonts.outfit(
                  color: AppColors.primaryBlue,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                PopupMenuItem(
                  value: 'clear_all',
                  child: Row(
                    children: [
                      const Icon(Icons.delete_sweep_rounded,
                          color: AppColors.priorityHigh, size: 18),
                      const SizedBox(width: 8),
                      Text('Clear all',
                          style: GoogleFonts.outfit(color: AppColors.textPrimary)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: notifications.isEmpty
          ? _buildEmptyState()
          : AnimationLimiter(
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notif = notifications[index];
                  final color = AppHelpers.notificationColor(notif.type);
                  final icon = AppHelpers.notificationIcon(notif.type);

                  return AnimationConfiguration.staggeredList(
                    position: index,
                    duration: const Duration(milliseconds: 350),
                    child: SlideAnimation(
                      horizontalOffset: 30,
                      child: FadeInAnimation(
                        child: GestureDetector(
                          onTap: () {
                            context
                                .read<TaskProvider>()
                                .markNotificationRead(notif.id);
                            if (notif.taskId != null) {
                              final tasks = context.read<TaskProvider>().tasks;
                              final task = tasks
                                  .where((t) => t.id == notif.taskId)
                                  .toList();
                              if (task.isNotEmpty) {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.taskDetail,
                                  arguments: task.first,
                                );
                              }
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 4),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: notif.isRead
                                  ? AppColors.backgroundCard
                                  : color.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: notif.isRead
                                    ? AppColors.glassBorder
                                    : color.withValues(alpha: 0.25),
                                width: notif.isRead ? 1 : 1.5,
                              ),
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 16),
                              child: const Icon(Icons.delete_rounded,
                                  color: AppColors.priorityHigh, size: 22),
                            ),
                            onDismissed: (_) {
                              context.read<TaskProvider>().removeNotification(notif.id);
                            },
                            child: GestureDetector(
                              onTap: () {
                                context.read<TaskProvider>().markNotificationRead(notif.id);
                                if (notif.taskId != null) {
                                  final tasks = context.read<TaskProvider>().tasks;
                                  final task = tasks.cast<dynamic>().firstWhere(
                                        (t) => t.id == notif.taskId,
                                        orElse: () => null,
                                      );
                                  if (task != null) {
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.taskDetail,
                                      arguments: task,
                                    );
                                  }
                                }
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: notif.isRead
                                      ? AppColors.backgroundWhite
                                      : color.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: notif.isRead
                                        ? AppColors.glassBorder
                                        : color.withValues(alpha: 0.3),
                                    width: notif.isRead ? 1 : 1.5,
                                  ),
                                  boxShadow: AppColors.softShadow,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              notif.title,
                                              style: GoogleFonts.outfit(
                                                color: AppColors.textPrimary,
                                                fontWeight: notif.isRead
                                                    ? FontWeight.w500
                                                    : FontWeight.w700,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                          if (!notif.isRead)
                                            Container(
                                              width: 8,
                                              height: 8,
                                              decoration: BoxDecoration(
                                                color: color,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                        ],
                                      ),
                                      child: Icon(icon, color: color, size: 18),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  notif.title,
                                                  style: GoogleFonts.outfit(
                                                    color: AppColors.textPrimary,
                                                    fontWeight: notif.isRead
                                                        ? FontWeight.w500
                                                        : FontWeight.w700,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ),
                                              if (!notif.isRead)
                                                Container(
                                                  width: 8,
                                                  height: 8,
                                                  decoration: BoxDecoration(
                                                    color: color,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            notif.message,
                                            style: GoogleFonts.outfit(
                                              color: AppColors.textSecondary,
                                              fontSize: 12,
                                              height: 1.4,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.access_time_rounded,
                                                size: 11,
                                                color: AppColors.textMuted,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                AppHelpers.formatRelativeTime(notif.timestamp),
                                                style: GoogleFonts.outfit(
                                                  color: AppColors.textMuted,
                                                  fontSize: 11,
                                                ),
                                              ),
                                              const Spacer(),
                                              if (notif.taskId != null)
                                                Text(
                                                  'View Task →',
                                                  style: GoogleFonts.outfit(
                                                    color: AppColors.primaryBlue,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                            ],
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
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: FadeIn(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.notifications_none_rounded,
                color: AppColors.textMuted, size: 64),
            const SizedBox(height: 16),
            Text(
              'You\'re all caught up!',
              style: GoogleFonts.outfit(
                color: AppColors.textSecondary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'No notifications yet.\nThey will appear when you assign tasks.',
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                  color: AppColors.textMuted, fontSize: 13, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
