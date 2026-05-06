import 'package:shared_preferences/shared_preferences.dart';

class QuickAddMemory {
  final List<String> recentTitles;
  final List<String> recentLocations;
  final List<String> recentTeachers;
  final List<String> recentSalaries;
  final int? lastReminder;
  final String? lastRecurrence;

  const QuickAddMemory({
    this.recentTitles = const [],
    this.recentLocations = const [],
    this.recentTeachers = const [],
    this.recentSalaries = const [],
    this.lastReminder,
    this.lastRecurrence,
  });
}

class QuickAddMemoryStore {
  static const _prefix = 'quick_add_memory';

  Future<QuickAddMemory> load(int segment) async {
    final prefs = await SharedPreferences.getInstance();
    final scope = '$_prefix.$segment';
    return QuickAddMemory(
      recentTitles: prefs.getStringList('$scope.titles') ?? const [],
      recentLocations: prefs.getStringList('$scope.locations') ?? const [],
      recentTeachers: prefs.getStringList('$scope.teachers') ?? const [],
      recentSalaries: prefs.getStringList('$scope.salaries') ?? const [],
      lastReminder: prefs.getInt('$scope.reminder'),
      lastRecurrence: prefs.getString('$scope.recurrence'),
    );
  }

  Future<void> save({
    required int segment,
    required String title,
    required String location,
    required String teacher,
    required String salary,
    required int reminder,
    required String recurrence,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final scope = '$_prefix.$segment';
    await prefs.setStringList(
      '$scope.titles',
      _mergeValue(prefs.getStringList('$scope.titles') ?? const [], title),
    );
    await prefs.setStringList(
      '$scope.locations',
      _mergeValue(
        prefs.getStringList('$scope.locations') ?? const [],
        location,
      ),
    );
    await prefs.setStringList(
      '$scope.teachers',
      _mergeValue(prefs.getStringList('$scope.teachers') ?? const [], teacher),
    );
    await prefs.setStringList(
      '$scope.salaries',
      _mergeValue(prefs.getStringList('$scope.salaries') ?? const [], salary),
    );
    await prefs.setInt('$scope.reminder', reminder);
    await prefs.setString('$scope.recurrence', recurrence);
  }

  List<String> _mergeValue(List<String> current, String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return current;
    final merged = [
      trimmed,
      ...current.where(
        (item) => item.trim().toLowerCase() != trimmed.toLowerCase(),
      ),
    ];
    return merged.take(6).toList();
  }
}
