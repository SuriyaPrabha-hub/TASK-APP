import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';
import '../providers/task_provider.dart';
import '../theme/app_colors.dart';
import '../utils/helpers.dart';
import '../widgets/gradient_button.dart';

class AssignTaskScreen extends StatefulWidget {
  const AssignTaskScreen({super.key});

  @override
  State<AssignTaskScreen> createState() => _AssignTaskScreenState();
}

class _AssignTaskScreenState extends State<AssignTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _remarksController = TextEditingController();
  String _selectedPriority = 'medium';
  String? _selectedFacultyId;
  String _selectedCategory = 'Academic';
  DateTime? _selectedDeadline;
  bool _isSubmitting = false;
  bool _submitted = false;

  final List<String> _categories = [
    'Academic',
    'Administration',
    'Research',
    'Curriculum',
    'Student Affairs',
    'Industry Relations',
    'Accreditation',
    'Online Learning',
    'Communication',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryBlue,
              onPrimary: Colors.white,
              surface: AppColors.backgroundWhite,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedDeadline = picked);
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      final taskProvider = context.read<TaskProvider>();
      final facultyList = taskProvider.facultyList;

      if (facultyList.isEmpty) {
        AppHelpers.showSnackBar(context, 'Please add a faculty member first');
        _showAddFacultyDialog(context);
        return;
      }
      if (_selectedFacultyId == null) {
        AppHelpers.showSnackBar(context, 'Please select a faculty member');
        return;
      }
      if (_selectedDeadline == null) {
        AppHelpers.showSnackBar(context, 'Please select a deadline');
        return;
      }

      setState(() => _isSubmitting = true);

      final facultyList = context.read<TaskProvider>().faculty;
      final assignedFaculty = facultyList.firstWhere(
        (f) => f.id == _selectedFacultyId,
        orElse: () => UserModel(
          id: 'temp',
          name: 'Faculty',
          email: '',
          role: 'faculty',
          department: '',
          designation: 'Faculty Member',
          phone: '',
          avatarInitials: 'F',
          joinedDate: DateTime.now(),
        ),
      );

      final currentUser = context.read<TaskProvider>().currentUser;

      final newTask = TaskModel(
        id: 't_${DateTime.now().millisecondsSinceEpoch}',
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        priority: _selectedPriority,
        status: 'pending',
        deadline: _selectedDeadline!,
        createdAt: DateTime.now(),
        assignedBy: currentUser.name,
        assignedTo: assignedFaculty.name,
        department: assignedFaculty.department,
        category: _selectedCategory,
        progressPercentage: 0,
        tags: [_selectedCategory.toLowerCase()],
        remarks: _remarksController.text.isNotEmpty
            ? _remarksController.text.trim()
            : null,
      );

      await context.read<TaskProvider>().addTask(newTask);

      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _submitted = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundWhite,
        title: Text(
          'Assign Task',
          style: GoogleFonts.outfit(
              color: AppColors.textPrimary, fontWeight: FontWeight.w800),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: _submitted ? _buildSuccessState() : _buildForm(),
      ),
    );
  }

  Widget _buildSuccessState() {
    return FadeIn(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 800),
                builder: (ctx, val, _) => Transform.scale(
                  scale: val,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.statusCompleted.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppColors.statusCompleted.withValues(alpha: 0.3),
                          width: 2),
                    ),
                    child: const Icon(Icons.check_rounded,
                        color: AppColors.statusCompleted, size: 52),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Task Assigned!',
                style: GoogleFonts.outfit(
                  color: AppColors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'The task has been successfully assigned.\nThe faculty will be notified.',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 36),
              GradientButton(
                label: 'Assign Another Task',
                icon: Icons.add_rounded,
                width: double.infinity,
                onPressed: () => setState(() {
                  _submitted = false;
                  _titleController.clear();
                  _descController.clear();
                  _remarksController.clear();
                  _selectedFacultyId = null;
                  _selectedDeadline = null;
                  _selectedPriority = 'medium';
                }),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Back to Dashboard',
                  style: GoogleFonts.outfit(
                      color: AppColors.textMuted, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: FadeInUp(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              _sectionLabel('Task Title'),
              TextFormField(
                controller: _titleController,
                style: GoogleFonts.outfit(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Enter task title',
                  prefixIcon: Icon(Icons.title_rounded,
                      color: AppColors.primaryBlue),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Title is required' : null,
              ),

              const SizedBox(height: 16),

              // Description
              _sectionLabel('Description'),
              TextFormField(
                controller: _descController,
                style: GoogleFonts.outfit(color: AppColors.textPrimary),
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText:
                      'Describe the task in detail...',
                  alignLabelWithHint: true,
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Description is required' : null,
              ),

              const SizedBox(height: 16),

              // Priority Selector
              _sectionLabel('Priority'),
              Row(
                children: ['high', 'medium', 'low'].map((p) {
                  final isSelected = _selectedPriority == p;
                  final color = AppHelpers.priorityColor(p);
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedPriority = p),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: EdgeInsets.only(
                            right: p != 'low' ? 8 : 0),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? color.withValues(alpha: 0.12)
                              : AppColors.backgroundWhite,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? color : AppColors.glassBorder,
                            width: isSelected ? 1.5 : 1,
                          ),
                          boxShadow: isSelected ? null : AppColors.softShadow,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(AppHelpers.priorityIcon(p),
                                size: 14,
                                color: isSelected
                                    ? color
                                    : AppColors.textMuted),
                            const SizedBox(width: 6),
                            Text(
                              '${p[0].toUpperCase()}${p.substring(1)}',
                              style: GoogleFonts.outfit(
                                color: isSelected
                                    ? color
                                    : AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              // Assign to Faculty
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sectionLabel('Assign To (Faculty)'),
                  TextButton.icon(
                    onPressed: () => _showAddFacultyDialog(context),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: Text(
                      'Add Faculty',
                      style: GoogleFonts.outfit(
                          fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              Builder(
                builder: (context) {
                  final facultyList = context.watch<TaskProvider>().faculty;
                  if (facultyList.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.glassBorder),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.people_outline_rounded,
                              color: AppColors.textMuted, size: 40),
                          const SizedBox(height: 8),
                          Text(
                            'No Faculty Available',
                            style: GoogleFonts.outfit(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Please add a faculty member to assign tasks',
                            style: GoogleFonts.outfit(
                                color: AppColors.textMuted, fontSize: 12),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => _showAddFacultyDialog(context),
                            icon: const Icon(Icons.person_add_rounded, size: 18),
                            label: Text(
                              '+ Add Faculty Member',
                              style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: Column(
                      children: facultyList.map((faculty) {
                        final isSelected = _selectedFacultyId == faculty.id;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _selectedFacultyId = faculty.id),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.all(4),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryBlue.withValues(alpha: 0.15)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: isSelected
                                  ? Border.all(
                                      color: AppColors.primaryBlue
                                          .withValues(alpha: 0.4),
                                      width: 1.5)
                                  : null,
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: isSelected
                                      ? AppColors.primaryBlue
                                          .withValues(alpha: 0.3)
                                      : AppColors.backgroundElevated,
                                  child: Text(
                                    faculty.avatarInitials,
                                    style: GoogleFonts.outfit(
                                      color: isSelected
                                          ? AppColors.primaryBlue
                                          : AppColors.textMuted,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        faculty.name,
                                        style: GoogleFonts.outfit(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        faculty.designation,
                                        style: GoogleFonts.outfit(
                                          color: AppColors.textMuted,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${faculty.pendingTasks} pending',
                                      style: GoogleFonts.outfit(
                                        color: AppColors.statusPending,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    if (isSelected)
                                      const Icon(Icons.check_circle_rounded,
                                          color: AppColors.primaryBlue,
                                          size: 18),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              // Category & Deadline Row
              Row(
                children: [
                  // Category
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionLabel('Category'),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedCategory,
                          dropdownColor: AppColors.backgroundCard,
                          style: GoogleFonts.outfit(
                              color: AppColors.textPrimary, fontSize: 13),
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                          ),
                          items: _categories
                              .map((c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(c,
                                        style: GoogleFonts.outfit(
                                            color: AppColors.textPrimary,
                                            fontSize: 13)),
                                  ))
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedCategory = v!),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Deadline
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionLabel('Deadline'),
                        GestureDetector(
                          onTap: _pickDeadline,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 13),
                            decoration: BoxDecoration(
                              color: AppColors.backgroundWhite,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: _selectedDeadline != null
                                      ? AppColors.primaryBlue
                                      : AppColors.glassBorder),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_rounded,
                                  size: 16,
                                  color: _selectedDeadline != null
                                      ? AppColors.primaryBlue
                                      : AppColors.textMuted,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _selectedDeadline != null
                                        ? '${_selectedDeadline!.day.toString().padLeft(2, '0')} '
                                            '${['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][_selectedDeadline!.month-1]} '
                                            '${_selectedDeadline!.year}'
                                        : 'Pick date',
                                    style: GoogleFonts.outfit(
                                      color: _selectedDeadline != null
                                          ? AppColors.textPrimary
                                          : AppColors.textMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Remarks (optional)
              _sectionLabel('Remarks (Optional)'),
              TextFormField(
                controller: _remarksController,
                style: GoogleFonts.outfit(color: AppColors.textPrimary),
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Any additional notes...',
                ),
              ),

              const SizedBox(height: 28),

              // Submit
              GradientButton(
                label: 'Assign Task',
                icon: Icons.assignment_add,
                width: double.infinity,
                isLoading: _isSubmitting,
                onPressed: _handleSubmit,
              ),

              const SizedBox(height: 24),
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

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundCard,
        title: Text('Add Faculty Member',
            style: GoogleFonts.outfit(
                color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                style: GoogleFonts.outfit(color: AppColors.textPrimary),
                decoration: const InputDecoration(labelText: 'Faculty Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailCtrl,
                style: GoogleFonts.outfit(color: AppColors.textPrimary),
                decoration: const InputDecoration(labelText: 'Email Address'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: deptCtrl,
                style: GoogleFonts.outfit(color: AppColors.textPrimary),
                decoration: const InputDecoration(labelText: 'Department'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: desigCtrl,
                style: GoogleFonts.outfit(color: AppColors.textPrimary),
                decoration: const InputDecoration(labelText: 'Designation'),
              ),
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
                backgroundColor: AppColors.primaryBlue),
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                final parts = nameCtrl.text.trim().split(' ');
                final initials = parts
                    .map((e) => e.isNotEmpty ? e[0] : '')
                    .join()
                    .toUpperCase();
                final newFac = UserModel(
                  id: 'f_${DateTime.now().millisecondsSinceEpoch}',
                  name: nameCtrl.text.trim(),
                  email: emailCtrl.text.trim(),
                  role: 'faculty',
                  department: deptCtrl.text.trim(),
                  designation: desigCtrl.text.trim(),
                  phone: '',
                  avatarInitials: initials.isEmpty
                      ? 'F'
                      : (initials.length > 2 ? initials.substring(0, 2) : initials),
                  joinedDate: DateTime.now(),
                );
                context.read<TaskProvider>().addFaculty(newFac);
                setState(() => _selectedFacultyId = newFac.id);
                Navigator.pop(ctx);
              }
            },
            child:
                Text('Add', style: GoogleFonts.outfit(color: Colors.white)),
          ),
        ],
      ),
    );
  }
  Widget _sectionLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: GoogleFonts.outfit(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
