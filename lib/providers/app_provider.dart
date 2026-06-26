import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/task_service.dart';
import '../services/event_service.dart';
import '../services/data_services.dart';

// ─────────────────── AUTH PROVIDER ───────────────────

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _loading = true;
  String? _userName;
  String? _error;

  bool get isLoggedIn => _isLoggedIn;
  bool get loading => _loading;
  String get userName => _userName ?? 'User';
  String? get error => _error;

  AuthProvider() {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    _loading = true;
    notifyListeners();
    _isLoggedIn = await AuthService.instance.isLoggedIn;
    if (_isLoggedIn) {
      final user = await AuthService.instance.currentUser;
      _userName = user['name'];
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _error = null;
    try {
      final user = await AuthService.instance.login(email, password);
      _userName = user['name'] as String?;
      _isLoggedIn = true;
      notifyListeners();
      return true;
    } on Exception catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _error = null;
    try {
      final user = await AuthService.instance.register(name, email, password);
      _userName = user['name'] as String?;
      _isLoggedIn = true;
      notifyListeners();
      return true;
    } on Exception catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await AuthService.instance.logout();
    _isLoggedIn = false;
    _userName = null;
    notifyListeners();
  }
}

// ─────────────────── APP PROVIDER ───────────────────

class AppProvider extends ChangeNotifier {
  // Tasks
  List<Task> _tasks = [];
  bool _tasksLoading = false;

  // Events
  List<ScheduleEvent> _events = [];
  bool _eventsLoading = false;
  String _selectedDate = DateTime.now().toIso8601String().split('T')[0];

  // Mood
  List<MoodEntry> _moodHistory = [];

  // Stress
  List<StressEntry> _stressHistory = [];

  // Wearable
  WearableData? _wearable;

  // Dashboard
  Map<String, dynamic>? _dashboardData;

  // Insight
  Map<String, dynamic>? _insightData;

  // Error
  String? _error;

  // ── Getters ──
  List<Task> get tasks => _tasks;
  bool get tasksLoading => _tasksLoading;
  List<ScheduleEvent> get events => _events;
  bool get eventsLoading => _eventsLoading;
  String get selectedDate => _selectedDate;
  List<MoodEntry> get moodHistory => _moodHistory;
  List<StressEntry> get stressHistory => _stressHistory;
  WearableData? get wearable => _wearable;
  Map<String, dynamic>? get dashboardData => _dashboardData;
  Map<String, dynamic>? get insightData => _insightData;
  String? get error => _error;

  // ── Load all data ──
  Future<void> loadAll() async {
    await Future.wait([
      loadTasks(),
      loadEventsForDate(_selectedDate),
      loadMoodHistory(),
      loadStressHistory(),
      loadWearable(),
      loadDashboard(),
    ]);
  }

  // ── TASKS ──
  Future<void> loadTasks() async {
    _tasksLoading = true;
    notifyListeners();
    try {
      _tasks = await TaskService.instance.getTasks();
      _error = null;
    } on Exception catch (e) {
      _error = e.toString();
    }
    _tasksLoading = false;
    notifyListeners();
  }

  Future<void> createTask({
    required String title,
    required String mataKuliah,
    required DateTime deadline,
    required TaskDifficulty difficulty,
  }) async {
    final task = await TaskService.instance.createTask(
      title: title,
      mataKuliah: mataKuliah,
      deadline: deadline,
      difficulty: difficulty,
    );
    _tasks.insert(0, task);
    notifyListeners();
  }

  Future<void> updateTaskStatus(String id, TaskStatus status) async {
    final updated = await TaskService.instance.updateStatus(id, status);
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx != -1) {
      _tasks[idx] = updated;
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    await TaskService.instance.deleteTask(id);
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  // ── EVENTS ──
  Future<void> loadEventsForDate(String date) async {
    _selectedDate = date;
    _eventsLoading = true;
    notifyListeners();
    try {
      _events = await EventService.instance.getEvents(date: date);
    } on Exception catch (e) {
      _error = e.toString();
    }
    _eventsLoading = false;
    notifyListeners();
  }

  Future<void> createEvent({
    required String title,
    required String date,
    required int startHour,
    required int startMinute,
    required int endHour,
    required int endMinute,
    required EventType type,
    String? location,
  }) async {
    final event = await EventService.instance.createEvent(
      title: title,
      date: date,
      startHour: startHour,
      startMinute: startMinute,
      endHour: endHour,
      endMinute: endMinute,
      type: type,
      location: location,
    );
    _events.add(event);
    _events.sort((a, b) => a.startTime.hour.compareTo(b.startTime.hour));
    notifyListeners();
  }

  Future<void> deleteEvent(String id) async {
    await EventService.instance.deleteEvent(id);
    _events.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // ── MOOD ──
  Future<void> loadMoodHistory() async {
    try {
      _moodHistory = await MoodService.instance.getMoodHistory();
    } on Exception catch (_) {}
    notifyListeners();
  }

  Future<void> saveMood(MoodType mood, {String? note}) async {
    await MoodService.instance.saveMood(mood, note: note);
    await loadMoodHistory();
  }

  // ── STRESS ──
  Future<void> loadStressHistory() async {
    try {
      _stressHistory = await StressService.instance.getStressHistory();
    } on Exception catch (_) {}
    notifyListeners();
  }

  // ── WEARABLE ──
  Future<void> loadWearable() async {
    try {
      _wearable = await WearableService.instance.getLatest();
    } on Exception catch (_) {}
    notifyListeners();
  }

  // ── DASHBOARD ──
  Future<void> loadDashboard() async {
    try {
      _dashboardData = await DashboardService.instance.getDashboard();
    } on Exception catch (e) {
      _error = e.toString();
    }
    notifyListeners();
  }

  // ── INSIGHT ──
  Future<void> loadInsight() async {
    try {
      _insightData = await DashboardService.instance.getInsight();
    } on Exception catch (e) {
      _error = e.toString();
    }
    notifyListeners();
  }
}
