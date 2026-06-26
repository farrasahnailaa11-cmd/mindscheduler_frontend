import '../models/models.dart';
import 'api_service.dart';

class EventService {
  EventService._();
  static final EventService instance = EventService._();
  final _api = ApiService.instance;

  Future<List<ScheduleEvent>> getEvents({String? date}) async {
    final path = date != null ? '/events?date=$date' : '/events';
    final res = await _api.get(path);
    return (res['data'] as List).map((e) => ScheduleEvent.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ScheduleEvent> createEvent({
    required String title,
    required String date,
    required int startHour,
    required int startMinute,
    required int endHour,
    required int endMinute,
    required EventType type,
    String? location,
  }) async {
    final res = await _api.post('/events', {
      'title': title,
      'date': date,
      'start_hour': startHour,
      'start_minute': startMinute,
      'end_hour': endHour,
      'end_minute': endMinute,
      'type': eventTypeToString(type),
      if (location != null && location.isNotEmpty) 'location': location,
    });
    return ScheduleEvent.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<void> deleteEvent(String id) async {
    await _api.delete('/events/$id');
  }
}
