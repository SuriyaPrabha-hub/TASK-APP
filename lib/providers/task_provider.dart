import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';
import '../models/notification_model.dart';

class TaskProvider extends ChangeNotifier {
  static const String _userKey = 'app_user';
  static const String _tasksKey = 'app_tasks';
  static const String _facultyKey = 'app_faculty';
  static const String _notificationsKey = 'app_notifications';
  static const String _activitiesKey = 'app_activities';

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  UserModel _currentUser = UserModel(
    id: 'u001',
    name: 'Department Head',
    email: 'hod@institution.edu',
    role: 'HOD',
    department: 'Computer Science & Engineering',
    designation: 'Head of Department',
    phone: '+91 98765 43210',
    avatarInitials: 'DH',
    joinedDate: DateTime(2023, 1, 1),
  );

  List<TaskModel> _tasks = [];
  List<UserModel> _facultyList = [];
  List<NotificationModel> _notifications = [];
  List<Map<String, dynamic>> _activities = [];

  UserModel get currentUser => _currentUser;
  List<TaskModel> get tasks => List.unmodifiable(_tasks);
  List<UserModel> get facultyList => List.unmodifiable(_facultyList);
  List<NotificationModel> get notifications => List.unmodifiable(_notifications);
  List<Map<String, dynamic>> get activities => List.unmodifiable(_activities);

