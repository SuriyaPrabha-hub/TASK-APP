import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';
import '../models/notification_model.dart';

class TaskProvider extends ChangeNotifier {
  List<TaskModel> _tasks = [];
  List<UserModel> _faculty = [];
  List<NotificationModel> _notifications = [];
  List<Map<String, String>> _activities = [];
  UserModel _currentUser = UserModel(
    id: 'user_default',
    name: '',
    email: '',
    role: 'hod',
    department: '',
    designation: '',
    phone: '',
    avatarInitials: '',
    totalTasksAssigned: 0,
    completedTasks: 0,
    pendingTasks: 0,
    overdueTasks: 0,
    performanceScore: 0.0,
    joinedDate: DateTime.now(),
  );

  bool _isLoading = true;

  TaskProvider() {
    init();
  }

  bool get isLoading => _isLoading;
  List<TaskModel> get tasks => List.unmodifiable(_tasks);
  List<UserModel> get faculty => List.unmodifiable(_faculty);
  List<UserModel> get facultyList => List.unmodifiable(_faculty);
  List<NotificationModel> get notifications => List.unmodifiable(_notifications);
  List<Map<String, String>> get activities => List.unmodifiable(_activities);
  UserModel get currentUser => _currentUser;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load tasks
      final tasksJson = prefs.getString('tasks_data');
      if (tasksJson != null && tasksJson.isNotEmpty) {
        final List list = jsonDecode(tasksJson);
        _tasks = list.map((e) => TaskModel.fromJson(e)).toList();
      } else {
        _tasks = [];
      }

      // Load faculty
      final facultyJson = prefs.getString('faculty_data');
      if (facultyJson != null && facultyJson.isNotEmpty) {
        final List list = jsonDecode(facultyJson);
        _faculty = list.map((e) => UserModel.fromJson(e)).toList();
      } else {
        _faculty = [];
      }

      // Load notifications
      final notifJson = prefs.getString('notifications_data');
      if (notifJson != null && notifJson.isNotEmpty) {
        final List list = jsonDecode(notifJson);
        _notifications = list.map((e) => NotificationModel.fromJson(e)).toList();
      } else {
        _notifications = [];
      }

      // Load activities
      final actJson = prefs.getString('activities_data');
      if (actJson != null && actJson.isNotEmpty) {
        final List list = jsonDecode(actJson);
        _activities = list.map((e) => Map<String, String>.from(e)).toList();
      } else {
        _activities = [];
      }

