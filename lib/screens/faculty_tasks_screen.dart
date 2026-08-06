import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../providers/task_provider.dart';
import '../theme/app_colors.dart';
import '../utils/app_routes.dart';
import '../widgets/empty_state_widget.dart';

class FacultyTasksScreen extends StatelessWidget {
  const FacultyTasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final faculty = context.watch<TaskProvider>().facultyList;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundDark,
        title: Text(
          'Faculty',
          style: GoogleFonts.outfit(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_rounded,
                color: AppColors.primaryBlue),
            onPressed: () => _showAddFacultyDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.assignment_add,
                color: AppColors.primaryBlue),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.assignTask),
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary Header
          FadeInDown(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _summaryItem(
                      '${faculty.length}', 'Total Faculty', Icons.people_rounded),
                  _verticalDivider(),
                  _summaryItem(
                    '${faculty.where((f) => f.isActive).length}',
                    'Active',
                    Icons.check_circle_rounded,
                  ),
                  _verticalDivider(),
                  _summaryItem(
                    '${faculty.fold(0, (s, f) => s + f.pendingTasks)}',
                    'Pending Tasks',
                    Icons.access_time_rounded,
                  ),
                ],
              ),
            ),
          ),

          // Faculty List
          Expanded(
            child: faculty.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.people_outline_rounded,
                    title: 'No Faculty Added',
                    message: 'Add faculty members to begin assigning and tracking work.',
                    actionLabel: 'Add Faculty',
                    onAction: () => _showAddFacultyDialog(context),
                  )
                : AnimationLimiter(
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: faculty.length,
                      itemBuilder: (context, index) {
                        return AnimationConfiguration.staggeredList(
                          position: index,
                          duration: const Duration(milliseconds: 400),
                          child: SlideAnimation(
                            verticalOffset: 30,
                            child: FadeInAnimation(
                              child: _FacultyCard(faculty: faculty[index]),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.8), size: 20),
        const SizedBox(height: 6),
        Text(
          value,
          style: GoogleFonts.outfit(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.outfit(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(
      width: 1,
      height: 50,
      color: Colors.white.withValues(alpha: 0.2),
    );
  }
}

class _FacultyCard extends StatelessWidget {
  final UserModel faculty;

  const _FacultyCard({required this.faculty});

  @override
  Widget build(BuildContext context) {
    final completion = faculty.totalTasksAssigned > 0
        ? faculty.completedTasks / faculty.totalTasksAssigned
        : 0.0;

    final performanceColor = faculty.performanceScore >= 90
        ? AppColors.statusCompleted
        : faculty.performanceScore >= 75
            ? AppColors.statusPending
            : AppColors.priorityHigh;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.2),
                child: Text(
                  faculty.avatarInitials,
                  style: GoogleFonts.outfit(
                    color: AppColors.primaryBlue,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      faculty.name,
                      style: GoogleFonts.outfit(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      faculty.designation,
                      style: GoogleFonts.outfit(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Performance Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: performanceColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: performanceColor.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      '${faculty.performanceScore.toStringAsFixed(0)}%',
                      style: GoogleFonts.outfit(
                        color: performanceColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'Score',
                      style: GoogleFonts.outfit(
                          color: performanceColor, fontSize: 9),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.glassBorder),
          const SizedBox(height: 14),

          // Task stats
          Row(
            children: [
              _taskStat('${faculty.totalTasksAssigned}', 'Total',
                  AppColors.primaryBlue),
              _taskStat('${faculty.completedTasks}', 'Done',
                  AppColors.statusCompleted),
              _taskStat('${faculty.pendingTasks}', 'Pending',
                  AppColors.statusPending),
              _taskStat('${faculty.overdueTasks}', 'Overdue',
                  AppColors.statusOverdue),
            ],
          ),

          const SizedBox(height: 12),

          // Progress bar
          LinearPercentIndicator(
            lineHeight: 6,
            percent: completion.clamp(0.0, 1.0),
            backgroundColor: AppColors.glassBorder.withValues(alpha: 0.3),
            progressColor: performanceColor,
            barRadius: const Radius.circular(6),
            padding: EdgeInsets.zero,
            animation: true,
            animationDuration: 1000,
            leading: Text(
              'Completion',
              style: GoogleFonts.outfit(
                  color: AppColors.textMuted, fontSize: 10),
            ),
            trailing: Text(
              '${(completion * 100).toInt()}%',
              style: GoogleFonts.outfit(
                color: performanceColor,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.assignment_outlined, size: 15),
                  label: Text('View Tasks',
                      style:
                          GoogleFonts.outfit(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryBlue,
                    side: const BorderSide(
                        color: AppColors.primaryBlue),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.assignTask),
                  icon: const Icon(Icons.add_rounded, size: 15),
                  label: Text('Assign',
                      style:
                          GoogleFonts.outfit(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _taskStat(String value, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.outfit(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.outfit(
                color: AppColors.textMuted, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

void _showAddFacultyDialog(BuildContext context) {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final deptController = TextEditingController(text: 'Computer Science & Engineering');
  final desigController = TextEditingController(text: 'Assistant Professor');
  final phoneController = TextEditingController();
  final dialogFormKey = GlobalKey<FormState>();

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.backgroundCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('Add New Faculty',
          style: GoogleFonts.outfit(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      content: SingleChildScrollView(
        child: Form(
          key: dialogFormKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Faculty Name',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter faculty name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: emailController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
                validator: (v) => (v == null || !v.contains('@')) ? 'Enter valid email' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: deptController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Department',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter department' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: desigController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Designation',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter designation' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text('Cancel', style: GoogleFonts.outfit(color: AppColors.textMuted)),
        ),
        ElevatedButton(
          onPressed: () async {
            if (dialogFormKey.currentState!.validate()) {
              await context.read<TaskProvider>().addFaculty(
                    name: nameController.text.trim(),
                    email: emailController.text.trim(),
                    department: deptController.text.trim(),
                    designation: desigController.text.trim(),
                    phone: phoneController.text.trim(),
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            }
          },
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue),
          child: Text('Add Faculty',
              style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600)),
        ),
      ],
    ),
  );
}
