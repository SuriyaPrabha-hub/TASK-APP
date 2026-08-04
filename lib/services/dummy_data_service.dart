import '../models/task_model.dart';
import '../models/user_model.dart';
import '../models/notification_model.dart';

class DummyDataService {
  static final DummyDataService _instance = DummyDataService._internal();
  factory DummyDataService() => _instance;
  DummyDataService._internal();

  // Current logged-in user (HOD)
  static final UserModel currentUser = UserModel(
    id: 'u001',
    name: 'Dr. Rajesh Kumar',
    email: 'rajesh.kumar@gic.edu.in',
    role: 'hod',
    department: 'Computer Science & Engineering',
    designation: 'Head of Department',
    phone: '+91 98765 43210',
    avatarInitials: 'RK',
    totalTasksAssigned: 48,
    completedTasks: 32,
    pendingTasks: 12,
    overdueTasks: 4,
    performanceScore: 89.5,
    joinedDate: DateTime(2018, 6, 15),
  );

  // Faculty Members
  static final List<UserModel> faculty = [
    UserModel(
      id: 'f001',
      name: 'Prof. Anita Sharma',
      email: 'anita.sharma@gic.edu.in',
      role: 'faculty',
      department: 'Computer Science & Engineering',
      designation: 'Associate Professor',
      phone: '+91 97654 32109',
      avatarInitials: 'AS',
      totalTasksAssigned: 15,
      completedTasks: 12,
      pendingTasks: 2,
      overdueTasks: 1,
      performanceScore: 92.3,
      joinedDate: DateTime(2019, 8, 1),
    ),
    UserModel(
      id: 'f002',
      name: 'Prof. Vikram Singh',
      email: 'vikram.singh@gic.edu.in',
      role: 'faculty',
      department: 'Computer Science & Engineering',
      designation: 'Assistant Professor',
      phone: '+91 96543 21098',
      avatarInitials: 'VS',
      totalTasksAssigned: 18,
      completedTasks: 11,
      pendingTasks: 5,
      overdueTasks: 2,
      performanceScore: 78.6,
      joinedDate: DateTime(2020, 7, 15),
    ),
    UserModel(
      id: 'f003',
      name: 'Dr. Priya Menon',
      email: 'priya.menon@gic.edu.in',
      role: 'faculty',
      department: 'Computer Science & Engineering',
      designation: 'Associate Professor',
      phone: '+91 95432 10987',
      avatarInitials: 'PM',
      totalTasksAssigned: 20,
      completedTasks: 17,
      pendingTasks: 2,
      overdueTasks: 1,
      performanceScore: 95.0,
      joinedDate: DateTime(2017, 3, 20),
    ),
    UserModel(
      id: 'f004',
      name: 'Prof. Suresh Patel',
      email: 'suresh.patel@gic.edu.in',
      role: 'faculty',
      department: 'Computer Science & Engineering',
      designation: 'Assistant Professor',
      phone: '+91 94321 09876',
      avatarInitials: 'SP',
      totalTasksAssigned: 12,
      completedTasks: 7,
      pendingTasks: 3,
      overdueTasks: 2,
      performanceScore: 72.1,
      joinedDate: DateTime(2021, 1, 10),
    ),
    UserModel(
      id: 'f005',
      name: 'Dr. Meera Krishnan',
      email: 'meera.krishnan@gic.edu.in',
      role: 'faculty',
      department: 'Computer Science & Engineering',
      designation: 'Professor',
      phone: '+91 93210 98765',
      avatarInitials: 'MK',
      totalTasksAssigned: 22,
      completedTasks: 20,
      pendingTasks: 1,
      overdueTasks: 1,
      performanceScore: 97.5,
      joinedDate: DateTime(2015, 5, 8),
    ),
  ];

