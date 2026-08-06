import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/section_header.dart';
import '../widgets/empty_state_widget.dart';

class FacultyPerformanceScreen extends StatefulWidget {
  const FacultyPerformanceScreen({super.key});

  @override
  State<FacultyPerformanceScreen> createState() =>
      _FacultyPerformanceScreenState();
}

class _FacultyPerformanceScreenState extends State<FacultyPerformanceScreen> {
  String _sortBy = 'score';

  List _getSortedFaculty(List faculty) {
    final list = List.from(faculty);
    if (_sortBy == 'score') {
      list.sort((a, b) => b.performanceScore.compareTo(a.performanceScore));
    } else if (_sortBy == 'tasks') {
      list.sort(
          (a, b) => b.totalTasksAssigned.compareTo(a.totalTasksAssigned));
    } else {
      list.sort((a, b) => b.completedTasks.compareTo(a.completedTasks));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final rawFaculty = context.watch<TaskProvider>().faculty;

    if (rawFaculty.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.backgroundDark,
        appBar: AppBar(
          backgroundColor: AppColors.backgroundDark,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded,
                color: AppColors.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Faculty Performance',
            style: GoogleFonts.outfit(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: Center(
          child: FadeIn(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.leaderboard_outlined,
                        color: AppColors.primaryBlue, size: 56),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'No Performance Data',
                    style: GoogleFonts.outfit(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Performance metrics will appear once\nfaculty members are added and tasks assigned.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(
                        color: AppColors.textMuted,
                        fontSize: 13,
                        height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final sortedFaculty = _getSortedFaculty(rawFaculty);
    final topPerformer = sortedFaculty.first;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundWhite,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Faculty Performance',
          style: GoogleFonts.outfit(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            color: AppColors.backgroundWhite,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.glassBorder),
            ),
            icon: const Icon(Icons.sort_rounded, color: AppColors.primaryBlue),
            onSelected: (v) => setState(() => _sortBy = v),
            itemBuilder: (_) => [
              _sortItem('score', 'By Score', Icons.star_rounded),
              _sortItem('tasks', 'By Tasks', Icons.assignment_rounded),
              _sortItem('completed', 'By Completed', Icons.check_circle_rounded),
            ],
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Top Performer Card
            FadeInDown(
              child: GlassCard(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7C3AED), Color(0xFF2563EB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                child: Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor:
                              Colors.white.withValues(alpha: 0.2),
                          child: Text(
                            topPerformer.avatarInitials,
                            style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFFD700),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.emoji_events_rounded,
                                size: 12, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '🏆 Top Performer',
                            style: GoogleFonts.outfit(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            topPerformer.name,
                            style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            topPerformer.designation,
                            style: GoogleFonts.outfit(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          topPerformer.performanceScore.toStringAsFixed(1),
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Score',
                          style: GoogleFonts.outfit(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Radar / Performance chart
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: 'Completion Rates'),
                    ...sortedFaculty.asMap().entries.map((e) {
                      final f = e.value;
                      final rank = e.key + 1;
                      final completion = f.totalTasksAssigned > 0
                          ? f.completedTasks / f.totalTasksAssigned
                          : 0.0;
                      final scoreColor = f.performanceScore >= 90
                          ? AppColors.statusCompleted
                          : f.performanceScore >= 75
                              ? AppColors.statusPending
                              : AppColors.priorityHigh;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          children: [
                            // Rank
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: rank == 1
                                    ? const Color(0xFFFFD700).withValues(alpha: 0.2)
                                    : rank == 2
                                        ? Colors.grey.withValues(alpha: 0.2)
                                        : AppColors.backgroundElevated,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '$rank',
                                  style: GoogleFonts.outfit(
                                    color: rank == 1
                                        ? const Color(0xFFFFD700)
                                        : AppColors.textMuted,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            CircleAvatar(
                              radius: 16,
                              backgroundColor:
                                  AppColors.primaryBlue.withValues(alpha: 0.2),
                              child: Text(
                                f.avatarInitials,
                                style: GoogleFonts.outfit(
                                  color: AppColors.primaryBlue,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    f.name.split(' ').last,
                                    style: GoogleFonts.outfit(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  LinearPercentIndicator(
                                    lineHeight: 5,
                                    percent: completion.clamp(0.0, 1.0),
                                    backgroundColor: AppColors.glassBorder
                                        .withValues(alpha: 0.3),
                                    progressColor: scoreColor,
                                    barRadius: const Radius.circular(4),
                                    padding: EdgeInsets.zero,
                                    animation: true,
                                    animationDuration: 1000 + (e.key * 200),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${f.performanceScore.toStringAsFixed(0)}%',
                              style: GoogleFonts.outfit(
                                color: scoreColor,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Detailed Faculty Cards
            const SectionHeader(title: 'Detailed Breakdown'),
            AnimationLimiter(
              child: Column(
                children: AnimationConfiguration.toStaggeredList(
                  duration: const Duration(milliseconds: 350),
                  childAnimationBuilder: (widget) => SlideAnimation(
                    verticalOffset: 20,
                    child: FadeInAnimation(child: widget),
                  ),
                  children: sortedFaculty.map((f) {
                    final completion = f.totalTasksAssigned > 0
                        ? (f.completedTasks / f.totalTasksAssigned * 100)
                            .toInt()
                        : 0;
                    final scoreColor = f.performanceScore >= 90
                        ? AppColors.statusCompleted
                        : f.performanceScore >= 75
                            ? AppColors.statusPending
                            : AppColors.priorityHigh;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundWhite,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.glassBorder),
                        boxShadow: AppColors.softShadow,
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor:
                                    scoreColor.withValues(alpha: 0.2),
                                child: Text(
                                  f.avatarInitials,
                                  style: GoogleFonts.outfit(
                                    color: scoreColor,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      f.name,
                                      style: GoogleFonts.outfit(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      f.designation,
                                      style: GoogleFonts.outfit(
                                        color: AppColors.textMuted,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              CircularPercentIndicator(
                                radius: 28,
                                lineWidth: 4,
                                percent: f.performanceScore / 100,
                                center: Text(
                                  '${f.performanceScore.toInt()}',
                                  style: GoogleFonts.outfit(
                                    color: scoreColor,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11,
                                  ),
                                ),
                                progressColor: scoreColor,
                                backgroundColor:
                                    scoreColor.withValues(alpha: 0.15),
                                animation: true,
                                animationDuration: 1000,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          const Divider(height: 1, color: AppColors.glassBorder),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _perfStat('${f.totalTasksAssigned}', 'Total',
                                  AppColors.primaryBlue),
                              _perfStat('${f.completedTasks}', 'Done',
                                  AppColors.statusCompleted),
                              _perfStat('${f.pendingTasks}', 'Pending',
                                  AppColors.statusPending),
                              _perfStat('${f.overdueTasks}', 'Overdue',
                                  AppColors.statusOverdue),
                              _perfStat('$completion%', 'Rate', scoreColor),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 10),
                                  decoration: BoxDecoration(
                                    color: f.isActive
                                        ? AppColors.statusCompleted
                                            .withValues(alpha: 0.15)
                                        : AppColors.statusRejected
                                            .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Center(
                                    child: Text(
                                      f.isActive ? '● Active' : '○ Inactive',
                                      style: GoogleFonts.outfit(
                                        color: f.isActive
                                            ? AppColors.statusCompleted
                                            : AppColors.statusRejected,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 10),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryBlue
                                        .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'View Profile',
                                      style: GoogleFonts.outfit(
                                        color: AppColors.primaryBlue,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _perfStat(String value, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.outfit(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          Text(
            label,
            style:
                GoogleFonts.outfit(color: AppColors.textMuted, fontSize: 9),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _sortItem(
      String value, String label, IconData icon) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryBlue, size: 16),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.outfit(color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
