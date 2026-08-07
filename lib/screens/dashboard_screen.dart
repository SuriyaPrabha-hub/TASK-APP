import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../theme/app_colors.dart';
import '../utils/app_routes.dart';
import '../widgets/app_drawer.dart';
import '../widgets/glass_card.dart';
import '../widgets/section_header.dart';
import '../widgets/shimmer_loader.dart';
import '../widgets/stat_card.dart';
import '../widgets/task_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedNavIndex = 0;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final user = provider.currentUser;
    final stats = provider.taskStats;
    final tasks = provider.tasks;
    final recentTasks = tasks.take(3).toList();
    final isLoading = provider.isLoading;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      drawer: const AppDrawer(selectedIndex: 0),
      body: Stack(
        children: [
          // Background gradient header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 220,
            child: Container(
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.2),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // App Bar
                _buildAppBar(context),

                // Scrollable Content
                Expanded(
                  child: isLoading
                      ? _buildShimmerContent()
                      : _buildContent(user, stats, recentTasks),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(context),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            Navigator.pushNamed(context, AppRoutes.assignTask),
        backgroundColor: AppColors.primaryBlue,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          'New Task',
          style: GoogleFonts.outfit(
              color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final unread = context.watch<TaskProvider>().unreadNotificationCount;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Builder(
            builder: (ctx) => GestureDetector(
              onTap: () => Scaffold.of(ctx).openDrawer(),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.menu_rounded,
                    color: AppColors.primaryBlue, size: 22),
              ),
            ),
          ),
          const Spacer(),
          Text(
            'EduTask Pro',
            style: GoogleFonts.outfit(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          Stack(
            children: [
              GestureDetector(
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.notifications),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundWhite,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.glassBorder),
                    boxShadow: AppColors.softShadow,
                  ),
                  child: const Icon(Icons.notifications_outlined,
                      color: AppColors.primaryBlue, size: 22),
                ),
              ),
              if (unread > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.priorityHigh,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      unread > 9 ? '9+' : '$unread',
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerContent() {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const ShimmerLoader(height: 120, borderRadius: 24),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.5,
            ),
            itemCount: 6,
            itemBuilder: (_, __) => const ShimmerStatCard(),
          ),
          const SizedBox(height: 20),
          ...List.generate(3, (_) => const ShimmerTaskCard()),
        ],
      ),
    );
  }

  Widget _buildContent(dynamic user, Map<String, int> stats, List recentTasks) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      child: AnimationLimiter(
        child: Column(
          children: AnimationConfiguration.toStaggeredList(
            duration: const Duration(milliseconds: 400),
            childAnimationBuilder: (widget) => SlideAnimation(
              verticalOffset: 30,
              child: FadeInAnimation(child: widget),
            ),
            children: [
              // Welcome Card
              _buildWelcomeCard(user, stats),
              const SizedBox(height: 20),

              // Stats Grid
              SectionHeader(
                title: 'Task Overview',
                icon: Icons.analytics_rounded,
                actionLabel: 'Details',
                onActionTap: () =>
                    Navigator.pushNamed(context, AppRoutes.reports),
              ),
              _buildStatsGrid(stats),
              const SizedBox(height: 20),

              // Quick Actions
              SectionHeader(
                title: 'Quick Actions',
                icon: Icons.flash_on_rounded,
              ),
              _buildQuickActions(context),
              const SizedBox(height: 20),

              // Charts Row
              SectionHeader(
                title: 'Analytics',
                icon: Icons.bar_chart_rounded,
              ),
              _buildChartsRow(stats),
              const SizedBox(height: 20),

              // Recent Activities
              SectionHeader(
                title: 'Recent Activities',
                icon: Icons.history_rounded,
              ),
              _buildRecentActivities(),
              const SizedBox(height: 20),

              // Recent Tasks
              SectionHeader(
                title: 'Recent Tasks',
                icon: Icons.assignment_rounded,
                actionLabel: recentTasks.isNotEmpty ? 'View All' : null,
                onActionTap: recentTasks.isNotEmpty
                    ? () => Navigator.pushNamed(context, AppRoutes.taskList)
                    : null,
              ),
              if (recentTasks.isEmpty)
                GlassCard(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(Icons.assignment_outlined,
                            size: 48, color: AppColors.textMuted),
                        const SizedBox(height: 12),
                        Text(
                          'No Tasks Available',
                          style: GoogleFonts.outfit(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Create your first task to get started',
                          style: GoogleFonts.outfit(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => Navigator.pushNamed(
                              context, AppRoutes.assignTask),
                          icon: const Icon(Icons.add_rounded),
                          label: Text(
                            'Create First Task',
                            style: GoogleFonts.outfit(
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...recentTasks.map(
                      (task) => TaskCard(
                        task: task,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.taskDetail,
                          arguments: task,
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(dynamic user, Map<String, int> stats) {
    final now = DateTime.now();
    final hour = now.hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Good Morning';
    } else if (hour < 17) {
      greeting = 'Good Afternoon';
    } else {
      greeting = 'Good Evening';
    }

    final completion = stats['total']! > 0
        ? (stats['completed']! / stats['total']! * 100).toInt()
        : 0;

    return FadeInDown(
      duration: const Duration(milliseconds: 600),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryBlue.withValues(alpha: 0.08),
              AppColors.primaryPurple.withValues(alpha: 0.04),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.glassBorder),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryBlue.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$greeting,',
                    style: GoogleFonts.outfit(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    user.name,
                    style: GoogleFonts.outfit(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.designation,
                    style: GoogleFonts.outfit(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text(
                        '$completion% Completed',
                        style: GoogleFonts.outfit(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: completion / 100,
                      backgroundColor: Colors.white.withValues(alpha: 0.25),
                      valueColor:
                          const AlwaysStoppedAnimation(Colors.white),
                      minHeight: 5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            CircleAvatar(
              radius: 36,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              child: Text(
                user.avatarInitials,
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(Map<String, int> stats) {
    final statItems = [
      {
        'label': 'Total Tasks',
        'value': '${stats['total']}',
        'icon': Icons.assignment_rounded,
        'color': AppColors.primaryBlue,
      },
      {
        'label': 'Pending',
        'value': '${stats['pending']}',
        'icon': Icons.access_time_rounded,
        'color': AppColors.statusPending,
      },
      {
        'label': 'Completed',
        'value': '${stats['completed']}',
        'icon': Icons.check_circle_rounded,
        'color': AppColors.statusCompleted,
      },
      {
        'label': 'Overdue',
        'value': '${stats['overdue']}',
        'icon': Icons.error_rounded,
        'color': AppColors.statusOverdue,
      },
      {
        'label': 'In Progress',
        'value': '${stats['inProgress']}',
        'icon': Icons.sync_rounded,
        'color': AppColors.statusInProgress,
      },
      {
        'label': 'High Priority',
        'value': '${stats['highPriority']}',
        'icon': Icons.priority_high_rounded,
        'color': AppColors.priorityHigh,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.55,
      ),
      itemCount: statItems.length,
      itemBuilder: (context, index) {
        final item = statItems[index];
        return StatCard(
          label: item['label'] as String,
          value: item['value'] as String,
          icon: item['icon'] as IconData,
          color: item['color'] as Color,
          onTap: () => Navigator.pushNamed(context, AppRoutes.taskList),
        );
      },
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      {
        'label': 'Assign Task',
        'icon': Icons.assignment_add,
        'route': AppRoutes.assignTask,
        'color': AppColors.primaryBlue,
      },
      {
        'label': 'Faculty',
        'icon': Icons.people_rounded,
        'route': AppRoutes.facultyTasks,
        'color': AppColors.primaryPurple,
      },
      {
        'label': 'Calendar',
        'icon': Icons.calendar_month_rounded,
        'route': AppRoutes.calendar,
        'color': AppColors.accentLightBlue,
      },
      {
        'label': 'Reports',
        'icon': Icons.bar_chart_rounded,
        'route': AppRoutes.reports,
        'color': AppColors.statusCompleted,
      },
    ];

    return Row(
      children: actions
          .map(
            (action) => Expanded(
              child: GestureDetector(
                onTap: () =>
                    Navigator.pushNamed(context, action['route'] as String),
                child: Container(
                  margin: EdgeInsets.only(
                      right: action != actions.last ? 10 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundWhite,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.glassBorder),
                    boxShadow: AppColors.softShadow,
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: (action['color'] as Color).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(action['icon'] as IconData,
                            color: action['color'] as Color, size: 20),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        action['label'] as String,
                        style: GoogleFonts.outfit(
                          color: AppColors.textPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildChartsRow(Map<String, int> stats) {
    final provider = context.read<TaskProvider>();
    final tasks = provider.tasks;
    if (stats['total'] == 0) {
      return GlassCard(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.bar_chart_rounded,
                  size: 48, color: AppColors.textMuted),
              const SizedBox(height: 8),
              Text(
                'No Analytics Available',
                style: GoogleFonts.outfit(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Generate analytics only from real task data',
                style: GoogleFonts.outfit(
                    color: AppColors.textMuted, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      children: [
        // Pie Chart Card
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Task Status Distribution',
                style: GoogleFonts.outfit(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 180,
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 35,
                          sections: [
                            PieChartSectionData(
                              color: AppColors.statusCompleted,
                              value: stats['completed']!.toDouble(),
                              title: '${stats['completed']}',
                              radius: 50,
                              titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold),
                            ),
                            PieChartSectionData(
                              color: AppColors.statusPending,
                              value: stats['pending']!.toDouble(),
                              title: '${stats['pending']}',
                              radius: 50,
                              titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold),
                            ),
                            PieChartSectionData(
                              color: AppColors.statusInProgress,
                              value: stats['inProgress']!.toDouble(),
                              title: '${stats['inProgress']}',
                              radius: 50,
                              titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold),
                            ),
                            PieChartSectionData(
                              color: AppColors.statusOverdue,
                              value: stats['overdue']!.toDouble(),
                              title: '${stats['overdue']}',
                              radius: 50,
                              titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                          borderData: FlBorderData(show: false),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _legend('Completed', AppColors.statusCompleted,
                              stats['completed']!),
                          _legend('Pending', AppColors.statusPending,
                              stats['pending']!),
                          _legend('In Progress', AppColors.statusInProgress,
                              stats['inProgress']!),
                          _legend('Overdue', AppColors.statusOverdue,
                              stats['overdue']!),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Bar Chart Card
        _buildMonthlyBarChart(tasks),
      ],
    );
  }

  Widget _buildMonthlyBarChart(List tasks) {
    // Aggregate tasks by month from real data
    final Map<String, Map<String, int>> monthMap = {};
    for (final task in tasks) {
      final key =
          '${task.createdAt.year}-${task.createdAt.month.toString().padLeft(2, '0')}';
      monthMap[key] ??= {'label': task.createdAt.month, 'assigned': 0, 'completed': 0};
      monthMap[key]!['assigned'] = (monthMap[key]!['assigned'] ?? 0) + 1;
      if (task.status == 'completed') {
        monthMap[key]!['completed'] = (monthMap[key]!['completed'] ?? 0) + 1;
      }
    }

    if (monthMap.isEmpty) return const SizedBox.shrink();

    final sortedKeys = monthMap.keys.toList()..sort();
    final labels = <String>[];
    final shortLabels2 = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    for (final k in sortedKeys) {
      final month = monthMap[k]!['label'] ?? 1;
      labels.add(shortLabels2[(month - 1).clamp(0, 11)]);
    }

    final maxAssigned = sortedKeys
        .map((k) => (monthMap[k]!['assigned'] ?? 0).toDouble())
        .fold(0.0, (a, b) => a > b ? a : b);
    final maxY = (maxAssigned + 2).clamp(4.0, double.infinity);

    final barGroups = sortedKeys.asMap().entries.map((e) {
      final idx = e.key;
      final assigned = (monthMap[e.value]!['assigned'] ?? 0).toDouble();
      final completed = (monthMap[e.value]!['completed'] ?? 0).toDouble();
      return _barGroup(idx, assigned, completed);
    }).toList();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Monthly Task Progress',
            style: GoogleFonts.outfit(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx >= 0 && idx < labels.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(labels[idx],
                                style: GoogleFonts.outfit(
                                    color: AppColors.textMuted,
                                    fontSize: 10)),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: AppColors.glassBorder.withValues(alpha: 0.2),
                    strokeWidth: 0.5,
                  ),
                ),
                barGroups: barGroups,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _chartLegend(AppColors.primaryBlue, 'Assigned'),
              const SizedBox(width: 16),
              _chartLegend(AppColors.statusCompleted, 'Completed'),
            ],
          ),
        ],
      ),
    );
  }

  BarChartGroupData _barGroup(int x, double y1, double y2) {
    return BarChartGroupData(
      x: x,
      barsSpace: 3,
      barRods: [
        BarChartRodData(
          toY: y1,
          gradient: const LinearGradient(
            colors: [AppColors.primaryBlue, AppColors.primaryPurple],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
          width: 10,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ),
        BarChartRodData(
          toY: y2,
          gradient: const LinearGradient(
            colors: [AppColors.statusCompleted, Color(0xFF34D399)],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
          width: 10,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ),
      ],
    );
  }

  Widget _legend(String label, Color color, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.outfit(
                  color: AppColors.textSecondary, fontSize: 11),
            ),
          ),
          Text(
            '$count',
            style: GoogleFonts.outfit(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chartLegend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 4,
          decoration:
              BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: GoogleFonts.outfit(
                color: AppColors.textMuted, fontSize: 11)),
      ],
    );
  }

  Widget _buildRecentActivities() {
    final activities = context.watch<TaskProvider>().activities;
    if (activities.isEmpty) {
      return GlassCard(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Text(
            'No Activity Yet',
            style: GoogleFonts.outfit(color: AppColors.textMuted, fontSize: 13),
          ),
        ),
      );
    }
    final colorMap = {
      'green': AppColors.statusCompleted,
      'blue': AppColors.primaryBlue,
      'red': AppColors.priorityHigh,
      'orange': AppColors.priorityMedium,
      'purple': AppColors.primaryPurple,
    };
    final iconMap = {
      'check_circle': Icons.check_circle_rounded,
      'assignment': Icons.assignment_rounded,
      'cancel': Icons.cancel_rounded,
      'trending_up': Icons.trending_up_rounded,
      'warning': Icons.warning_rounded,
      'person_add': Icons.person_add_rounded,
      'delete': Icons.delete_rounded,
    };

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: activities.asMap().entries.map((entry) {
          final i = entry.key;
          final activity = entry.value;
          final color = colorMap[activity['color']] ?? AppColors.textMuted;
          final icon = iconMap[activity['icon']] ?? Icons.info_rounded;
          return Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: color, size: 16),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activity['title']!,
                          style: GoogleFonts.outfit(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          activity['subtitle']!,
                          style: GoogleFonts.outfit(
                              color: AppColors.textSecondary, fontSize: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    activity['time']!,
                    style: GoogleFonts.outfit(
                        color: AppColors.textMuted, fontSize: 10),
                  ),
                ],
              ),
              if (i < activities.length - 1)
                const Padding(
                  padding: EdgeInsets.only(left: 40),
                  child: Divider(height: 16, color: AppColors.glassBorder),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return NavigationBar(
      selectedIndex: _selectedNavIndex,
      onDestinationSelected: (index) {
        setState(() => _selectedNavIndex = index);
        switch (index) {
          case 0:
            break;
          case 1:
            Navigator.pushNamed(context, AppRoutes.taskList);
            break;
          case 2:
            Navigator.pushNamed(context, AppRoutes.notifications);
            break;
          case 3:
            Navigator.pushNamed(context, AppRoutes.profile);
            break;
        }
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard_rounded),
          label: 'Dashboard',
        ),
        NavigationDestination(
          icon: Icon(Icons.assignment_outlined),
          selectedIcon: Icon(Icons.assignment_rounded),
          label: 'Tasks',
        ),
        NavigationDestination(
          icon: Icon(Icons.notifications_outlined),
          selectedIcon: Icon(Icons.notifications_rounded),
          label: 'Alerts',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outlined),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ],
    );
  }
}
