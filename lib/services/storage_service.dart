import 'dart:convert';
import '../models/activity.dart';
import '../models/category.dart';
import '../store/app_store.dart';

class StorageService {
  static final Map<String, String> _store = {};
  static bool _seeded = false;

  static ({List<Activity> activities, List<AppCategory> categories}) load() {
    if (!_seeded) {
      _seeded = true;
      if (!_store.containsKey('data_v2')) {
        _store['data_v2'] = jsonEncode({
          'version': 2,
          'categories': AppCategory.defaults.map((c) => c.toJson()).toList(),
          'activities': Activity.samples.map((a) => a.toJson()).toList(),
        });
      }
    }
    try {
      final raw = _store['data_v2'];
      if (raw == null) return (activities: Activity.samples, categories: AppCategory.defaults);
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final cats = data.containsKey('categories')
          ? (data['categories'] as List).map((j) => AppCategory.fromJson(j as Map<String, dynamic>)).toList()
          : AppCategory.defaults;
      final acts = (data['activities'] as List).map((j) => Activity.fromJson(j as Map<String, dynamic>)).toList();
      return (activities: acts, categories: cats);
    } catch (_) {
      return (activities: Activity.samples, categories: AppCategory.defaults);
    }
  }

  static void save(AppStore store) {
    _store['data_v2'] = jsonEncode({
      'version': 2,
      'categories': store.categories.map((c) => c.toJson()).toList(),
      'activities': store.activities.map((a) => a.toJson()).toList(),
    });
  }
}
