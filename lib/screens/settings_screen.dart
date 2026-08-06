import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../utils/app_routes.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _emailAlertsEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Settings',
          style: GoogleFonts.outfit(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            FadeInDown(
              child: _buildSectionHeader('Account'),
            ),
            FadeInUp(
              delay: const Duration(milliseconds: 100),
              child: _buildSettingsTile(
                icon: Icons.person_outline_rounded,
                title: 'Edit Profile',
                subtitle: 'Change your personal details',
                iconColor: AppColors.primaryBlue,
                onTap: () {},
              ),
            ),
            FadeInUp(
              delay: const Duration(milliseconds: 150),
              child: _buildSettingsTile(
                icon: Icons.lock_outline_rounded,
                title: 'Change Password',
                subtitle: 'Update your security credentials',
                iconColor: AppColors.primaryPurple,
                onTap: () {},
              ),
            ),

            const SizedBox(height: 8),
            FadeInDown(
              delay: const Duration(milliseconds: 200),
              child: _buildSectionHeader('Preferences'),
            ),
            FadeInUp(
              delay: const Duration(milliseconds: 250),
              child: _buildToggleTile(
                icon: Icons.notifications_none_rounded,
                title: 'Push Notifications',
                subtitle: 'Get task updates and alerts',
                iconColor: AppColors.statusInProgress,
                value: _notificationsEnabled,
                onChanged: (v) => setState(() => _notificationsEnabled = v),
              ),
            ),
            FadeInUp(
              delay: const Duration(milliseconds: 300),
              child: _buildToggleTile(
                icon: Icons.email_outlined,
                title: 'Email Alerts',
                subtitle: 'Receive email summaries',
                iconColor: AppColors.statusCompleted,
                value: _emailAlertsEnabled,
                onChanged: (v) => setState(() => _emailAlertsEnabled = v),
              ),
            ),
            FadeInUp(
              delay: const Duration(milliseconds: 350),
              child: _buildSettingsTile(
                icon: Icons.wb_sunny_outlined,
                title: 'Appearance',
                subtitle: 'Light mode is active',
                iconColor: AppColors.statusPending,
                onTap: () {},
              ),
            ),
            FadeInUp(
              delay: const Duration(milliseconds: 380),
              child: _buildSettingsTile(
                icon: Icons.language_rounded,
                title: 'Language',
                subtitle: 'English (US)',
                iconColor: AppColors.accentIndigo,
                onTap: () {},
              ),
            ),

            const SizedBox(height: 8),
            FadeInDown(
              delay: const Duration(milliseconds: 400),
              child: _buildSectionHeader('Support & About'),
            ),
            FadeInUp(
              delay: const Duration(milliseconds: 450),
              child: _buildSettingsTile(
                icon: Icons.help_outline_rounded,
                title: 'Help Center',
                subtitle: 'FAQs and support resources',
                iconColor: AppColors.primaryBlue,
                onTap: () {},
              ),
            ),
            FadeInUp(
              delay: const Duration(milliseconds: 480),
              child: _buildSettingsTile(
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy Policy',
                subtitle: 'How we handle your data',
                iconColor: AppColors.textSecondary,
                onTap: () {},
              ),
            ),
            FadeInUp(
              delay: const Duration(milliseconds: 500),
              child: _buildSettingsTile(
                icon: Icons.info_outline_rounded,
                title: 'About App',
                subtitle: 'EduTask Pro v1.0.0',
                iconColor: AppColors.primaryPurple,
                onTap: () {},
              ),
            ),

            const SizedBox(height: 32),
            FadeInUp(
              delay: const Duration(milliseconds: 550),
              child: Center(
                child: Text(
                  '© 2025 EduTask Pro. All rights reserved.',
                  style: GoogleFonts.outfit(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10, top: 8),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.outfit(
          color: AppColors.textMuted,
          fontWeight: FontWeight.w700,
          fontSize: 11,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: iconColor.withValues(alpha: 0.2)),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(
          title,
          style: GoogleFonts.outfit(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: GoogleFonts.outfit(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              )
            : null,
        trailing: const Icon(Icons.chevron_right_rounded,
            color: AppColors.textMuted, size: 20),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  Widget _buildToggleTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required Color iconColor,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: iconColor.withValues(alpha: 0.2)),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(
          title,
          style: GoogleFonts.outfit(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: GoogleFonts.outfit(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              )
            : null,
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.primaryBlue,
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.primaryBlue.withValues(alpha: 0.25);
            }
            return AppColors.glassBorder;
          }),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }
}
