import '../models/models.dart';
import 'api_service.dart';

class TaskService {
  TaskService._();
  static final TaskService instance = TaskService._();
  final _api = ApiService.instance;

  Future<List<Task>> getTasks({String? status, String? difficulty}) async {
    final query = [
      if (status != null) 'status=$status',
      if (difficulty != null) 'difficulty=$difficulty',
    ].join('&');
    final path = query.isEmpty ? '/tasks' : '/tasks?$query';
    final res = await _api.get(path);
    return (res['data'] as List).map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Task> createTask({
    required String title,
    required String mataKuliah,
    required DateTime deadline,
    required TaskDifficulty difficulty,
    TaskStatus status = TaskStatus.belum,
  }) async {
    final res = await _api.post('/tasks', {
      'title': title,
      'mata_kuliah': mataKuliah,
      'deadline': deadline.toIso8601String(),
      'difficulty': difficultyToString(difficulty),
      'status': statusToString(status),
    });
    return Task.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<Task> updateStatus(String id, TaskStatus status) async {
    final res = await _api.put('/tasks/$id', {'status': statusToString(status)});
    return Task.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<void> deleteTask(String id) async {
    await _api.delete('/tasks/$id');
  }

  Future<Map<String, dynamic>> getStats() async {
    final res = await _api.get('/tasks/stats');
    return res['data'] as Map<String, dynamic>;
  }
}
