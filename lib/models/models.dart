import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ─────────────────── ENUMS ───────────────────

enum TaskDifficulty { easy, medium, hard }
enum TaskStatus { belum, onProgress, selesai }
enum MoodType { veryGood, good, neutral, bad, veryBad }
enum EventType { kuliah, istirahat, tugas, olahraga, hiburan }

// ─────────────────── PARSE HELPERS ───────────────────

TaskDifficulty difficultyFromString(String s) {
  switch (s) {
    case 'easy':   return TaskDifficulty.easy;
    case 'hard':   return TaskDifficulty.hard;
    default:       return TaskDifficulty.medium;
  }
}

TaskStatus statusFromString(String s) {
  switch (s) {
    case 'onProgress': return TaskStatus.onProgress;
    case 'selesai':    return TaskStatus.selesai;
    default:           return TaskStatus.belum;
  }
}

EventType eventTypeFromString(String s) {
  switch (s) {
    case 'kuliah':    return EventType.kuliah;
    case 'istirahat': return EventType.istirahat;
    case 'tugas':     return EventType.tugas;
    case 'olahraga':  return EventType.olahraga;
    default:          return EventType.hiburan;
  }
}

MoodType moodTypeFromString(String s) {
  switch (s) {
    case 'veryGood': return MoodType.veryGood;
    case 'good':     return MoodType.good;
    case 'bad':      return MoodType.bad;
    case 'veryBad':  return MoodType.veryBad;
    default:         return MoodType.neutral;
  }
}

String difficultyToString(TaskDifficulty d) {
  switch (d) {
    case TaskDifficulty.easy:   return 'easy';
    case TaskDifficulty.medium: return 'medium';
    case TaskDifficulty.hard:   return 'hard';
  }
}

String statusToString(TaskStatus s) {
  switch (s) {
    case TaskStatus.belum:      return 'belum';
    case TaskStatus.onProgress: return 'onProgress';
    case TaskStatus.selesai:    return 'selesai';
  }
}

String eventTypeToString(EventType t) {
  switch (t) {
    case EventType.kuliah:    return 'kuliah';
    case EventType.istirahat: return 'istirahat';
    case EventType.tugas:     return 'tugas';
    case EventType.olahraga:  return 'olahraga';
    case EventType.hiburan:   return 'hiburan';
  }
}

String moodTypeToString(MoodType m) {
  switch (m) {
    case MoodType.veryGood: return 'veryGood';
    case MoodType.good:     return 'good';
    case MoodType.neutral:  return 'neutral';
    case MoodType.bad:      return 'bad';
    case MoodType.veryBad:  return 'veryBad';
  }
}

// ─────────────────── MODELS ───────────────────

class Task {
  final String id;
  final String title;
  final String mataKuliah;
  final DateTime deadline;
  final TaskDifficulty difficulty;
  final TaskStatus status;

  const Task({
    required this.id,
    required this.title,
    required this.mataKuliah,
    required this.deadline,
    required this.difficulty,
    required this.status,
  });

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        title: json['title'] as String,
        mataKuliah: json['mata_kuliah'] as String,
        deadline: DateTime.parse(json['deadline'] as String),
        difficulty: difficultyFromString(json['difficulty'] as String),
        status: statusFromString(json['status'] as String),
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'mata_kuliah': mataKuliah,
        'deadline': deadline.toIso8601String(),
        'difficulty': difficultyToString(difficulty),
        'status': statusToString(status),
      };

  Task copyWith({TaskStatus? status}) => Task(
        id: id,
        title: title,
        mataKuliah: mataKuliah,
        deadline: deadline,
        difficulty: difficulty,
        status: status ?? this.status,
      );
}

class ScheduleEvent {
  final String id;
  final String title;
  final String date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final EventType type;
  final String? location;

  const ScheduleEvent({
    required this.id,
    required this.title,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.type,
    this.location,
  });

  factory ScheduleEvent.fromJson(Map<String, dynamic> json) => ScheduleEvent(
        id: json['id'] as String,
        title: json['title'] as String,
        date: json['date'] as String,
        startTime: TimeOfDay(
          hour: json['start_hour'] as int,
          minute: json['start_minute'] as int,
        ),
        endTime: TimeOfDay(
          hour: json['end_hour'] as int,
          minute: json['end_minute'] as int,
        ),
        type: eventTypeFromString(json['type'] as String),
        location: json['location'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'date': date,
        'start_hour': startTime.hour,
        'start_minute': startTime.minute,
        'end_hour': endTime.hour,
        'end_minute': endTime.minute,
        'type': eventTypeToString(type),
        'location': location,
      };

  int get durationMinutes {
    final startMins = startTime.hour * 60 + startTime.minute;
    final endMins = endTime.hour * 60 + endTime.minute;
    return endMins - startMins;
  }

  String get timeRange {
    String fmt(TimeOfDay t) =>
        '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';
    return '${fmt(startTime)} - ${fmt(endTime)} • $durationMinutes menit';
  }
}

class MoodEntry {
  final String id;
  final String date;
  final MoodType moodType;
  final String? emoji;
  final String? note;

