import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/activity.dart';
import '../models/category.dart';

/// Central store — use with Provider or InheritedWidget.
/// All mutations go through here so the UI stays in sync.
class AppStore extends ChangeNotifier {
  List<Activity>    _activities  = [];
  List<AppCategory> _categories  = [];
  bool              _loaded      = false;

  List<Activity>    get activities  => List.unmodifiable(_activities);
  List<AppCategory> get categories  => List.unmodifiable(_categories);
  List<Activity>    get active      => _activities.where((a) => a.isActive).toList();
  bool              get loaded      => _loaded;

  AppCategory categoryFor(String id) =>
      _categories.firstWhere((c) => c.id == id,
          orElse: () => AppCategory(id: id, label: id, emoji: '❓', colorValue: 0xFF9D90FF));

  // ─── Init ─────────────────────────────────────────────────────────────────

  void init(List<Activity> activities, List<AppCategory> categories) {
    _activities = activities;
    _categories = categories;
    _loaded = true;
    notifyListeners();
  }

  // ─── Activities ───────────────────────────────────────────────────────────

  void toggleCompletion(String id, DateTime date) {
    final a = _find(id);
    if (a == null) return;
    a.toggleCompletion(date);
    notifyListeners();
    _persist();
  }

  void upsertActivity(Activity activity) {
    final idx = _activities.indexWhere((a) => a.id == activity.id);
    if (idx >= 0) _activities[idx] = activity;
    else _activities.add(activity);
    notifyListeners();
    _persist();
  }

  void deleteActivity(String id) {
    _activities.removeWhere((a) => a.id == id);
    notifyListeners();
    _persist();
  }

  void setActivityActive(String id, bool active) {
    final a = _find(id);
    if (a == null) return;
    final idx = _activities.indexOf(a);
    _activities[idx] = a.copyWith(isActive: active);
    notifyListeners();
    _persist();
  }

  Activity? findActivity(String id) => _find(id);

  Activity? _find(String id) {
    try { return _activities.firstWhere((a) => a.id == id); }
    catch (_) { return null; }
  }

  // ─── Categories ───────────────────────────────────────────────────────────

  void upsertCategory(AppCategory cat) {
    final idx = _categories.indexWhere((c) => c.id == cat.id);
    if (idx >= 0) _categories[idx] = cat;
    else _categories.add(cat);
    notifyListeners();
    _persist();
  }

  void deleteCategory(String id) {
    _categories.removeWhere((c) => c.id == id);
    // Re-assign orphaned activities to 'pessoal'
    for (int i = 0; i < _activities.length; i++) {
      if (_activities[i].categoryId == id) {
        _activities[i] = _activities[i].copyWith(categoryId: 'pessoal');
      }
    }
    notifyListeners();
    _persist();
  }

  // ─── Backup / Restore ─────────────────────────────────────────────────────

  /// Returns full JSON string for export
  String exportJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'version': 2,
      'exportedAt': DateTime.now().toIso8601String(),
      'categories': _categories.map((c) => c.toJson()).toList(),
      'activities': _activities.map((a) => a.toJson()).toList(),
    });
  }

  /// Imports from JSON string. Returns error message or null on success.
  String? importJson(String raw) {
    try {
      final Map<String, dynamic> data = jsonDecode(raw) as Map<String, dynamic>;
      final version = data['version'] as int? ?? 1;

      List<AppCategory> cats;
      if (version >= 2 && data.containsKey('categories')) {
        cats = (data['categories'] as List)
            .map((j) => AppCategory.fromJson(j as Map<String, dynamic>))
            .toList();
      } else {
        cats = AppCategory.defaults;
      }

      final acts = (data['activities'] as List)
          .map((j) => Activity.fromJson(j as Map<String, dynamic>))
          .toList();

      _categories = cats;
      _activities = acts;
      notifyListeners();
      _persist();
      return null;
    } catch (e) {
      return 'Erro ao importar: $e';
    }
  }

  /// Merges imported data without replacing existing completions
  String? mergeJson(String raw) {
    try {
      final Map<String, dynamic> data = jsonDecode(raw) as Map<String, dynamic>;
      final incoming = (data['activities'] as List)
          .map((j) => Activity.fromJson(j as Map<String, dynamic>))
          .toList();

      for (final inc in incoming) {
        final existing = _find(inc.id);
        if (existing != null) {
          // Merge completions
          final merged = Map<String, bool>.from(existing.completions)
            ..addAll(inc.completions);
          final idx = _activities.indexOf(existing);
          _activities[idx] = inc.copyWith(completions: merged);
        } else {
          _activities.add(inc);
        }
      }
      notifyListeners();
      _persist();
      return null;
    } catch (e) {
      return 'Erro ao mesclar: $e';
    }
  }

  void resetToDefaults() {
    _activities = Activity.samples;
    _categories = AppCategory.defaults;
    notifyListeners();
    _persist();
  }

  // ─── Persistence hook ─────────────────────────────────────────────────────
  // Override this via subclass or inject a save callback.

  VoidCallback? onPersist;
  void _persist() => onPersist?.call();
}