  // Tasks
  static final List<TaskModel> tasks = [
    TaskModel(
      id: 't001',
      title: 'Prepare Question Bank for Semester Exam',
      description:
          'Create a comprehensive question bank with 200 questions covering all units of Data Structures and Algorithms. Include MCQs, short answers, and long answers with difficulty levels.',
      priority: 'high',
      status: 'in_progress',
      deadline: DateTime.now().add(const Duration(days: 3)),
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
      assignedBy: 'Dr. Rajesh Kumar',
      assignedTo: 'Prof. Anita Sharma',
      department: 'CSE',
      category: 'Academic',
      progressPercentage: 65,
      tags: ['exam', 'question-bank', 'DSA'],
    ),
    TaskModel(
      id: 't002',
      title: 'Update Course Curriculum for AI/ML',
      description:
          'Review and update the AI/ML course curriculum to incorporate latest industry trends. Add modules on Large Language Models, Generative AI, and responsible AI practices.',
      priority: 'high',
      status: 'pending',
      deadline: DateTime.now().add(const Duration(days: 7)),
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      assignedBy: 'Dr. Rajesh Kumar',
      assignedTo: 'Dr. Priya Menon',
      department: 'CSE',
      category: 'Curriculum',
      progressPercentage: 0,
      tags: ['curriculum', 'AI/ML', 'update'],
    ),
    TaskModel(
      id: 't003',
      title: 'Faculty Development Program Report',
      description:
          'Compile a detailed report on the Faculty Development Program held last month. Include attendance records, feedback forms, learning outcomes, and recommendations.',
      priority: 'medium',
      status: 'completed',
      deadline: DateTime.now().subtract(const Duration(days: 2)),
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      assignedBy: 'Dr. Rajesh Kumar',
      assignedTo: 'Prof. Vikram Singh',
      department: 'CSE',
      category: 'Administration',
      progressPercentage: 100,
      tags: ['FDP', 'report', 'administration'],
    ),
    TaskModel(
      id: 't004',
      title: 'Lab Manual Update for Software Engineering',
      description:
          'Update the lab manual for the Software Engineering course with new experiments covering Agile methodologies, DevOps practices, and modern testing frameworks.',
      priority: 'medium',
      status: 'overdue',
      deadline: DateTime.now().subtract(const Duration(days: 5)),
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
      assignedBy: 'Dr. Rajesh Kumar',
      assignedTo: 'Prof. Suresh Patel',
      department: 'CSE',
      category: 'Academic',
      progressPercentage: 30,
      tags: ['lab-manual', 'software-engineering'],
      remarks: 'Needs immediate attention. Delayed by 5 days.',
    ),
    TaskModel(
      id: 't005',
      title: 'Research Paper Submission - IEEE Conference',
      description:
          'Submit a research paper on "Federated Learning for Edge Computing in IoT Networks" to the IEEE International Conference on Edge Computing 2025.',
      priority: 'high',
      status: 'pending',
      deadline: DateTime.now().add(const Duration(days: 14)),
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      assignedBy: 'Dr. Rajesh Kumar',
      assignedTo: 'Dr. Meera Krishnan',
      department: 'CSE',
      category: 'Research',
      progressPercentage: 15,
      tags: ['research', 'IEEE', 'publication'],
    ),
    TaskModel(
      id: 't006',
      title: 'Student Mentoring Session Plan',
      description:
          'Create a structured mentoring plan for 4th semester students including career guidance, technical skill enhancement, and soft skills development sessions.',
      priority: 'low',
      status: 'completed',
      deadline: DateTime.now().subtract(const Duration(days: 10)),
      createdAt: DateTime.now().subtract(const Duration(days: 25)),
      assignedBy: 'Dr. Rajesh Kumar',
      assignedTo: 'Prof. Anita Sharma',
      department: 'CSE',
      category: 'Student Affairs',
      progressPercentage: 100,
      tags: ['mentoring', 'students', 'career'],
    ),
    TaskModel(
      id: 't007',
      title: 'NAAC Accreditation Documentation',
      description:
          'Prepare and compile all required documents for the NAAC accreditation process. Includes self-study reports, supporting evidence, and criterion-wise documentation.',
      priority: 'high',
      status: 'in_progress',
      deadline: DateTime.now().add(const Duration(days: 21)),
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      assignedBy: 'Dr. Rajesh Kumar',
      assignedTo: 'Dr. Priya Menon',
      department: 'CSE',
      category: 'Accreditation',
      progressPercentage: 45,
      tags: ['NAAC', 'accreditation', 'documentation'],
    ),
    TaskModel(
      id: 't008',
      title: 'Online Course Development - NPTEL',
      description:
          'Develop and record lecture videos for the NPTEL online course on "Advanced Database Management Systems". Must include 40 lectures, quizzes, and assignments.',
      priority: 'medium',
      status: 'rejected',
      deadline: DateTime.now().add(const Duration(days: 30)),
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      assignedBy: 'Dr. Rajesh Kumar',
      assignedTo: 'Prof. Vikram Singh',
      department: 'CSE',
      category: 'Online Learning',
      progressPercentage: 0,
      tags: ['NPTEL', 'online-course', 'DBMS'],
      remarks: 'Faculty not available. Please reassign.',
    ),
    TaskModel(
      id: 't009',
      title: 'Internal Assessment Test Paper',
      description:
          'Prepare internal assessment test papers for all 5 subjects taught by the faculty. Papers should be as per the university pattern with proper marking scheme.',
      priority: 'high',
      status: 'pending',
      deadline: DateTime.now().add(const Duration(days: 2)),
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      assignedBy: 'Dr. Rajesh Kumar',
      assignedTo: 'Prof. Suresh Patel',
      department: 'CSE',
      category: 'Academic',
      progressPercentage: 10,
      tags: ['IA', 'test-paper', 'assessment'],
    ),
    TaskModel(
      id: 't010',
      title: 'Annual Department Newsletter',
      description:
          'Create the annual department newsletter highlighting achievements, research publications, placement statistics, and upcoming events of the CSE department.',
      priority: 'low',
      status: 'in_progress',
      deadline: DateTime.now().add(const Duration(days: 45)),
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
      assignedBy: 'Dr. Rajesh Kumar',
      assignedTo: 'Dr. Meera Krishnan',
      department: 'CSE',
      category: 'Communication',
      progressPercentage: 55,
      tags: ['newsletter', 'department', 'annual'],
    ),
    TaskModel(
      id: 't011',
      title: 'MOU with Tech Companies',
      description:
          'Draft and finalize Memoranda of Understanding with 3 IT companies for internship and placement opportunities for CSE students.',
      priority: 'medium',
      status: 'pending',
      deadline: DateTime.now().add(const Duration(days: 10)),
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
      assignedBy: 'Dr. Rajesh Kumar',
      assignedTo: 'Prof. Anita Sharma',
      department: 'CSE',
      category: 'Industry Relations',
      progressPercentage: 20,
      tags: ['MOU', 'industry', 'placement'],
    ),
    TaskModel(
      id: 't012',
      title: 'Timetable Preparation - Even Semester',
      description:
          'Prepare the timetable for the upcoming even semester considering faculty workload, lab allocations, and elective subject preferences.',
      priority: 'high',
      status: 'overdue',
      deadline: DateTime.now().subtract(const Duration(days: 3)),
      createdAt: DateTime.now().subtract(const Duration(days: 14)),
      assignedBy: 'Dr. Rajesh Kumar',
      assignedTo: 'Prof. Vikram Singh',
      department: 'CSE',
      category: 'Administration',
      progressPercentage: 70,
      tags: ['timetable', 'semester', 'schedule'],
    ),
  ];

