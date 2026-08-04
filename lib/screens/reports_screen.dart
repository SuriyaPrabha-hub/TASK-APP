import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/dummy_data_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/section_header.dart';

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
    final stats = DummyDataService.taskStats;
    final total = stats['total']!;
    final completed = stats['completed']!;
    final completionRate = total > 0 ? (completed / total * 100).toInt() : 0;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundDark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Reports',
          style: GoogleFonts.outfit(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_rounded,
                color: AppColors.primaryBlue),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Report downloaded!')),
            ),
          ),
        ],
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
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(stats, completionRate),
          _buildMonthlyTab(),
          _buildFacultyTab(),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(Map<String, int> stats, int completionRate) {
    final total = stats['total'] ?? 0;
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
                _miniStat('${stats['total']}', 'Total',
                    AppColors.primaryBlue),
                _miniStat('${stats['completed']}', 'Done',
                    AppColors.statusCompleted),
                _miniStat('${stats['overdue']}', 'Overdue',
                    AppColors.statusOverdue),
                _miniStat('${stats['rejected']}', 'Rejected',
                    AppColors.statusRejected),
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
                          _pieSection('Completed', stats['completed']!,
                              AppColors.statusCompleted),
                          _pieSection('Pending', stats['pending']!,
                              AppColors.statusPending),
                          _pieSection('In Progress', stats['inProgress']!,
                              AppColors.statusInProgress),
                          _pieSection('Overdue', stats['overdue']!,
                              AppColors.statusOverdue),
                          _pieSection('Rejected', stats['rejected']!,
                              AppColors.statusRejected),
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
                    final count = DummyDataService.tasks
                        .where((t) => t.priority == priority)
                        .length;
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
                                valueColor:
                                    AlwaysStoppedAnimation(color),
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

  Widget _buildMonthlyTab() {
    final data = DummyDataService.monthlyTaskData;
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
                    'Sep 2024 - Feb 2025',
                    style: GoogleFonts.outfit(
                        color: AppColors.textMuted, fontSize: 12),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 220,
                    child: LineChart(
                      LineChartData(
                        minY: 0,
                        maxY: 16,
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
                                final months = [
                                  'Sep',
                                  'Oct',
                                  'Nov',
                                  'Dec',
                                  'Jan',
                                  'Feb'
                                ];
                                final i = val.toInt();
                                if (i >= 0 && i < months.length) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(months[i],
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
                                strokeColor: AppColors.backgroundDark,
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
                                strokeColor: AppColors.backgroundDark,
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
                        final rate =
                            ((row['completed'] as int) / (row['assigned'] as int) * 100)
                                .toInt();
                        return TableRow(
                          children: [
                            _tableCell(row['month'] as String),
                            _tableCell('${row['assigned']}'),
                            _tableCell('${row['completed']}',
                                color: AppColors.statusCompleted),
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

  Widget _buildFacultyTab() {
    final perfData = DummyDataService.departmentPerformance;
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
                                final names = [
                                  'Anita',
                                  'Meera',
                                  'Priya',
                                  'Vikram',
                                  'Suresh'
                                ];
                                final i = val.toInt();
                                if (i >= 0 && i < names.length) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(names[i],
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
                  color: AppColors.backgroundCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.glassBorder),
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
                            .map((n) => n[0])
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
      value: value.toDouble(),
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

  Widget _tableCell(String text, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Text(
        text,
        style: GoogleFonts.outfit(
          color: color ?? AppColors.textPrimary,
          fontSize: 12,
          fontWeight:
              color != null ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}
