import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/user_model.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../utils/app_routes.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showEditProfile(BuildContext context) {
    final provider = context.read<TaskProvider>();
    final user = provider.currentUser;

    final nameCtrl = TextEditingController(text: user.name);
    final emailCtrl = TextEditingController(text: user.email);
    final phoneCtrl = TextEditingController(text: user.phone);
    final deptCtrl = TextEditingController(text: user.department);
    final desigCtrl = TextEditingController(text: user.designation);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.backgroundWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.glassBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Edit Profile',
                  style: GoogleFonts.outfit(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 20),
                _editField('Full Name', nameCtrl, Icons.person_outline_rounded),
                _editField('Email', emailCtrl, Icons.email_outlined),
                _editField('Phone', phoneCtrl, Icons.phone_outlined),
                _editField('Department', deptCtrl, Icons.business_outlined),
                _editField('Designation', desigCtrl, Icons.badge_outlined),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      await provider.updateProfile(
                        name: nameCtrl.text.trim(),
                        email: emailCtrl.text.trim(),
                        phone: phoneCtrl.text.trim(),
                        department: deptCtrl.text.trim(),
                        designation: desigCtrl.text.trim(),
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    child: Text(
                      'Save Changes',
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _editField(String label, TextEditingController ctrl, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: ctrl,
        style: GoogleFonts.outfit(color: AppColors.textPrimary),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.outfit(color: AppColors.textSecondary),
          prefixIcon: Icon(icon, color: AppColors.primaryBlue, size: 20),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<TaskProvider>().currentUser;
    final taskStats = context.watch<TaskProvider>().taskStats;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: SafeArea(
          child: Column(
            children: [
              // AppBar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.glassBorder),
                        ),
                        child: const Icon(Icons.arrow_back_rounded,
                            color: AppColors.primaryBlue, size: 20),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'My Profile',
                      style: GoogleFonts.outfit(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => _showEditProfileDialog(context, user),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.glassBorder),
                        ),
                        child: const Icon(Icons.edit_outlined,
                            color: AppColors.primaryBlue, size: 20),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Profile Header
              FadeInDown(
                child: Column(
                  children: [
                    Hero(
                      tag: 'profile_avatar',
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.primaryGradient,
                          boxShadow: [
                            BoxShadow(
                              color:
                                  AppColors.primaryBlue.withValues(alpha: 0.35),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 46,
                          backgroundColor: Colors.white,
                          child: Text(
                            user.avatarInitials.isNotEmpty
                                ? user.avatarInitials
                                : 'U',
                            style: GoogleFonts.outfit(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              foreground: Paint()
                                ..shader = const LinearGradient(
                                  colors: [
                                    AppColors.primaryBlue,
                                    AppColors.primaryPurple,
                                  ],
                                ).createShader(
                                    const Rect.fromLTWH(0, 0, 80, 80)),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      user.name.isNotEmpty ? user.name : 'User',
                      style: GoogleFonts.outfit(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.designation.isNotEmpty
                          ? user.designation
                          : user.role,
                      style: GoogleFonts.outfit(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    if (user.department.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color:
                                  AppColors.primaryBlue.withValues(alpha: 0.2)),
                        ),
                        child: Text(
                          user.department,
                          style: GoogleFonts.outfit(
                            color: AppColors.primaryBlue,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Profile Details
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Details sheet
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: AppColors.backgroundGradient,
              ),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    child: _buildInfoCard(context, user),
                  ),
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      // Contact Info
                      if (user.email.isNotEmpty)
                        FadeInUp(
                          delay: const Duration(milliseconds: 100),
                          child: _buildProfileItem(
                            icon: Icons.email_outlined,
                            title: 'Email Address',
                            subtitle: user.email,
                          ),
                        ),
                      if (user.phone.isNotEmpty)
                        FadeInUp(
                          delay: const Duration(milliseconds: 150),
                          child: _buildProfileItem(
                            icon: Icons.phone_outlined,
                            title: 'Phone Number',
                            subtitle: user.phone,
                          ),
                        ),
                      if (user.department.isNotEmpty)
                        FadeInUp(
                          delay: const Duration(milliseconds: 200),
                          child: _buildProfileItem(
                            icon: Icons.business_outlined,
                            title: 'Department',
                            subtitle: user.department,
                          ),
                        ),
                      FadeInUp(
                        delay: const Duration(milliseconds: 250),
                        child: _buildProfileItem(
                          icon: Icons.calendar_today_outlined,
                          title: 'Joined Date',
                          subtitle:
                              '${user.joinedDate.day}/${user.joinedDate.month}/${user.joinedDate.year}',
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Task Stats
                      FadeInUp(
                        delay: const Duration(milliseconds: 300),
                        child: Text(
                          'Task Overview',
                          style: GoogleFonts.outfit(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FadeInUp(
                        delay: const Duration(milliseconds: 350),
                        child: GlassCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Tasks Created',
                                    style: GoogleFonts.outfit(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    '${taskStats['total'] ?? 0}',
                                    style: GoogleFonts.outfit(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryBlue,
                                      fontSize: 20,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  _buildMetricColumn('Total',
                                      '${taskStats['total'] ?? 0}'),
                                  _buildMetricColumn(
                                      'Done',
                                      '${taskStats['completed'] ?? 0}',
                                      color: AppColors.statusCompleted),
                                  _buildMetricColumn(
                                      'Pending',
                                      '${taskStats['pending'] ?? 0}',
                                      color: AppColors.statusPending),
                                  _buildMetricColumn(
                                      'Overdue',
                                      '${taskStats['overdue'] ?? 0}',
                                      color: AppColors.statusOverdue),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      FadeInUp(
                        delay: const Duration(milliseconds: 400),
                        child: SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pushNamedAndRemoveUntil(
                                  context, AppRoutes.login, (r) => false);
                            },
                            icon: const Icon(Icons.logout_rounded,
                                color: AppColors.statusOverdue),
                            label: Text(
                              'Logout',
                              style: GoogleFonts.outfit(
                                  color: AppColors.statusOverdue,
                                  fontWeight: FontWeight.w600),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                  color: AppColors.statusOverdue),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pushNamedAndRemoveUntil(
                              context, AppRoutes.login, (_) => false);
                        },
                        icon: const Icon(Icons.logout_rounded, color: AppColors.statusOverdue),
                        label: Text(
                          'Logout',
                          style: GoogleFonts.outfit(
                              color: AppColors.statusOverdue, fontWeight: FontWeight.w600),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.statusOverdue),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, user) {
    return GlassCard(
      padding: const EdgeInsets.all(0),
      child: Column(
        children: [
          _infoRow(Icons.email_outlined, 'Email', user.email),
          _divider(),
          _infoRow(Icons.phone_outlined, 'Phone',
              user.phone.isNotEmpty ? user.phone : '—'),
          _divider(),
          _infoRow(Icons.badge_outlined, 'Role', user.role),
          _divider(),
          _infoRow(
            Icons.calendar_today_outlined,
            'Joined',
            '${user.joinedDate.day}/${user.joinedDate.month}/${user.joinedDate.year}',
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, UserModel user) {
    final nameCtrl = TextEditingController(text: user.name);
    final emailCtrl = TextEditingController(text: user.email);
    final deptCtrl = TextEditingController(text: user.department);
    final desigCtrl = TextEditingController(text: user.designation);
    final phoneCtrl = TextEditingController(text: user.phone);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Edit Profile',
            style: GoogleFonts.outfit(
                color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _editField(nameCtrl, 'Full Name'),
              const SizedBox(height: 12),
              _editField(emailCtrl, 'Email Address',
                  keyboard: TextInputType.emailAddress),
              const SizedBox(height: 12),
              _editField(deptCtrl, 'Department'),
              const SizedBox(height: 12),
              _editField(desigCtrl, 'Designation'),
              const SizedBox(height: 12),
              _editField(phoneCtrl, 'Phone Number',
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
                final updated = user.copyWith(
                  name: name,
                  email: emailCtrl.text.trim(),
                  department: deptCtrl.text.trim(),
                  designation: desigCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  avatarInitials: initials.isEmpty
                      ? 'U'
                      : (initials.length > 2
                          ? initials.substring(0, 2)
                          : initials),
                );
                context.read<TaskProvider>().updateCurrentUser(updated);
                Navigator.pop(ctx);
              }
            },
            child: Text('Save',
                style: GoogleFonts.outfit(
                    color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _editField(TextEditingController ctrl, String label,
      {TextInputType keyboard = TextInputType.text}) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboard,
      style: GoogleFonts.outfit(color: AppColors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.outfit(color: AppColors.textMuted),
        filled: true,
        fillColor: AppColors.backgroundElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primaryBlue),
        ),
      ),
    );
  }

  Widget _buildProfileItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppColors.primaryBlue.withValues(alpha: 0.15)),
            ),
            child: Icon(icon, color: AppColors.primaryBlue, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: GoogleFonts.outfit(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => Divider(
        height: 1,
        color: AppColors.glassBorder.withValues(alpha: 0.5),
        indent: 16,
        endIndent: 16,
      );

  Widget _metricCol(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: color ?? AppColors.primaryBlue,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
