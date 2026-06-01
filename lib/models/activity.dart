import 'dart:math';

// ─── Date helpers ─────────────────────────────────────────────────────────────

class DateKey {
  static String of(DateTime d) =>
      '${d.year}-${_p(d.month)}-${_p(d.day)}';
  static String _p(int v) => v.toString().padLeft(2, '0');
  static DateTime parse(String key) {
    final parts = key.split('-');
    return DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
  }
  static DateTime weekStart(DateTime d) =>
      d.subtract(Duration(days: d.weekday - 1));
}

// ─── Activity ─────────────────────────────────────────────────────────────────

class Activity {
  final String id;
  String name;
  String? description;
  String categoryId;
  String icon;
  List<int> weekDays;
  String? timeOfDay;
  int targetMinutes;
  int weeklyGoal;
  bool isActive;
  Map<String, bool> completions;

  Activity({
    required this.id,
    required this.name,
    this.description,
    required this.categoryId,
    required this.icon,
    required this.weekDays,
    this.timeOfDay,
    this.targetMinutes = 30,
    this.weeklyGoal = 3,
    this.isActive = true,
    Map<String, bool>? completions,
  }) : completions = completions ?? {};

  bool isScheduledOn(DateTime date) => weekDays.contains(date.weekday);
  bool isCompletedOn(DateTime date) => completions[DateKey.of(date)] ?? false;
  void toggleCompletion(DateTime date) {
    final k = DateKey.of(date);
    completions[k] = !(completions[k] ?? false);
  }
  void setCompletion(DateTime date, bool val) => completions[DateKey.of(date)] = val;

  ({int scheduled, int completed}) statsForRange(DateTime start, DateTime end) {
    int scheduled = 0, completed = 0;
    for (var d = start; !d.isAfter(end); d = d.add(const Duration(days: 1))) {
      if (isScheduledOn(d)) { scheduled++; if (isCompletedOn(d)) completed++; }
    }
    return (scheduled: scheduled, completed: completed);
  }

  double completionRate(DateTime start, DateTime end) {
    final s = statsForRange(start, end);
    return s.scheduled == 0 ? 0 : s.completed / s.scheduled;
  }

  int get currentStreak {
    final today = DateTime.now(); int streak = 0;
    for (int i = 0; i <= 365; i++) {
      final d = today.subtract(Duration(days: i));
      if (!isScheduledOn(d)) continue;
      if (isCompletedOn(d)) streak++; else break;
    }
    return streak;
  }

  int get longestStreak {
    final today = DateTime.now(); int best = 0, cur = 0;
    for (int i = 90; i >= 0; i--) {
      final d = today.subtract(Duration(days: i));
      if (!isScheduledOn(d)) continue;
      if (isCompletedOn(d)) { cur++; best = max(best, cur); } else cur = 0;
    }
    return best;
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'description': description,
    'categoryId': categoryId, 'icon': icon, 'weekDays': weekDays,
    'timeOfDay': timeOfDay, 'targetMinutes': targetMinutes,
    'weeklyGoal': weeklyGoal, 'isActive': isActive, 'completions': completions,
  };

  factory Activity.fromJson(Map<String, dynamic> j) => Activity(
    id: j['id'] as String, name: j['name'] as String,
    description: j['description'] as String?,
    categoryId: (j['categoryId'] ?? j['category']?.toString() ?? 'pessoal') as String,
    icon: j['icon'] as String,
    weekDays: List<int>.from(j['weekDays'] as List),
    timeOfDay: j['timeOfDay'] as String?,
    targetMinutes: (j['targetMinutes'] as int?) ?? 30,
    weeklyGoal: (j['weeklyGoal'] as int?) ?? 3,
    isActive: (j['isActive'] as bool?) ?? true,
    completions: Map<String, bool>.from(j['completions'] as Map? ?? {}),
  );

  Activity copyWith({
    String? name, String? description, String? categoryId, String? icon,
    List<int>? weekDays, String? timeOfDay, int? targetMinutes,
    int? weeklyGoal, bool? isActive, Map<String, bool>? completions,
  }) => Activity(
    id: id, name: name ?? this.name, description: description ?? this.description,
    categoryId: categoryId ?? this.categoryId, icon: icon ?? this.icon,
    weekDays: weekDays ?? List.from(this.weekDays), timeOfDay: timeOfDay ?? this.timeOfDay,
    targetMinutes: targetMinutes ?? this.targetMinutes, weeklyGoal: weeklyGoal ?? this.weeklyGoal,
    isActive: isActive ?? this.isActive, completions: completions ?? Map.from(this.completions),
  );

  static List<Activity> get samples {
    final rng = Random(42); final today = DateTime.now();
    final list = [
      Activity(id:'a1', name:'Correr',     categoryId:'saude',  icon:'🏃', weekDays:[1,3,5], timeOfDay:'07:00', targetMinutes:30, weeklyGoal:3),
      Activity(id:'a2', name:'Meditar',    categoryId:'saude',  icon:'🧘', weekDays:[1,2,3,4,5], timeOfDay:'06:30', targetMinutes:15, weeklyGoal:5),
      Activity(id:'a3', name:'Ler',        categoryId:'estudo', icon:'📖', weekDays:[1,2,3,4,5,6,7], timeOfDay:'21:00', targetMinutes:30, weeklyGoal:7),
      Activity(id:'a4', name:'Estudar',    categoryId:'estudo', icon:'💻', weekDays:[1,2,3,4,5], timeOfDay:'19:00', targetMinutes:60, weeklyGoal:4),
      Activity(id:'a5', name:'Beber água', categoryId:'saude',  icon:'💧', weekDays:[1,2,3,4,5,6,7], targetMinutes:1, weeklyGoal:7),
      Activity(id:'a6', name:'Piano',      categoryId:'lazer',  icon:'🎹', weekDays:[2,4,6], timeOfDay:'18:00', targetMinutes:45, weeklyGoal:3),
    ];
    for (final a in list) {
      for (int i = 1; i <= 56; i++) {
        final d = today.subtract(Duration(days: i));
        if (a.isScheduledOn(d) && rng.nextDouble() < 0.72) a.setCompletion(d, true);
      }
    }
    return list;
  }
}
