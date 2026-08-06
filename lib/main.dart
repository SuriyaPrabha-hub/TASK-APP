import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/task_provider.dart';
import 'theme/app_theme.dart';
import 'utils/app_routes.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/task_list_screen.dart';
import 'screens/task_detail_screen.dart';
import 'screens/assign_task_screen.dart';
import 'screens/faculty_tasks_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/faculty_performance_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => TaskProvider()..init(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Task Management',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (context) => const SplashScreen(),
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.forgotPassword: (context) => const ForgotPasswordScreen(),
        AppRoutes.dashboard: (context) => const DashboardScreen(),
        AppRoutes.taskList: (context) => const TaskListScreen(),
        AppRoutes.taskDetail: (context) => const TaskDetailScreen(),
        AppRoutes.assignTask: (context) => const AssignTaskScreen(),
        AppRoutes.facultyTasks: (context) => const FacultyTasksScreen(),
        AppRoutes.notifications: (context) => const NotificationsScreen(),
        AppRoutes.calendar: (context) => const CalendarScreen(),
        AppRoutes.reports: (context) => const ReportsScreen(),
        AppRoutes.facultyPerformance: (context) => const FacultyPerformanceScreen(),
        AppRoutes.profile: (context) => const ProfileScreen(),
        AppRoutes.settings: (context) => const SettingsScreen(),
      },
    );
  }
}