  // Notifications
  static final List<NotificationModel> notifications = [
    NotificationModel(
      id: 'n001',
      title: 'New Task Assigned',
      message: 'You have been assigned a new task: "Prepare Question Bank for Semester Exam"',
      type: 'task_assigned',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: false,
      taskId: 't001',
    ),
    NotificationModel(
      id: 'n002',
      title: 'Deadline Reminder',
      message: '"Internal Assessment Test Paper" is due in 2 days. Please submit on time.',
      type: 'deadline_reminder',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      isRead: false,
      taskId: 't009',
    ),
    NotificationModel(
      id: 'n003',
      title: 'Task Completed',
      message: 'Prof. Anita Sharma has completed "Student Mentoring Session Plan"',
      type: 'task_completed',
      timestamp: DateTime.now().subtract(const Duration(hours: 8)),
      isRead: true,
      taskId: 't006',
    ),
    NotificationModel(
      id: 'n004',
      title: 'Task Rejected',
      message: '"Online Course Development - NPTEL" has been rejected by Prof. Vikram Singh',
      type: 'task_updated',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
      taskId: 't008',
    ),
    NotificationModel(
      id: 'n005',
      title: 'Overdue Alert',
      message: '"Lab Manual Update for Software Engineering" is 5 days overdue!',
      type: 'deadline_reminder',
      timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
      isRead: false,
      taskId: 't004',
    ),
    NotificationModel(
      id: 'n006',
      title: 'New Task Assigned',
      message: 'Dr. Priya Menon has been assigned "NAAC Accreditation Documentation"',
      type: 'task_assigned',
      timestamp: DateTime.now().subtract(const Duration(days: 5)),
      isRead: true,
      taskId: 't007',
    ),
    NotificationModel(
      id: 'n007',
      title: 'Task Updated',
      message: 'Progress on "NAAC Accreditation Documentation" updated to 45%',
      type: 'task_updated',
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      isRead: true,
      taskId: 't007',
    ),
    NotificationModel(
      id: 'n008',
      title: 'Deadline Reminder',
      message: '"Update Course Curriculum for AI/ML" is due in 7 days.',
      type: 'deadline_reminder',
      timestamp: DateTime.now().subtract(const Duration(hours: 12)),
      isRead: false,
      taskId: 't002',
    ),
  ];

