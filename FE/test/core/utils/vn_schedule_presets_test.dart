import 'package:demo/core/utils/vn_schedule_presets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('VnSchedulePresets', () {
    test('includes common Vietnam study blocks', () {
      final study = VnSchedulePresets.forSegment(0);

      expect(study.any((item) => item.label == 'Tiết 1-4'), isTrue);
      expect(study.any((item) => item.label == 'Tiết 1-5'), isTrue);
      expect(study.any((item) => item.label == 'Buổi sáng'), isTrue);
      expect(study.any((item) => item.label == 'Buổi chiều'), isTrue);
    });

    test('maps study block times correctly', () {
      final tiet14 = VnSchedulePresets.forSegment(0).firstWhere(
        (item) => item.label == 'Tiết 1-4',
      );
      final tiet15 = VnSchedulePresets.forSegment(0).firstWhere(
        (item) => item.label == 'Tiết 1-5',
      );

      expect(tiet14.startHour, 7);
      expect(tiet14.startMinute, 0);
      expect(tiet14.endHour, 10);
      expect(tiet14.endMinute, 15);
      expect(tiet15.endHour, 11);
      expect(tiet15.endMinute, 10);
    });
  });
}
