class SmartSchedulePreset {
  const SmartSchedulePreset({
    required this.label,
    required this.title,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    required this.reminder,
    required this.recurrence,
    this.eventType,
  });

  final String label;
  final String title;
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final int reminder;
  final String recurrence;
  final String? eventType;
}

class SmartPresetRecommendation {
  const SmartPresetRecommendation({required this.preset, required this.reason});

  final SmartSchedulePreset preset;
  final String reason;
}

final class VnSchedulePresets {
  const VnSchedulePresets._();

  static const List<SmartSchedulePreset> study = [
    SmartSchedulePreset(
      label: 'Tiết 1-3',
      title: 'Môn học',
      startHour: 7,
      startMinute: 0,
      endHour: 9,
      endMinute: 25,
      reminder: 15,
      recurrence: 'WEEKLY',
    ),
    SmartSchedulePreset(
      label: 'Tiết 1-4',
      title: 'Môn học',
      startHour: 7,
      startMinute: 0,
      endHour: 10,
      endMinute: 15,
      reminder: 15,
      recurrence: 'WEEKLY',
    ),
    SmartSchedulePreset(
      label: 'Tiết 1-5',
      title: 'Môn học',
      startHour: 7,
      startMinute: 0,
      endHour: 11,
      endMinute: 10,
      reminder: 15,
      recurrence: 'WEEKLY',
    ),
    SmartSchedulePreset(
      label: 'Buổi sáng',
      title: 'Lịch học buổi sáng',
      startHour: 7,
      startMinute: 0,
      endHour: 11,
      endMinute: 10,
      reminder: 15,
      recurrence: 'WEEKLY',
    ),
    SmartSchedulePreset(
      label: 'Buổi chiều',
      title: 'Lịch học buổi chiều',
      startHour: 12,
      startMinute: 30,
      endHour: 16,
      endMinute: 35,
      reminder: 15,
      recurrence: 'WEEKLY',
    ),
    SmartSchedulePreset(
      label: 'Buổi tối',
      title: 'Lịch học buổi tối',
      startHour: 18,
      startMinute: 0,
      endHour: 20,
      endMinute: 25,
      reminder: 30,
      recurrence: 'WEEKLY',
    ),
  ];

  static const List<SmartSchedulePreset> work = [
    SmartSchedulePreset(
      label: 'Ca sáng',
      title: 'Ca làm buổi sáng',
      startHour: 7,
      startMinute: 30,
      endHour: 11,
      endMinute: 30,
      reminder: 15,
      recurrence: 'WEEKLY',
    ),
    SmartSchedulePreset(
      label: 'Ca chiều',
      title: 'Ca làm buổi chiều',
      startHour: 13,
      startMinute: 0,
      endHour: 17,
      endMinute: 0,
      reminder: 15,
      recurrence: 'WEEKLY',
    ),
    SmartSchedulePreset(
      label: 'Ca tối',
      title: 'Ca làm buổi tối',
      startHour: 18,
      startMinute: 0,
      endHour: 22,
      endMinute: 0,
      reminder: 30,
      recurrence: 'WEEKLY',
    ),
    SmartSchedulePreset(
      label: 'Nguyên ngày',
      title: 'Ca làm nguyên ngày',
      startHour: 8,
      startMinute: 0,
      endHour: 17,
      endMinute: 0,
      reminder: 30,
      recurrence: 'WEEKLY',
    ),
  ];

  static const List<SmartSchedulePreset> personal = [
    SmartSchedulePreset(
      label: 'Tập trung sáng',
      title: 'Phiên tập trung',
      startHour: 8,
      startMinute: 0,
      endHour: 10,
      endMinute: 0,
      reminder: 0,
      recurrence: 'NONE',
    ),
    SmartSchedulePreset(
      label: 'Việc chiều',
      title: 'Công việc cá nhân',
      startHour: 14,
      startMinute: 0,
      endHour: 15,
      endMinute: 30,
      reminder: 15,
      recurrence: 'NONE',
    ),
    SmartSchedulePreset(
      label: 'Tự học tối',
      title: 'Tự học buổi tối',
      startHour: 19,
      startMinute: 0,
      endHour: 21,
      endMinute: 0,
      reminder: 15,
      recurrence: 'NONE',
    ),
  ];

