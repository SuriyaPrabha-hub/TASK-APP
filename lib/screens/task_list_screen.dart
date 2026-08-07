import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../theme/app_colors.dart';
import '../utils/app_routes.dart';
import '../utils/helpers.dart';
import '../widgets/app_drawer.dart';
import '../widgets/task_card.dart';
import '../widgets/shimmer_loader.dart';
import '../widgets/empty_state_widget.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  String _filterPriority = 'All';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _statusTabs = [
    'All',
    'Pending',
    'In Progress',
    'Completed',
    'Overdue',
    'Rejected'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _statusTabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<TaskModel> _filteredTasks(List<TaskModel> allTasks, String statusFilter) {
    return allTasks.where((task) {
      final matchesStatus = statusFilter == 'All' ||
          AppHelpers.statusLabel(task.status).toLowerCase() ==
              statusFilter.toLowerCase();
      final matchesSearch = _searchQuery.isEmpty ||
          task.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          task.assignedTo.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesPriority = _filterPriority == 'All' ||
          task.priority.toLowerCase() == _filterPriority.toLowerCase();
      return matchesStatus && matchesSearch && matchesPriority;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final allTasks = provider.tasks;
    final isLoading = provider.isLoading;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundWhite,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: AppColors.textPrimary),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: Text(
          'Task Management',
          style: GoogleFonts.outfit(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded,
                color: AppColors.primaryBlue),
            onPressed: _showFilterSheet,
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded, color: AppColors.primaryBlue),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.assignTask),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: Column(
          children: [
            // Search Bar
            FadeInDown(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: TextField(
                  controller: _searchController,
                  style: GoogleFonts.outfit(color: AppColors.textPrimary),
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search tasks or faculty...',
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: AppColors.primaryBlue),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded,
                                color: AppColors.textMuted),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                ),
              ),
            ),

            // Filter chips
            if (_filterPriority != 'All')
              Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppHelpers.priorityColor(_filterPriority)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppHelpers.priorityColor(_filterPriority)
                              .withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Priority: $_filterPriority',
                            style: GoogleFonts.outfit(
                              color: AppHelpers.priorityColor(_filterPriority),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () =>
                                setState(() => _filterPriority = 'All'),
                            child: Icon(
                              Icons.close_rounded,
                              size: 14,
                              color: AppHelpers.priorityColor(_filterPriority),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Tab Bar
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.backgroundWhite,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.glassBorder),
                boxShadow: AppColors.softShadow,
              ),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.textSecondary,
                labelStyle: GoogleFonts.outfit(
                    fontWeight: FontWeight.w700, fontSize: 13),
                unselectedLabelStyle:
                    GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w500),
                indicator: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                padding: const EdgeInsets.all(4),
                dividerColor: Colors.transparent,
                tabs: _statusTabs
                    .map((tab) => Tab(text: tab, height: 36))
                    .toList(),
              ),
            ),

            const SizedBox(height: 14),

          // Task List
          Expanded(
            child: isLoading
                ? ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: 5,
                    itemBuilder: (_, __) => const ShimmerTaskCard(),
                  )
                : TabBarView(
                    controller: _tabController,
                    children: _statusTabs.map((status) {
                      final tasks = _filteredTasks(allTasks, status);
                      if (tasks.isEmpty) {
                        return _buildEmptyState();
                      }
                      return AnimationLimiter(
                        child: ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: tasks.length,
                          itemBuilder: (context, index) {
                            return AnimationConfiguration.staggeredList(
                              position: index,
                              duration:
                                  const Duration(milliseconds: 350),
                              child: SlideAnimation(
                                verticalOffset: 20,
                                child: FadeInAnimation(
                                  child: TaskCard(
                                    task: tasks[index],
                                    onTap: () => Navigator.pushNamed(
                                      context,
                                      AppRoutes.taskDetail,
                                      arguments: tasks[index],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: FadeIn(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.assignment_outlined,
                  color: AppColors.primaryBlue, size: 56),
            ),
            const SizedBox(height: 16),
            Text(
              'No Tasks Yet',
              style: GoogleFonts.outfit(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap "+ New Task"',
              style: GoogleFonts.outfit(
                  color: AppColors.textMuted, fontSize: 14),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryPurple,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.assignTask),
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: Text(
                '+ New Task',
                style: GoogleFonts.outfit(
                    color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.backgroundWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.all(24),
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
                'Filter by Priority',
                style: GoogleFonts.outfit(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                children: ['All', 'High', 'Medium', 'Low'].map((p) {
                  final selected = _filterPriority == p;
                  final color = p == 'All'
                      ? AppColors.primaryBlue
                      : AppHelpers.priorityColor(p.toLowerCase());
                  return GestureDetector(
                    onTap: () {
                      setSheetState(() {});
                      setState(() => _filterPriority = p);
                      Navigator.pop(ctx);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? color.withValues(alpha: 0.12)
                            : AppColors.backgroundElevated,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected
                              ? color
                              : AppColors.glassBorder,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        p,
                        style: GoogleFonts.outfit(
                          color: selected ? color : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
