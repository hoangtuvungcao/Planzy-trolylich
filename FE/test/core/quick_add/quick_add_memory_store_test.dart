import 'package:demo/core/quick_add/quick_add_memory_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('QuickAddMemoryStore', () {
    late QuickAddMemoryStore store;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      store = QuickAddMemoryStore();
    });

    test('saves and loads recent values for a segment', () async {
      await store.save(
        segment: 0,
        title: 'Co so du lieu',
        location: 'A2.203',
        teacher: 'Thay Nam',
        salary: '',
        reminder: 15,
        recurrence: 'WEEKLY',
      );

      final memory = await store.load(0);

      expect(memory.recentTitles, ['Co so du lieu']);
      expect(memory.recentLocations, ['A2.203']);
      expect(memory.recentTeachers, ['Thay Nam']);
      expect(memory.lastReminder, 15);
      expect(memory.lastRecurrence, 'WEEKLY');
    });

    test('keeps recent values unique and capped', () async {
      for (final value in ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'b']) {
        await store.save(
          segment: 1,
          title: value,
          location: '',
          teacher: '',
          salary: '',
          reminder: 30,
          recurrence: 'NONE',
        );
      }

      final memory = await store.load(1);

      expect(memory.recentTitles.first, 'b');
      expect(memory.recentTitles.length, 6);
      expect(
        memory.recentTitles.where((item) => item.toLowerCase() == 'b'),
        hasLength(1),
      );
    });
  });
}