  static const List<SmartSchedulePreset> event = [
    SmartSchedulePreset(
      label: 'Thi sáng',
      title: 'Lịch thi',
      startHour: 7,
      startMinute: 0,
      endHour: 9,
      endMinute: 30,
      reminder: 1440,
      recurrence: 'NONE',
      eventType: 'exam',
    ),
    SmartSchedulePreset(
      label: 'Thi chiều',
      title: 'Lịch thi',
      startHour: 13,
      startMinute: 0,
      endHour: 15,
      endMinute: 30,
      reminder: 1440,
      recurrence: 'NONE',
      eventType: 'exam',
    ),
    SmartSchedulePreset(
      label: 'Deadline tối',
      title: 'Deadline cần xử lý',
      startHour: 21,
      startMinute: 0,
      endHour: 23,
      endMinute: 0,
      reminder: 60,
      recurrence: 'NONE',
      eventType: 'deadline',
    ),
    SmartSchedulePreset(
      label: 'Sinh hoạt lớp',
      title: 'Sinh hoạt lớp',
      startHour: 9,
      startMinute: 0,
      endHour: 10,
      endMinute: 30,
      reminder: 30,
      recurrence: 'NONE',
      eventType: 'other',
    ),
  ];

  static List<SmartSchedulePreset> forSegment(int segment) {
    return switch (segment) {
      0 => study,
      1 => work,
      2 => personal,
      3 => event,
      _ => personal,
    };
  }

  static List<SmartSchedulePreset> forCategory(int categoryId) {
    return switch (categoryId) {
      1 => study,
      2 => work,
      3 => personal,
      _ => personal,
    };
  }

  static List<SmartSchedulePreset> forCategoryType(String? type) {
    return switch (type) {
      'study' => study,
      'work' => work,
      _ => personal,
    };
  }