  const MoodEntry({
    required this.id,
    required this.date,
    required this.moodType,
    this.emoji,
    this.note,
  });

  factory MoodEntry.fromJson(Map<String, dynamic> json) => MoodEntry(
        id: json['id'] as String,
        date: json['date'] as String,
        moodType: moodTypeFromString(json['mood_type'] as String),
        emoji: json['emoji'] as String?,
        note: json['note'] as String?,
      );

  String get displayEmoji {
    const map = {
      MoodType.veryGood: '😄',
      MoodType.good: '😊',
      MoodType.neutral: '😐',
      MoodType.bad: '😕',
      MoodType.veryBad: '😢',
    };
    return emoji ?? map[moodType] ?? '😐';
  }
}

class StressEntry {
  final String id;
  final String date;
  final double stressValue;
  final double productivityValue;

  const StressEntry({
    required this.id,
    required this.date,
    required this.stressValue,
    required this.productivityValue,
  });

  factory StressEntry.fromJson(Map<String, dynamic> json) => StressEntry(
        id: json['id'] as String,
        date: json['date'] as String,
        stressValue: (json['stress_value'] as num).toDouble(),
        productivityValue: (json['productivity_value'] as num).toDouble(),
      );
}

class WearableData {
  final String id;
  final String date;
  final int? heartRateBpm;
  final String? sleepQuality;
  final int? steps;

  const WearableData({
    required this.id,
    required this.date,
    this.heartRateBpm,
    this.sleepQuality,
    this.steps,
  });

  factory WearableData.fromJson(Map<String, dynamic> json) => WearableData(
        id: json['id'] as String,
        date: json['date'] as String,
        heartRateBpm: json['heart_rate_bpm'] as int?,
        sleepQuality: json['sleep_quality'] as String?,
        steps: json['steps'] as int?,
      );
}

// ─────────────────── HELPERS ───────────────────

Color difficultyColor(TaskDifficulty d) {
  switch (d) {
    case TaskDifficulty.easy:   return AppColors.success;
    case TaskDifficulty.medium: return AppColors.warning;
    case TaskDifficulty.hard:   return AppColors.danger;
  }
}

Color difficultyBgColor(TaskDifficulty d) {
  switch (d) {
    case TaskDifficulty.easy:   return AppColors.successLight;
    case TaskDifficulty.medium: return AppColors.warningLight;
    case TaskDifficulty.hard:   return AppColors.dangerLight;
  }
}

String difficultyLabel(TaskDifficulty d) {
  switch (d) {
    case TaskDifficulty.easy:   return 'Easy';
    case TaskDifficulty.medium: return 'Medium';
    case TaskDifficulty.hard:   return 'Hard';
  }
}

Color statusColor(TaskStatus s) {
  switch (s) {
    case TaskStatus.belum:      return AppColors.textSecondary;
    case TaskStatus.onProgress: return AppColors.primary;
    case TaskStatus.selesai:    return AppColors.success;
  }
}

Color statusBgColor(TaskStatus s) {
  switch (s) {
    case TaskStatus.belum:      return const Color(0xFFF0F0F5);
    case TaskStatus.onProgress: return AppColors.primaryLight;
    case TaskStatus.selesai:    return AppColors.successLight;
  }
}

String statusLabel(TaskStatus s) {
  switch (s) {
    case TaskStatus.belum:      return 'Belum';
    case TaskStatus.onProgress: return 'On Progress';
    case TaskStatus.selesai:    return 'Selesai';
  }
}

Color eventColor(EventType t) {
  switch (t) {
    case EventType.kuliah:    return AppColors.primary;
    case EventType.istirahat: return AppColors.teal;
    case EventType.tugas:     return AppColors.danger;
    case EventType.olahraga:  return AppColors.success;
    case EventType.hiburan:   return AppColors.warning;
  }
}

Color eventBgColor(EventType t) {
  switch (t) {
    case EventType.kuliah:    return const Color(0xFFEEEDFC);
    case EventType.istirahat: return const Color(0xFFE6FAF7);
    case EventType.tugas:     return const Color(0xFFFFEEEE);
    case EventType.olahraga:  return AppColors.successLight;
    case EventType.hiburan:   return AppColors.warningLight;
  }
}

IconData eventIcon(EventType t) {
  switch (t) {
    case EventType.kuliah:    return Icons.menu_book_rounded;
    case EventType.istirahat: return Icons.coffee_rounded;
    case EventType.tugas:     return Icons.assignment_rounded;
    case EventType.olahraga:  return Icons.fitness_center_rounded;
    case EventType.hiburan:   return Icons.sports_esports_rounded;
  }
}
