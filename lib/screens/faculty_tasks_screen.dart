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

class FacultyTasksScreen extends StatelessWidget {
  const FacultyTasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final faculty = context.watch<TaskProvider>().faculty;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundWhite,
        title: Text(
          'Faculty',
          style: GoogleFonts.outfit(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_rounded,
                color: AppColors.primaryBlue),
            tooltip: 'Add Faculty',
            onPressed: () => _showAddFacultyDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.assignment_add,
                color: AppColors.primaryBlue),
            tooltip: 'Assign Task',
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.assignTask),
          ),
        ],
      ),
      floatingActionButton: faculty.isEmpty
          ? FloatingActionButton.extended(
              onPressed: () => _showAddFacultyDialog(context),
              backgroundColor: AppColors.primaryBlue,
              icon: const Icon(Icons.person_add_rounded, color: Colors.white),
              label: Text('Add Faculty',
                  style: GoogleFonts.outfit(
                      color: Colors.white, fontWeight: FontWeight.w600)),
            )
          : null,
      body: faculty.isEmpty
          ? _buildEmptyState(context)
          : Column(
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
                            '${faculty.length}',
                            'Total Faculty',
                            Icons.people_rounded),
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
                  child: AnimationLimiter(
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
                              child: _FacultyCard(
                                faculty: faculty[index],
                                onDelete: () => context
                                    .read<TaskProvider>()
                                    .deleteFaculty(faculty[index].id),
                              ),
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

  Widget _buildEmptyState(BuildContext context) {
    return Center(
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
                child: const Icon(Icons.people_outline_rounded,
                    color: AppColors.primaryBlue, size: 56),
              ),
              const SizedBox(height: 20),
              Text(
                'No Faculty Added Yet',
                style: GoogleFonts.outfit(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add faculty members to start assigning tasks and tracking performance.',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                    color: AppColors.textMuted, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: () => _showAddFacultyDialog(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 28, vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.person_add_rounded,
                    color: Colors.white, size: 20),
                label: Text(
                  '+ Add First Faculty Member',
                  style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddFacultyDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final deptCtrl = TextEditingController();
    final desigCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundCard,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Add Faculty Member',
          style: GoogleFonts.outfit(
              color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dialogField(nameCtrl, 'Full Name', Icons.person_outlined),
              const SizedBox(height: 12),
              _dialogField(emailCtrl, 'Email Address', Icons.email_outlined,
                  keyboard: TextInputType.emailAddress),
              const SizedBox(height: 12),
              _dialogField(deptCtrl, 'Department', Icons.business_outlined),
              const SizedBox(height: 12),
              _dialogField(
                  desigCtrl, 'Designation', Icons.badge_outlined),
              const SizedBox(height: 12),
              _dialogField(phoneCtrl, 'Phone Number', Icons.phone_outlined,
                  keyboard: TextInputType.phone),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel',
                style: GoogleFonts.outfit(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isNotEmpty) {
                final parts = name.split(' ');
                final initials = parts
                    .map((e) => e.isNotEmpty ? e[0] : '')
                    .join()
                    .toUpperCase();
                final newFac = UserModel(
                  id: 'f_${DateTime.now().millisecondsSinceEpoch}',
                  name: name,
                  email: emailCtrl.text.trim(),
                  role: 'faculty',
                  department: deptCtrl.text.trim(),
                  designation: desigCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  avatarInitials: initials.isEmpty
                      ? 'F'
                      : (initials.length > 2
                          ? initials.substring(0, 2)
                          : initials),
                  joinedDate: DateTime.now(),
                );
                context.read<TaskProvider>().addFaculty(newFac);
                Navigator.pop(ctx);
              }
            },
            child: Text('Add',
                style:
                    GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _dialogField(
      TextEditingController ctrl, String label, IconData icon,
      {TextInputType keyboard = TextInputType.text}) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboard,
      style: GoogleFonts.outfit(color: AppColors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.outfit(color: AppColors.textMuted),
        prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20),
        filled: true,
        fillColor: AppColors.backgroundElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primaryBlue),
        ),
      ),
    );
  }

  Widget _summaryItem(String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.9), size: 20),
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
            color: Colors.white.withValues(alpha: 0.75),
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
      color: Colors.white.withValues(alpha: 0.25),
    );
  }
}

class _FacultyCard extends StatelessWidget {
  final UserModel faculty;
  final VoidCallback onDelete;