  // Statistics
  static Map<String, int> get taskStats {
    final total = tasks.length;
    final pending = tasks.where((t) => t.status == 'pending').length;
    final inProgress = tasks.where((t) => t.status == 'in_progress').length;
    final completed = tasks.where((t) => t.status == 'completed').length;
    final overdue = tasks.where((t) => t.status == 'overdue').length;
    final rejected = tasks.where((t) => t.status == 'rejected').length;
    final highPriority = tasks.where((t) => t.priority == 'high').length;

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

  static int get unreadNotificationCount =>
      notifications.where((n) => !n.isRead).length;

  // Recent Activities
  static List<Map<String, String>> get recentActivities => [
        {
          'title': 'Task Completed',
          'subtitle': 'Prof. Anita Sharma completed Student Mentoring Plan',
          'time': '2 hours ago',
          'icon': 'check_circle',
          'color': 'green',
        },
        {
          'title': 'New Assignment',
          'subtitle': 'Question Bank task assigned to Prof. Anita Sharma',
          'time': '4 hours ago',
          'icon': 'assignment',
          'color': 'blue',
        },
        {
          'title': 'Task Rejected',
          'subtitle': 'Prof. Vikram Singh rejected the NPTEL Course Development',
          'time': '1 day ago',
          'icon': 'cancel',
          'color': 'red',
        },
        {
          'title': 'Progress Updated',
          'subtitle': 'NAAC Documentation updated to 45% completion',
          'time': '2 days ago',
          'icon': 'trending_up',
          'color': 'orange',
        },
        {
          'title': 'Deadline Alert',
          'subtitle': 'Lab Manual Update is 5 days overdue',
          'time': '2 days ago',
          'icon': 'warning',
          'color': 'red',
        },
      ];

  // Monthly task data for Bar Chart
  static List<Map<String, dynamic>> get monthlyTaskData => [
        {'month': 'Sep', 'assigned': 8, 'completed': 6},
        {'month': 'Oct', 'assigned': 12, 'completed': 10},
        {'month': 'Nov', 'assigned': 10, 'completed': 8},
        {'month': 'Dec', 'assigned': 6, 'completed': 4},
        {'month': 'Jan', 'assigned': 14, 'completed': 11},
        {'month': 'Feb', 'assigned': 9, 'completed': 7},
      ];

  // Department performance data
  static List<Map<String, dynamic>> get departmentPerformance => [
        {'name': 'Prof. Anita Sharma', 'score': 92.3, 'tasks': 15},
        {'name': 'Dr. Meera Krishnan', 'score': 97.5, 'tasks': 22},
        {'name': 'Dr. Priya Menon', 'score': 95.0, 'tasks': 20},
        {'name': 'Prof. Vikram Singh', 'score': 78.6, 'tasks': 18},
        {'name': 'Prof. Suresh Patel', 'score': 72.1, 'tasks': 12},
      ];
}
