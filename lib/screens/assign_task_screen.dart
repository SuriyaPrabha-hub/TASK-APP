import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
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

      final assignedFaculty = facultyList.firstWhere(
        (f) => f.id == _selectedFacultyId,
        orElse: () => facultyList.first,
      );

      await taskProvider.addTask(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        priority: _selectedPriority,
        deadline: _selectedDeadline!,
        assignedTo: assignedFaculty.name,
        category: _selectedCategory,
        department: assignedFaculty.department,
        remarks: _remarksController.text.trim().isNotEmpty
            ? _remarksController.text.trim()
            : null,
      );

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

              // Faculty Selector
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sectionLabel('Assign To Faculty'),
                  GestureDetector(
                    onTap: () => _showAddFacultyDialog(context),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          const Icon(Icons.add_circle_outline_rounded,
                              size: 14, color: AppColors.primaryBlue),
                          const SizedBox(width: 4),
                          Text(
                            'Add Faculty',
                            style: GoogleFonts.outfit(
                              color: AppColors.primaryBlue,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              Consumer<TaskProvider>(
                builder: (context, provider, _) {
                  final facultyList = provider.facultyList;
                  if (facultyList.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(20),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.backgroundWhite,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.glassBorder),
                        boxShadow: AppColors.softShadow,
                      ),
                      child: Column(
                        children: [
                          Text(
                            'No Faculty Members Added',
                            style: GoogleFonts.outfit(
                                color: AppColors.textSecondary, fontSize: 13),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton.icon(
                            onPressed: () => _showAddFacultyDialog(context),
                            icon: const Icon(Icons.add, size: 16, color: Colors.white),
                            label: Text(
                              'Add First Faculty',
                              style: GoogleFonts.outfit(
                                  color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryBlue,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundWhite,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.glassBorder),
                      boxShadow: AppColors.softShadow,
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
                                  ? AppColors.primaryBlue.withValues(alpha: 0.1)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                              border: isSelected
                                  ? Border.all(
                                      color: AppColors.primaryBlue
                                          .withValues(alpha: 0.3),
                                      width: 1.5)
                                  : null,
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: isSelected
                                      ? AppColors.primaryBlue.withValues(alpha: 0.2)
                                      : AppColors.backgroundElevated,
                                  child: Text(
                                    faculty.avatarInitials,
                                    style: GoogleFonts.outfit(
                                      color: isSelected
                                          ? AppColors.primaryBlue
                                          : AppColors.textSecondary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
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
                                          color: AppColors.primaryBlue, size: 18),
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
                          dropdownColor: AppColors.backgroundWhite,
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

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: GoogleFonts.outfit(
          color: AppColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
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
                  decoration: const InputDecoration(
                    labelText: 'Faculty Name',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter faculty name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emailController,
                  style: GoogleFonts.outfit(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                  ),
                  validator: (v) => (v == null || !v.contains('@')) ? 'Enter valid email' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: deptController,
                  style: GoogleFonts.outfit(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Department',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter department' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: desigController,
                  style: GoogleFonts.outfit(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Designation',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter designation' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneController,
                  style: GoogleFonts.outfit(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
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
}
