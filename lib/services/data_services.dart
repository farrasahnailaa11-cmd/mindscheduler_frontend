import '../models/models.dart';
import 'api_service.dart';

class MoodService {
  MoodService._();
  static final MoodService instance = MoodService._();
  final _api = ApiService.instance;

  Future<List<MoodEntry>> getMoodHistory({int days = 7}) async {
    final res = await _api.get('/mood?days=$days');
    return (res['data'] as List).map((e) => MoodEntry.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<MoodEntry> saveMood(MoodType moodType, {String? note}) async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    final res = await _api.post('/mood', {
      'date': today,
      'mood_type': moodTypeToString(moodType),
      if (note != null && note.isNotEmpty) 'note': note,
    });
    return MoodEntry.fromJson(res['data'] as Map<String, dynamic>);
  }
}

class StressService {
  StressService._();
  static final StressService instance = StressService._();
  final _api = ApiService.instance;

  Future<List<StressEntry>> getStressHistory({int days = 7}) async {
    final res = await _api.get('/stress?days=$days');
    return (res['data'] as List).map((e) => StressEntry.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<StressEntry> saveStress(double stressValue, double productivityValue) async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    final res = await _api.post('/stress', {
      'date': today,
      'stress_value': stressValue,
      'productivity_value': productivityValue,
    });
    return StressEntry.fromJson(res['data'] as Map<String, dynamic>);
  }
}

class WearableService {
  WearableService._();
  static final WearableService instance = WearableService._();
  final _api = ApiService.instance;

  Future<WearableData?> getLatest() async {
    final res = await _api.get('/wearable/latest');
    final data = res['data'];
    if (data == null) return null;
    return WearableData.fromJson(data as Map<String, dynamic>);
  }
}

class DashboardService {
  DashboardService._();
  static final DashboardService instance = DashboardService._();
  final _api = ApiService.instance;

  Future<Map<String, dynamic>> getDashboard() async {
    final res = await _api.get('/dashboard');
    return res['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getInsight() async {
    final res = await _api.get('/insight');
    return res['data'] as Map<String, dynamic>;
  }
}