  const _FacultyCard({required this.faculty, required this.onDelete});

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
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.glassBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withValues(alpha: 0.06),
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
                backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.12),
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
                      faculty.designation.isNotEmpty
                          ? faculty.designation
                          : 'Faculty Member',
                      style: GoogleFonts.outfit(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    if (faculty.department.isNotEmpty)
                      Text(
                        faculty.department,
                        style: GoogleFonts.outfit(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
              // Performance Badge
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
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
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: AppColors.backgroundCard,
                          title: Text('Remove Faculty',
                              style: GoogleFonts.outfit(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.bold)),
                          content: Text(
                            'Remove ${faculty.name} from the faculty list?',
                            style: GoogleFonts.outfit(
                                color: AppColors.textSecondary),
                          ),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: Text('Cancel',
                                    style: GoogleFonts.outfit(
                                        color: AppColors.textMuted))),
                            TextButton(
                                onPressed: () {
                                  onDelete();
                                  Navigator.pop(ctx);
                                },
                                child: Text('Remove',
                                    style: GoogleFonts.outfit(
                                        color: AppColors.statusOverdue,
                                        fontWeight: FontWeight.w700))),
                          ],
                        ),
                      );
                    },
                    child: const Icon(Icons.delete_outline_rounded,
                        color: AppColors.textMuted, size: 18),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 14),
          Divider(height: 1, color: AppColors.glassBorder.withValues(alpha: 0.5)),
          const SizedBox(height: 14),

          // Task stats
          Row(
            children: [
              _taskStat('${faculty.totalTasksAssigned}', 'Total', AppColors.primaryBlue),
              _taskStat('${faculty.completedTasks}', 'Done', AppColors.statusCompleted),
              _taskStat('${faculty.pendingTasks}', 'Pending', AppColors.statusPending),
              _taskStat('${faculty.overdueTasks}', 'Overdue', AppColors.statusOverdue),
            ],
          ),

          const SizedBox(height: 12),

          // Progress bar
          LinearPercentIndicator(
            lineHeight: 6,
            percent: completion.clamp(0.0, 1.0),
            backgroundColor: AppColors.glassBorder.withValues(alpha: 0.4),
            progressColor: performanceColor,
            barRadius: const Radius.circular(6),
            padding: EdgeInsets.zero,
            animation: true,
            animationDuration: 1000,
            leading: Text(
              'Completion',
              style: GoogleFonts.outfit(color: AppColors.textMuted, fontSize: 10),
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
                      style: GoogleFonts.outfit(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryBlue,
                    side: const BorderSide(color: AppColors.primaryBlue),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.assignTask),
                  icon: const Icon(Icons.add_rounded, size: 15),
                  label: Text('Assign',
                      style: GoogleFonts.outfit(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
            style:
                GoogleFonts.outfit(color: AppColors.textMuted, fontSize: 10),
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
      backgroundColor: AppColors.backgroundWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.glassBorder),
      ),
      title: Text('Add New Faculty',
          style: GoogleFonts.outfit(color: AppColors.textPrimary, fontWeight: FontWeight.w800)),
      content: SingleChildScrollView(
        child: Form(
          key: dialogFormKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                style: GoogleFonts.outfit(color: AppColors.textPrimary),
                decoration: const InputDecoration(labelText: 'Faculty Name'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter faculty name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: emailController,
                style: GoogleFonts.outfit(color: AppColors.textPrimary),
                decoration: const InputDecoration(labelText: 'Email Address'),
                validator: (v) => (v == null || !v.contains('@')) ? 'Enter valid email' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: deptController,
                style: GoogleFonts.outfit(color: AppColors.textPrimary),
                decoration: const InputDecoration(labelText: 'Department'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter department' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: desigController,
                style: GoogleFonts.outfit(color: AppColors.textPrimary),
                decoration: const InputDecoration(labelText: 'Designation'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter designation' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneController,
                style: GoogleFonts.outfit(color: AppColors.textPrimary),
                decoration: const InputDecoration(labelText: 'Phone Number'),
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
              final name = nameController.text.trim();
              final parts = name.split(' ');
              final initials = parts.map((e) => e.isNotEmpty ? e[0] : '').join().toUpperCase();
              await context.read<TaskProvider>().addFaculty(
                    UserModel(
                      id: 'fac_${DateTime.now().millisecondsSinceEpoch}',
                      name: name,
                      email: emailController.text.trim(),
                      role: 'faculty',
                      department: deptController.text.trim(),
                      designation: desigController.text.trim(),
                      phone: phoneController.text.trim(),
                      avatarInitials: initials.isEmpty ? 'F' : (initials.length > 2 ? initials.substring(0, 2) : initials),
                      joinedDate: DateTime.now(),
                    ),
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBlue,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: Text('Add Faculty',
              style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600)),
        ),
      ],
    ),
  );
}