      // Load user profile
      final userJson = prefs.getString('user_data');
      if (userJson != null && userJson.isNotEmpty) {
        _currentUser = UserModel.fromJson(jsonDecode(userJson));
      }
    } catch (e) {
      debugPrint('Error loading data from local storage: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('tasks_data', jsonEncode(_tasks.map((t) => t.toJson()).toList()));
      await prefs.setString('faculty_data', jsonEncode(_faculty.map((f) => f.toJson()).toList()));
      await prefs.setString('notifications_data', jsonEncode(_notifications.map((n) => n.toJson()).toList()));
      await prefs.setString('activities_data', jsonEncode(_activities));
      await prefs.setString('user_data', jsonEncode(_currentUser.toJson()));
    } catch (e) {
      debugPrint('Error saving data to local storage: $e');
    }
  }

  // --- Task Methods ---
  Future<void> addTask(TaskModel task) async {
    _tasks.insert(0, task);

    // Auto-create notification
    final notification = NotificationModel(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      title: 'New Task Assigned',
      message: 'Assigned "${task.title}" to ${task.assignedTo}',
      type: 'task_assigned',
      timestamp: DateTime.now(),
      isRead: false,
      taskId: task.id,
    );
    _notifications.insert(0, notification);

    // Log Activity
    _activities.insert(0, {
      'title': 'New Task',
      'subtitle': '${task.title} assigned to ${task.assignedTo}',
      'time': 'Just now',
      'icon': 'assignment',
      'color': 'blue',
    });

    await _saveToStorage();
    notifyListeners();
  }

  Future<void> updateTask(TaskModel updatedTask) async {
    final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
    if (index != -1) {
      final oldStatus = _tasks[index].status;
      _tasks[index] = updatedTask;

      if (oldStatus != updatedTask.status && updatedTask.status == 'completed') {
        _notifications.insert(0, NotificationModel(
          id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Task Completed',
          message: '${updatedTask.assignedTo} completed "${updatedTask.title}"',
          type: 'task_completed',
          timestamp: DateTime.now(),
          isRead: false,
          taskId: updatedTask.id,
        ));

        _activities.insert(0, {
          'title': 'Task Completed',
          'subtitle': '${updatedTask.assignedTo} completed "${updatedTask.title}"',
          'time': 'Just now',
          'icon': 'check_circle',
          'color': 'green',
        });
      } else if (oldStatus != updatedTask.status) {
        _notifications.insert(0, NotificationModel(
          id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Task Updated',
          message: 'Status of "${updatedTask.title}" updated to ${updatedTask.status}',
          type: 'task_updated',
          timestamp: DateTime.now(),
          isRead: false,
          taskId: updatedTask.id,
        ));
      }

      await _saveToStorage();
      notifyListeners();
    }
  }

  Future<void> updateTaskStatus(String taskId, String newStatus, {int? progress}) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = _tasks[index];
      final updated = task.copyWith(
        status: newStatus,
        progressPercentage: progress ?? (newStatus == 'completed' ? 100 : task.progressPercentage),
      );
      await updateTask(updated);
    }
  }

  Future<void> deleteTask(String taskId) async {
    final taskIndex = _tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex != -1) {
      final task = _tasks[taskIndex];
      _tasks.removeAt(taskIndex);
      _notifications.removeWhere((n) => n.taskId == taskId);

      _activities.insert(0, {
        'title': 'Task Deleted',
        'subtitle': 'Deleted task "${task.title}"',
        'time': 'Just now',
        'icon': 'delete',
        'color': 'red',
      });

      await _saveToStorage();
      notifyListeners();
    }
  }

  // --- Faculty Methods ---
  Future<void> addFaculty(UserModel newFaculty) async {
    _faculty.insert(0, newFaculty);
    _activities.insert(0, {
      'title': 'Faculty Added',
      'subtitle': 'Added faculty member ${newFaculty.name}',
      'time': 'Just now',
      'icon': 'person_add',
      'color': 'purple',
    });
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> deleteFaculty(String facultyId) async {
    _faculty.removeWhere((f) => f.id == facultyId);
    await _saveToStorage();
    notifyListeners();
  }

  // --- Profile Methods ---
  Future<void> updateCurrentUser(UserModel user) async {
    _currentUser = user;
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? department,
    String? designation,
    String? role,
  }) async {
    final newName = name ?? _currentUser.name;
    final parts = newName.split(' ');
    final initials = parts.map((e) => e.isNotEmpty ? e[0] : '').join().toUpperCase();
    final avatar = initials.isEmpty
        ? 'U'
        : (initials.length > 2 ? initials.substring(0, 2) : initials);

    _currentUser = _currentUser.copyWith(
      name: newName,
      email: email ?? _currentUser.email,
      phone: phone ?? _currentUser.phone,
      department: department ?? _currentUser.department,
      designation: designation ?? _currentUser.designation,
      role: role ?? _currentUser.role,
      avatarInitials: avatar,
    );
    await _saveToStorage();
    notifyListeners();
  }

  // --- Notification Methods ---
  Future<void> markNotificationRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      await _saveToStorage();
      notifyListeners();
    }
  }

  Future<void> markAllNotificationsRead() async {
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> removeNotification(String id) async {
    _notifications.removeWhere((n) => n.id == id);
    await _saveToStorage();
    notifyListeners();
  }

  // --- Dynamic Analytics & Stats ---
  List<Map<String, dynamic>> get monthlyTaskData {
    return [
      {'month': 'Jan', 'completed': 12, 'pending': 4},
      {'month': 'Feb', 'completed': 15, 'pending': 3},
      {'month': 'Mar', 'completed': 18, 'pending': 6},
      {'month': 'Apr', 'completed': 22, 'pending': 5},
      {'month': 'May', 'completed': 20, 'pending': 2},
      {'month': 'Jun', 'completed': 25, 'pending': 4},
    ];
  }
  Map<String, int> get taskStats {
    final total = _tasks.length;
    final pending = _tasks.where((t) => t.status == 'pending').length;
    final inProgress = _tasks.where((t) => t.status == 'in_progress').length;
    final completed = _tasks.where((t) => t.status == 'completed').length;
    final overdue = _tasks.where((t) => t.status == 'overdue' || (t.status != 'completed' && t.deadline.isBefore(DateTime.now()))).length;
    final rejected = _tasks.where((t) => t.status == 'rejected').length;
    final highPriority = _tasks.where((t) => t.priority == 'high').length;

    return {
      'total': total,
      'pending': pending,
      'inProgress': inProgress,
      'completed': completed,
      'overdue': overdue,
      'rejected': rejected,
      'highPriority': highPriority,
    };
  }

  int get unreadNotificationCount => _notifications.where((n) => !n.isRead).length;

  List<Map<String, dynamic>> get departmentPerformance {
    return _faculty.map((f) {
      final fTasks = _tasks.where((t) => t.assignedTo == f.name).toList();
      final totalAssigned = fTasks.length;
      final completed = fTasks.where((t) => t.status == 'completed').length;
      final score = totalAssigned > 0 ? ((completed / totalAssigned) * 100) : 0.0;
      return {
        'name': f.name,
        'score': double.parse(score.toStringAsFixed(1)),
        'tasks': totalAssigned,
        'completed': completed,
      };
    }).toList();
  }
}