  static SmartPresetRecommendation recommend({
    required int segment,
    required DateTime date,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final hour = current.hour;
    final isWeekend = date.weekday >= DateTime.saturday;

    switch (segment) {
      case 0:
        if (hour < 12 && !isWeekend) {
          return const SmartPresetRecommendation(
            preset: SmartSchedulePreset(
              label: 'Tiết 1-5',
              title: 'Môn học',
              startHour: 7,
              startMinute: 0,
              endHour: 11,
              endMinute: 10,
              reminder: 15,
              recurrence: 'WEEKLY',
            ),
            reason: 'Ngày học trong tuần thường bắt đầu theo ca sáng dài.',
          );
        }
        if (hour < 17) {
          return const SmartPresetRecommendation(
            preset: SmartSchedulePreset(
              label: 'Buổi chiều',
              title: 'Lịch học buổi chiều',
              startHour: 12,
              startMinute: 30,
              endHour: 16,
              endMinute: 35,
              reminder: 15,
              recurrence: 'WEEKLY',
            ),
            reason:
                'Khung chiều phù hợp lịch học phổ biến của sinh viên Việt Nam.',
          );
        }
        return const SmartPresetRecommendation(
          preset: SmartSchedulePreset(
            label: 'Buổi tối',
            title: 'Lịch học buổi tối',
            startHour: 18,
            startMinute: 0,
            endHour: 20,
            endMinute: 25,
            reminder: 30,
            recurrence: 'WEEKLY',
          ),
          reason: 'Buổi tối phù hợp học thêm, học bù hoặc tự học có lớp.',
        );
      case 1:
        if (isWeekend && hour < 12) {
          return const SmartPresetRecommendation(
            preset: SmartSchedulePreset(
              label: 'Nguyên ngày',
              title: 'Ca làm nguyên ngày',
              startHour: 8,
              startMinute: 0,
              endHour: 17,
              endMinute: 0,
              reminder: 30,
              recurrence: 'WEEKLY',
            ),
            reason: 'Cuối tuần thường phù hợp ca dài hoặc làm trọn ngày.',
          );
        }
        if (hour < 12) {
          return const SmartPresetRecommendation(
            preset: SmartSchedulePreset(
              label: 'Ca sáng',
              title: 'Ca làm buổi sáng',
              startHour: 7,
              startMinute: 30,
              endHour: 11,
              endMinute: 30,
              reminder: 15,
              recurrence: 'WEEKLY',
            ),
            reason: 'Ca sáng là khung part-time phổ biến và dễ lặp hàng tuần.',
          );
        }
        if (hour < 18) {
          return const SmartPresetRecommendation(
            preset: SmartSchedulePreset(
              label: 'Ca chiều',
              title: 'Ca làm buổi chiều',
              startHour: 13,
              startMinute: 0,
              endHour: 17,
              endMinute: 0,
              reminder: 15,
              recurrence: 'WEEKLY',
            ),
            reason: 'Khung chiều phù hợp việc làm thêm sau giờ học.',
          );
        }
        return const SmartPresetRecommendation(
          preset: SmartSchedulePreset(
            label: 'Ca tối',
            title: 'Ca làm buổi tối',
            startHour: 18,
            startMinute: 0,
            endHour: 22,
            endMinute: 0,
            reminder: 30,
            recurrence: 'WEEKLY',
          ),
          reason: 'Ca tối phù hợp lịch bán thời gian sau giờ học chính.',
        );
      case 2:
        if (hour < 12) {
          return const SmartPresetRecommendation(
            preset: SmartSchedulePreset(
              label: 'Tập trung sáng',
              title: 'Phiên tập trung',
              startHour: 8,
              startMinute: 0,
              endHour: 10,
              endMinute: 0,
              reminder: 0,
              recurrence: 'NONE',
            ),
            reason: 'Buổi sáng phù hợp việc cần tập trung và học sâu.',
          );
        }
        if (hour < 18) {
          return const SmartPresetRecommendation(
            preset: SmartSchedulePreset(
              label: 'Việc chiều',
              title: 'Công việc cá nhân',
              startHour: 14,
              startMinute: 0,
              endHour: 15,
              endMinute: 30,
              reminder: 15,
              recurrence: 'NONE',
            ),
            reason: 'Buổi chiều hợp cho việc cá nhân ngắn và errands.',
          );
        }
        return const SmartPresetRecommendation(
          preset: SmartSchedulePreset(
            label: 'Tự học tối',
            title: 'Tự học buổi tối',
            startHour: 19,
            startMinute: 0,
            endHour: 21,
            endMinute: 0,
            reminder: 15,
            recurrence: 'NONE',
          ),
          reason:
              'Buổi tối là khung quen thuộc để tự học hoặc hoàn tất việc riêng.',
        );
      case 3:
        if (hour < 12) {
          return const SmartPresetRecommendation(
            preset: SmartSchedulePreset(
              label: 'Thi sáng',
              title: 'Lịch thi',
              startHour: 7,
              startMinute: 0,
              endHour: 9,
              endMinute: 30,
              reminder: 1440,
              recurrence: 'NONE',
              eventType: 'exam',
            ),
            reason:
                'Lịch thi ở Việt Nam thường rơi vào ca sáng hoặc đầu giờ chiều.',
          );
        }
        if (hour < 18) {
          return const SmartPresetRecommendation(
            preset: SmartSchedulePreset(
              label: 'Thi chiều',
              title: 'Lịch thi',
              startHour: 13,
              startMinute: 0,
              endHour: 15,
              endMinute: 30,
              reminder: 1440,
              recurrence: 'NONE',
              eventType: 'exam',
            ),
            reason:
                'Khung chiều phù hợp lịch thi, họp lớp hoặc sinh hoạt khoa.',
          );
        }
        return const SmartPresetRecommendation(
          preset: SmartSchedulePreset(
            label: 'Deadline tối',
            title: 'Deadline cần xử lý',
            startHour: 21,
            startMinute: 0,
            endHour: 23,
            endMinute: 0,
            reminder: 60,
            recurrence: 'NONE',
            eventType: 'deadline',
          ),
          reason: 'Buổi tối phù hợp theo dõi deadline và mốc nộp bài.',
        );
      default:
        return const SmartPresetRecommendation(
          preset: SmartSchedulePreset(
            label: 'Tập trung sáng',
            title: 'Phiên tập trung',
            startHour: 8,
            startMinute: 0,
            endHour: 10,
            endMinute: 0,
            reminder: 0,
            recurrence: 'NONE',
          ),
          reason: 'Preset mặc định.',
        );
    }
  }

  static List<SmartSchedulePreset> prioritized({
    required int segment,
    required DateTime date,
    DateTime? now,
  }) {
    final recommendation = recommend(segment: segment, date: date, now: now);
    final presets = [...forSegment(segment)];
    presets.sort((a, b) {
      if (a.label == recommendation.preset.label) return -1;
      if (b.label == recommendation.preset.label) return 1;
      return 0;
    });
    return presets;
  }
}