  Future<void> init() async {
    if (_isInitialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load User
      final userStr = prefs.getString(_userKey);
      if (userStr != null && userStr.isNotEmpty) {
        _currentUser = UserModel.fromJson(jsonDecode(userStr));
      }

      // Load Tasks
      final tasksStr = prefs.getString(_tasksKey);
      if (tasksStr != null && tasksStr.isNotEmpty) {
        final List list = jsonDecode(tasksStr);
        _tasks = list.map((e) => TaskModel.fromJson(e)).toList();
      }

      // Load Faculty
      final facultyStr = prefs.getString(_facultyKey);
      if (facultyStr != null && facultyStr.isNotEmpty) {
        final List list = jsonDecode(facultyStr);
        _facultyList = list.map((e) => UserModel.fromJson(e)).toList();
      }

      // Load Notifications
      final notifStr = prefs.getString(_notificationsKey);
      if (notifStr != null && notifStr.isNotEmpty) {
        final List list = jsonDecode(notifStr);
        _notifications = list.map((e) => NotificationModel.fromJson(e)).toList();
      }

      // Load Activities
      final actStr = prefs.getString(_activitiesKey);
      if (actStr != null && actStr.isNotEmpty) {
        final List list = jsonDecode(actStr);
        _activities = List<Map<String, dynamic>>.from(list);
      }
    } catch (e) {
      debugPrint('Error initializing TaskProvider storage: $e');
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> _saveAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, jsonEncode(_currentUser.toJson()));
      await prefs.setString(_tasksKey, jsonEncode(_tasks.map((t) => t.toJson()).toList()));
      await prefs.setString(_facultyKey, jsonEncode(_facultyList.map((f) => f.toJson()).toList()));
      await prefs.setString(_notificationsKey, jsonEncode(_notifications.map((n) => n.toJson()).toList()));
      await prefs.setString(_activitiesKey, jsonEncode(_activities));
    } catch (e) {
      debugPrint('Error saving TaskProvider storage: $e');
    }
  }

  // --- USER PROFILE ---
  Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? department,
    String? designation,
    String? role,
  }) async {
    String initials = _currentUser.avatarInitials;
    final updatedName = name ?? _currentUser.name;
    if (updatedName.trim().isNotEmpty) {
      final parts = updatedName.trim().split(' ');
      if (parts.length >= 2) {
        initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
        initials = parts[0][0].toUpperCase();
      }
    }

    _currentUser = _currentUser.copyWith(
      name: updatedName,
      email: email ?? _currentUser.email,
      phone: phone ?? _currentUser.phone,
      department: department ?? _currentUser.department,
      designation: designation ?? _currentUser.designation,
      role: role ?? _currentUser.role,
      avatarInitials: initials,
    );
    await _saveAll();
    notifyListeners();
  }

  // --- FACULTY MANAGEMENT ---
  Future<void> addFaculty({
    required String name,
    required String email,
    required String department,
    required String designation,
    required String phone,
  }) async {
    final parts = name.trim().split(' ');
    String initials = 'F';
    if (parts.length >= 2) {
      initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      initials = parts[0][0].toUpperCase();
    }

    final newFaculty = UserModel(
      id: 'f_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      role: 'faculty',
      department: department,
      designation: designation,
      phone: phone,
      avatarInitials: initials,
      totalTasksAssigned: 0,
      completedTasks: 0,
      pendingTasks: 0,
      overdueTasks: 0,
      performanceScore: 100.0,
      joinedDate: DateTime.now(),
    );

    _facultyList.add(newFaculty);
    await _saveAll();
    notifyListeners();
  }

  Future<void> updateFaculty(UserModel updated) async {
    final index = _facultyList.indexWhere((f) => f.id == updated.id);
    if (index != -1) {
      _facultyList[index] = updated;
      await _saveAll();
      notifyListeners();
    }
  }

  Future<void> deleteFaculty(String facultyId) async {
    _facultyList.removeWhere((f) => f.id == facultyId);
    await _saveAll();
    notifyListeners();
  }

  // --- TASK MANAGEMENT ---
  Future<void> addTask({
    required String title,
    required String description,
    required String priority,
    required DateTime deadline,
    required String assignedTo,
    required String category,
    required String department,
    String? remarks,
    List<String> tags = const [],
  }) async {
    final newTaskId = 't_${DateTime.now().millisecondsSinceEpoch}';
    final newTask = TaskModel(
      id: newTaskId,
      title: title,
      description: description,
      priority: priority,
      status: 'pending',
      deadline: deadline,
      createdAt: DateTime.now(),
      assignedBy: _currentUser.name,
      assignedTo: assignedTo,
      department: department,
      category: category,
      progressPercentage: 0,
      tags: tags,
      remarks: remarks,
    );

    _tasks.insert(0, newTask);

    // Create Notification
    final newNotif = NotificationModel(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      title: 'New Task Assigned',
      message: 'Task "$title" has been assigned to $assignedTo.',
      type: 'task_assigned',
      timestamp: DateTime.now(),
      isRead: false,
      taskId: newTaskId,
    );
    _notifications.insert(0, newNotif);

    // Create Activity
    _activities.insert(0, {
      'title': 'New Assignment',
      'subtitle': 'Task "$title" assigned to $assignedTo',
      'time': 'Just now',
      'icon': 'assignment',
      'color': 'blue',
    });

    _recalculateFacultyStats();
    await _saveAll();
    notifyListeners();
  }

  Future<void> updateTaskStatus(String taskId, String newStatus, {int? progress, String? remarks}) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;

    final oldTask = _tasks[index];
    int updatedProgress = progress ?? oldTask.progressPercentage;
    if (newStatus == 'completed') {
      updatedProgress = 100;
    }

    final updatedTask = oldTask.copyWith(
      status: newStatus,
      progressPercentage: updatedProgress,
      remarks: remarks ?? oldTask.remarks,
    );

    _tasks[index] = updatedTask;

    // Create notification if status changed to completed or overdue
    if (newStatus == 'completed') {
      _notifications.insert(
        0,
        NotificationModel(
          id: 'n_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Task Completed',
          message: '${oldTask.assignedTo} completed "${oldTask.title}"',
          type: 'task_completed',
          timestamp: DateTime.now(),
          isRead: false,
          taskId: taskId,
        ),
      );

      _activities.insert(0, {
        'title': 'Task Completed',
        'subtitle': '${oldTask.assignedTo} completed ${oldTask.title}',
        'time': 'Just now',
        'icon': 'check_circle',
        'color': 'green',
      });
    } else {
      _activities.insert(0, {
        'title': 'Task Updated',
        'subtitle': 'Status of "${oldTask.title}" changed to ${newStatus.replaceAll('_', ' ')}',
        'time': 'Just now',
        'icon': 'trending_up',
        'color': 'orange',
      });
    }

    _recalculateFacultyStats();
    await _saveAll();
    notifyListeners();
  }

  Future<void> deleteTask(String taskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = _tasks[index];
      _tasks.removeAt(index);
      _notifications.removeWhere((n) => n.taskId == taskId);

      _activities.insert(0, {
        'title': 'Task Deleted',
        'subtitle': 'Task "${task.title}" was deleted',
        'time': 'Just now',
        'icon': 'delete',
        'color': 'red',
      });

      _recalculateFacultyStats();
      await _saveAll();
      notifyListeners();
    }
  }

  // --- NOTIFICATION ACTIONS ---
  Future<void> markNotificationRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      await _saveAll();
      notifyListeners();
    }
  }

  Future<void> markAllNotificationsRead() async {
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    await _saveAll();
    notifyListeners();
  }

  Future<void> clearNotifications() async {
    _notifications.clear();
    await _saveAll();
    notifyListeners();
  }

  Future<void> removeNotification(String notificationId) async {
    _notifications.removeWhere((n) => n.id == notificationId);
    await _saveAll();
    notifyListeners();
  }


  // --- STATS & COMPUTED DATA ---
  Map<String, int> get taskStats {
    final total = _tasks.length;
    final pending = _tasks.where((t) => t.status == 'pending').length;
    final inProgress = _tasks.where((t) => t.status == 'in_progress').length;
    final completed = _tasks.where((t) => t.status == 'completed').length;
    final overdue = _tasks.where((t) => t.status == 'overdue').length;
    final rejected = _tasks.where((t) => t.status == 'rejected').length;
    final highPriority = _tasks.where((t) => t.priority == 'high').length;
    final mediumPriority = _tasks.where((t) => t.priority == 'medium').length;
    final lowPriority = _tasks.where((t) => t.priority == 'low').length;

    return {
      'total': total,
      'pending': pending,
      'inProgress': inProgress,
      'completed': completed,
      'overdue': overdue,
      'rejected': rejected,
      'highPriority': highPriority,
      'mediumPriority': mediumPriority,
      'lowPriority': lowPriority,
    };
  }

  int get unreadNotificationCount => _notifications.where((n) => !n.isRead).length;

  List<Map<String, dynamic>> get monthlyTaskData {
    if (_tasks.isEmpty) return [];
    // Dynamic calculation by month
    final Map<String, Map<String, int>> monthMap = {};

    for (final t in _tasks) {
      final monthName = _monthAbbr(t.createdAt.month);
      monthMap.putIfAbsent(monthName, () => {'assigned': 0, 'completed': 0});
      monthMap[monthName]!['assigned'] = monthMap[monthName]!['assigned']! + 1;
      if (t.status == 'completed') {
        monthMap[monthName]!['completed'] = monthMap[monthName]!['completed']! + 1;
      }
    }

    return monthMap.entries
        .map((e) => {
              'month': e.key,
              'assigned': e.value['assigned'],
              'completed': e.value['completed'],
            })
        .toList();
  }

  List<Map<String, dynamic>> get departmentPerformance {
    if (_facultyList.isEmpty) return [];
    return _facultyList.map((f) {
      final assignedTasks = _tasks.where((t) => t.assignedTo.toLowerCase() == f.name.toLowerCase()).toList();
      final total = assignedTasks.length;
      final completed = assignedTasks.where((t) => t.status == 'completed').length;
      final score = total > 0 ? ((completed / total) * 100) : 0.0;
      return {
        'name': f.name,
        'score': double.parse(score.toStringAsFixed(1)),
        'tasks': total,
      };
    }).toList();
  }

  void _recalculateFacultyStats() {
    for (int i = 0; i < _facultyList.length; i++) {
      final f = _facultyList[i];
      final assignedTasks = _tasks.where((t) => t.assignedTo.toLowerCase() == f.name.toLowerCase()).toList();
      final total = assignedTasks.length;
      final completed = assignedTasks.where((t) => t.status == 'completed').length;
      final pending = assignedTasks.where((t) => t.status == 'pending' || t.status == 'in_progress').length;
      final overdue = assignedTasks.where((t) => t.status == 'overdue').length;
      final score = total > 0 ? ((completed / total) * 100) : 100.0;

      _facultyList[i] = f.copyWith(
        totalTasksAssigned: total,
        completedTasks: completed,
        pendingTasks: pending,
        overdueTasks: overdue,
        performanceScore: double.parse(score.toStringAsFixed(1)),
      );
    }
  }

  String _monthAbbr(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[(month - 1) % 12];
  }
}
