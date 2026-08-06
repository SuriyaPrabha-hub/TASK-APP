import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/section_header.dart';
import '../widgets/empty_state_widget.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final stats = provider.taskStats;
    final total = stats['total']!;
    final completed = stats['completed']!;
    final completionRate = total > 0 ? (completed / total * 100).toInt() : 0;
    final monthlyData = provider.monthlyTaskData;
    final perfData = provider.departmentPerformance;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundWhite,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Reports',
          style: GoogleFonts.outfit(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryBlue,
          unselectedLabelColor: AppColors.textMuted,
          labelStyle:
              GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 13),
          indicatorColor: AppColors.primaryBlue,
          dividerColor: AppColors.glassBorder,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Monthly'),
            Tab(text: 'Faculty'),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildOverviewTab(stats, completionRate, total),
            _buildMonthlyTab(monthlyData),
            _buildFacultyTab(perfData),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab(Map<String, int> stats, int completionRate, int total) {
    if (total == 0) {
      return const EmptyStateWidget(
        icon: Icons.bar_chart_rounded,
        title: 'No Reports Yet',
        message:
            'Start assigning tasks to generate overview reports and analytics.',
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Big completion stat
          FadeInDown(
            child: GlassCard(
              gradient: AppColors.primaryGradient,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Department Performance',
                          style: GoogleFonts.outfit(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$completionRate%',
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Overall Completion Rate',
                          style: GoogleFonts.outfit(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: completionRate / 100,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.2),
                            valueColor:
                                const AlwaysStoppedAnimation(Colors.white),
                            minHeight: 6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  SizedBox(
                    width: 90,
                    height: 90,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 22,
                        sections: [
                          PieChartSectionData(
                            color: Colors.white,
                            value: completionRate.toDouble(),
                            title: '',
                            radius: 22,
                          ),
                          PieChartSectionData(
                            color: Colors.white.withValues(alpha: 0.2),
                            value: (100 - completionRate).toDouble(),
                            title: '',
                            radius: 22,
                          ),
                        ],
                        borderData: FlBorderData(show: false),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Stats Row
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: Row(
              children: [
                _miniStat('${stats['total']}', 'Total', AppColors.primaryBlue),
                _miniStat('${stats['completed']}', 'Done', AppColors.statusCompleted),
                _miniStat('${stats['overdue']}', 'Overdue', AppColors.statusOverdue),
                _miniStat('${stats['rejected']}', 'Rejected', AppColors.statusRejected),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Pie Chart
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Task Distribution'),
                  SizedBox(
                    height: 220,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 50,
                        sections: [
                          _pieSection('Completed', stats['completed']!, AppColors.statusCompleted),
                          _pieSection('Pending', stats['pending']!, AppColors.statusPending),
                          _pieSection('In Progress', stats['inProgress']!, AppColors.statusInProgress),
                          _pieSection('Overdue', stats['overdue']!, AppColors.statusOverdue),
                          _pieSection('Rejected', stats['rejected']!, AppColors.statusRejected),
                        ],
                        borderData: FlBorderData(show: false),
                        pieTouchData: PieTouchData(enabled: true),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      _pieLegend('Completed', AppColors.statusCompleted),
                      _pieLegend('Pending', AppColors.statusPending),
                      _pieLegend('In Progress', AppColors.statusInProgress),
                      _pieLegend('Overdue', AppColors.statusOverdue),
                      _pieLegend('Rejected', AppColors.statusRejected),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Priority breakdown
          FadeInUp(
            delay: const Duration(milliseconds: 400),
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Priority Breakdown'),
                  ...['high', 'medium', 'low'].map((priority) {
                    final statKey = '${priority}Priority';
                    final count = stats[statKey] ?? 0;
                    final pct = total > 0 ? count / total : 0.0;
                    final color = priority == 'high'
                        ? AppColors.priorityHigh
                        : priority == 'medium'
                            ? AppColors.priorityMedium
                            : AppColors.priorityLow;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Text(
                                '${priority[0].toUpperCase()}${priority.substring(1)}',
                                style: GoogleFonts.outfit(
                                  color: color,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '$count tasks (${(pct * 100).toInt()}%)',
                                style: GoogleFonts.outfit(
                                  color: AppColors.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0.0, end: pct),
                              duration: const Duration(milliseconds: 1000),
                              builder: (ctx, val, _) =>
                                  LinearProgressIndicator(
                                value: val,
                                backgroundColor: AppColors.glassBorder
                                    .withValues(alpha: 0.3),
                                valueColor: AlwaysStoppedAnimation(color),
                                minHeight: 6,
                              ),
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
        ],
      ),
    );
  }

  Widget _buildMonthlyTab(List<Map<String, dynamic>> data) {
    if (data.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.show_chart_rounded,
        title: 'No Monthly Data',
        message: 'Monthly trends will appear here once tasks are created.',
      );
    }

    final maxY = data
        .map((d) => (d['assigned'] as int).toDouble())
        .fold(0.0, (a, b) => a > b ? a : b);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          FadeInDown(
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Monthly Task Trend',
                    style: GoogleFonts.outfit(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tasks over time',
                    style: GoogleFonts.outfit(
                        color: AppColors.textMuted, fontSize: 12),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 220,
                    child: LineChart(
                      LineChartData(
                        minY: 0,
                        maxY: maxY > 0 ? maxY + 2 : 10,
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (_) => FlLine(
                            color: AppColors.glassBorder.withValues(alpha: 0.3),
                            strokeWidth: 0.5,
                          ),
                        ),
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
                              getTitlesWidget: (val, meta) {
                                final i = val.toInt();
                                if (i >= 0 && i < data.length) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(data[i]['month'] as String,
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
                        lineBarsData: [
                          LineChartBarData(
                            spots: data.asMap().entries.map((e) {
                              return FlSpot(e.key.toDouble(),
                                  (e.value['assigned'] as int).toDouble());
                            }).toList(),
                            isCurved: true,
                            color: AppColors.primaryBlue,
                            barWidth: 2.5,
                            dotData: FlDotData(
                              getDotPainter: (spot, pct, bar, idx) =>
                                  FlDotCirclePainter(
                                radius: 4,
                                color: AppColors.primaryBlue,
                                strokeColor: AppColors.backgroundWhite,
                                strokeWidth: 2,
                              ),
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primaryBlue.withValues(alpha: 0.3),
                                  AppColors.primaryBlue.withValues(alpha: 0.0),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                          LineChartBarData(
                            spots: data.asMap().entries.map((e) {
                              return FlSpot(e.key.toDouble(),
                                  (e.value['completed'] as int).toDouble());
                            }).toList(),
                            isCurved: true,
                            color: AppColors.statusCompleted,
                            barWidth: 2.5,
                            dotData: FlDotData(
                              getDotPainter: (spot, pct, bar, idx) =>
                                  FlDotCirclePainter(
                                radius: 4,
                                color: AppColors.statusCompleted,
                                strokeColor: AppColors.backgroundWhite,
                                strokeWidth: 2,
                              ),
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.statusCompleted.withValues(alpha: 0.2),
                                  AppColors.statusCompleted.withValues(alpha: 0.0),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _lineLegend(AppColors.primaryBlue, 'Assigned'),
                      const SizedBox(width: 20),
                      _lineLegend(AppColors.statusCompleted, 'Completed'),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Monthly table
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Monthly Breakdown',
                    style: GoogleFonts.outfit(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Table(
                    columnWidths: const {
                      0: FlexColumnWidth(2),
                      1: FlexColumnWidth(2),
                      2: FlexColumnWidth(2),
                      3: FlexColumnWidth(2),
                    },
                    children: [
                      TableRow(
                        decoration: BoxDecoration(
                          color: AppColors.glassSurface,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        children: ['Month', 'Assigned', 'Completed', 'Rate']
                            .map((h) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 8, horizontal: 4),
                                  child: Text(
                                    h,
                                    style: GoogleFonts.outfit(
                                      color: AppColors.textMuted,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                      ...data.map((row) {
                        final assigned = row['assigned'] as int;
                        final comp = row['completed'] as int;
                        final rate = assigned > 0
                            ? ((comp / assigned) * 100).toInt()
                            : 0;
                        return TableRow(
                          children: [
                            _tableCell(row['month'] as String),
                            _tableCell('$assigned'),
                            _tableCell('$comp', color: AppColors.statusCompleted),
                            _tableCell('$rate%',
                                color: rate >= 80
                                    ? AppColors.statusCompleted
                                    : AppColors.statusPending),
                          ],
                        );
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFacultyTab(List<Map<String, dynamic>> perfData) {
    if (perfData.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.people_outline_rounded,
        title: 'No Faculty Data',
        message:
            'Add faculty members and assign tasks to see performance analytics.',
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          FadeInDown(
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Faculty Performance Scores',
                    style: GoogleFonts.outfit(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 200,
                    child: BarChart(
                      BarChartData(
                        maxY: 100,
                        barTouchData: BarTouchData(enabled: true),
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
                              getTitlesWidget: (val, meta) {
                                final i = val.toInt();
                                if (i >= 0 && i < perfData.length) {
                                  final name = perfData[i]['name'] as String;
                                  final shortName = name.split(' ').first;
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(shortName,
                                        style: GoogleFonts.outfit(
                                            color: AppColors.textMuted,
                                            fontSize: 9)),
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
                        barGroups: perfData.asMap().entries.map((e) {
                          final score = (e.value['score'] as double);
                          final color = score >= 90
                              ? AppColors.statusCompleted
                              : score >= 75
                                  ? AppColors.statusPending
                                  : AppColors.priorityHigh;
                          return BarChartGroupData(
                            x: e.key,
                            barRods: [
                              BarChartRodData(
                                toY: score,
                                gradient: LinearGradient(
                                  colors: [color, color.withValues(alpha: 0.6)],
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                ),
                                width: 28,
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(6)),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          ...perfData.asMap().entries.map((e) {
            final faculty = e.value;
            final score = faculty['score'] as double;
            final color = score >= 90
                ? AppColors.statusCompleted
                : score >= 75
                    ? AppColors.statusPending
                    : AppColors.priorityHigh;
            return FadeInUp(
              delay: Duration(milliseconds: 200 + (e.key * 100)),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.backgroundWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.glassBorder),
                  boxShadow: AppColors.softShadow,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor:
                          AppColors.primaryBlue.withValues(alpha: 0.2),
                      child: Text(
                        (faculty['name'] as String)
                            .split(' ')
                            .map((n) => n.isNotEmpty ? n[0] : '')
                            .take(2)
                            .join(),
                        style: GoogleFonts.outfit(
                          color: AppColors.primaryBlue,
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
                            faculty['name'] as String,
                            style: GoogleFonts.outfit(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '${faculty['tasks']} tasks assigned',
                            style: GoogleFonts.outfit(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: color.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        '$score%',
                        style: GoogleFonts.outfit(
                          color: color,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _miniStat(String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.outfit(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.outfit(color: AppColors.textMuted, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  PieChartSectionData _pieSection(String label, int value, Color color) {
    return PieChartSectionData(
      color: color,
      value: value > 0 ? value.toDouble() : 0.001,
      title: value > 0 ? '$value' : '',
      radius: 55,
      titleStyle: const TextStyle(
          color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
    );
  }

  Widget _pieLegend(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label,
            style: GoogleFonts.outfit(
                color: AppColors.textMuted, fontSize: 11)),
      ],
    );
  }

  Widget _lineLegend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 3,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: GoogleFonts.outfit(
                color: AppColors.textMuted, fontSize: 11)),
      ],
    );
  }

  Widget _tableCell(String text, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Text(
        text,
        style: GoogleFonts.outfit(
          color: color ?? AppColors.textPrimary,
          fontSize: 12,
          fontWeight: color != null ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}
