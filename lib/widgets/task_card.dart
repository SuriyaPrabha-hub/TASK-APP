import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../models/task_model.dart';
import '../theme/app_colors.dart';
import '../utils/helpers.dart';
import 'priority_chip.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback? onTap;
  final bool showProgress;
  final bool compact;

  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.showProgress = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final priorityColor = AppHelpers.priorityColor(task.priority);
    final isOverdue = task.status == 'overdue';

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.backgroundWhite,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isOverdue
                ? AppColors.priorityHigh.withValues(alpha: 0.4)
                : AppColors.glassBorder,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryBlue.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Left priority indicator
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(
                  width: 5,
                  decoration: BoxDecoration(
                    color: priorityColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      bottomLeft: Radius.circular(24),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header row
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: GoogleFonts.outfit(
                              color: AppColors.textPrimary,
                              fontSize: compact ? 14 : 15,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        PriorityChip(priority: task.priority),
                      ],
                    ),

                    if (!compact) ...[
                      const SizedBox(height: 6),
                      Text(
                        task.description,
                        style: GoogleFonts.outfit(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],

                    const SizedBox(height: 12),

                    // Assigned info row
                    Row(
                      children: [
                        _infoChip(
                          Icons.person_outline_rounded,
                          task.assignedTo,
                          AppColors.primaryBlue,
                        ),
                        const SizedBox(width: 8),
                        _infoChip(
                          Icons.category_outlined,
                          task.category,
                          AppColors.primaryPurple,
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Footer row
                    Row(
                      children: [
                        // Status
                        _buildStatusBadge(task.status),
                        const Spacer(),
                        // Deadline
                        Row(
                          children: [
                            Icon(
                              isOverdue
                                  ? Icons.error_outline_rounded
                                  : Icons.calendar_today_rounded,
                              size: 13,
                              color: isOverdue
                                  ? AppColors.priorityHigh
                                  : AppColors.textMuted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              AppHelpers.formatDeadline(task.deadline),
                              style: GoogleFonts.outfit(
                                color: isOverdue
                                    ? AppColors.priorityHigh
                                    : AppColors.textMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Progress bar
                    if (showProgress && task.progressPercentage > 0) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: LinearPercentIndicator(
                              lineHeight: 5,
                              percent: task.progressPercentage / 100,
                              backgroundColor:
                                  AppColors.glassBorder.withValues(alpha: 0.5),
                              progressColor: priorityColor,
                              barRadius: const Radius.circular(5),
                              padding: EdgeInsets.zero,
                              animation: true,
                              animationDuration: 800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${task.progressPercentage}%',
                            style: GoogleFonts.outfit(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.outfit(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final color = AppHelpers.statusColor(status);
    final bgColor = AppHelpers.statusBgColor(status);
    final icon = AppHelpers.statusIcon(status);
    final label = AppHelpers.statusLabel(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.outfit(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
