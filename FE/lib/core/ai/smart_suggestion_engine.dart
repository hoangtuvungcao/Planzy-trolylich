import '../../domain/entities/event.dart';
import '../../domain/entities/fixed_schedule.dart';

class SmartSuggestion {
  final String title;
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final int categoryId;
  final String eventType;
  final int reminderMinutes;
  final String recurrence;
  final double confidence;
  final String reason;
  final List<String> factors;

  const SmartSuggestion({
    required this.title,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    required this.categoryId,
    required this.eventType,
    required this.reminderMinutes,
    required this.recurrence,
    required this.confidence,
    required this.reason,
    required this.factors,
  });
}

class PatternAnalysis {
  final Map<int, int> hourlyDistribution;
  final Map<int, int> dailyDistribution;
  final Map<String, int> typeDistribution;
  final Map<int, List<int>> categoryTimePreferences;
  final double averageDuration;
  final int mostActiveHour;
  final int mostActiveDay;

  const PatternAnalysis({
    required this.hourlyDistribution,
    required this.dailyDistribution,
    required this.typeDistribution,
    required this.categoryTimePreferences,
    required this.averageDuration,
    required this.mostActiveHour,
    required this.mostActiveDay,
  });
}

class SmartSuggestionEngine {
  List<FixedSchedule> _scheduleHistory = [];
  List<EventEntity> _eventHistory = [];

  void updateHistory(List<FixedSchedule> schedules, List<EventEntity> events) {
    _scheduleHistory = schedules;
    _eventHistory = events;
  }

  PatternAnalysis analyzePatterns() {
    final hourlyDist = <int, int>{};
    final dailyDist = <int, int>{};
    final typeDist = <String, int>{};
    final categoryPrefs = <int, List<int>>{};
    var totalDuration = 0;
    var count = 0;

    for (final schedule in _scheduleHistory) {
      final hour = schedule.startTimeMinutes ~/ 60;
      hourlyDist[hour] = (hourlyDist[hour] ?? 0) + 1;

      final day = schedule.dayOfWeek;
      dailyDist[day] = (dailyDist[day] ?? 0) + 1;

      final duration = schedule.endTimeMinutes - schedule.startTimeMinutes;
      totalDuration += duration;
      count++;

      categoryPrefs.putIfAbsent(schedule.categoryId, () => []);
      categoryPrefs[schedule.categoryId]!.add(hour);
    }

    for (final event in _eventHistory) {
      final hour = event.startEpoch.hour;
      hourlyDist[hour] = (hourlyDist[hour] ?? 0) + 1;

      final day = event.startEpoch.weekday;
      dailyDist[day] = (dailyDist[day] ?? 0) + 1;

      typeDist[event.eventType] = (typeDist[event.eventType] ?? 0) + 1;

      final duration = event.endEpoch.difference(event.startEpoch).inMinutes;
      totalDuration += duration;
      count++;
    }

    final mostActiveHour = hourlyDist.entries.isNotEmpty
        ? hourlyDist.entries.reduce((a, b) => a.value > b.value ? a : b).key
        : 9;

    final mostActiveDay = dailyDist.entries.isNotEmpty
        ? dailyDist.entries.reduce((a, b) => a.value > b.value ? a : b).key
        : 1;

    return PatternAnalysis(
      hourlyDistribution: hourlyDist,
      dailyDistribution: dailyDist,
      typeDistribution: typeDist,
      categoryTimePreferences: categoryPrefs,
      averageDuration: count > 0 ? totalDuration / count : 60,
      mostActiveHour: mostActiveHour,
      mostActiveDay: mostActiveDay,
    );
  }

  List<SmartSuggestion> generateSuggestions({
    required DateTime targetDate,
    required int preferredCategory,
    List<FixedSchedule> existingSchedules = const [],
  }) {
    final suggestions = <SmartSuggestion>[];
    final patterns = analyzePatterns();
    final isWeekend = targetDate.weekday >= DateTime.saturday;

    final context = _buildContext(
      targetDate: targetDate,
      patterns: patterns,
      isWeekend: isWeekend,
      existingSchedules: existingSchedules,
    );

    suggestions.addAll(_generateTimeBasedSuggestions(context, patterns));
    suggestions.addAll(_generatePatternBasedSuggestions(context, patterns));
    suggestions.addAll(_generateConflictAvoidingSuggestions(context, existingSchedules));

    return _rankAndFilterSuggestions(suggestions, patterns);
  }

  Map<String, dynamic> _buildContext({
    required DateTime targetDate,
    required PatternAnalysis patterns,
    required bool isWeekend,
    required List<FixedSchedule> existingSchedules,
  }) {
    final now = DateTime.now();
    final hour = now.hour;

    return {
      'targetDate': targetDate,
      'currentHour': hour,
      'isWeekend': isWeekend,
      'isMorning': hour >= 6 && hour < 12,
      'isAfternoon': hour >= 12 && hour < 18,
      'isEvening': hour >= 18 || hour < 6,
      'patterns': patterns,
      'existingSchedules': existingSchedules,
      'scheduleDensity': _calculateScheduleDensity(existingSchedules),
    };
  }

  double _calculateScheduleDensity(List<FixedSchedule> schedules) {
    if (schedules.isEmpty) return 0.0;
    var busyMinutes = 0;
    for (final s in schedules) {
      busyMinutes += s.endTimeMinutes - s.startTimeMinutes;
    }
    return busyMinutes / (24 * 60);
  }

  List<SmartSuggestion> _generateTimeBasedSuggestions(
    Map<String, dynamic> context,
    PatternAnalysis patterns,
  ) {
    final suggestions = <SmartSuggestion>[];
    final isMorning = context['isMorning'] as bool;
    final isAfternoon = context['isAfternoon'] as bool;
    final isEvening = context['isEvening'] as bool;
    final isWeekend = context['isWeekend'] as bool;

    if (isMorning && !isWeekend) {
      suggestions.add(const SmartSuggestion(
        title: 'Ca học buổi sáng',
        startHour: 7,
        startMinute: 0,
        endHour: 11,
        endMinute: 30,
        categoryId: 1,
        eventType: 'study',
        reminderMinutes: 15,
        recurrence: 'WEEKLY',
        confidence: 0.85,
        reason: 'Buổi sáng là thời điểm tập trung cao độ cho học tập',
        factors: ['Thời gian học tập phổ biến', 'Hiệu suất cao vào sáng'],
      ));
    }

    if (isAfternoon) {
      suggestions.add(const SmartSuggestion(
        title: 'Ca làm buổi chiều',
        startHour: 13,
        startMinute: 0,
        endHour: 17,
        endMinute: 0,
        categoryId: 2,
        eventType: 'work',
        reminderMinutes: 15,
        recurrence: 'WEEKLY',
        confidence: 0.80,
        reason: 'Khung giờ làm việc part-time phổ biến',
        factors: ['Phù hợp sau giờ học', 'Nhu cầu thị trường cao'],
      ));
    }

    if (isEvening) {
      suggestions.add(const SmartSuggestion(
        title: 'Tự học buổi tối',
        startHour: 19,
        startMinute: 30,
        endHour: 21,
        endMinute: 30,
        categoryId: 1,
        eventType: 'study',
        reminderMinutes: 30,
        recurrence: 'NONE',
        confidence: 0.75,
        reason: 'Buổi tối phù hợp cho việc ôn bài và tự học',
        factors: ['Yên tĩnh', 'Thời gian rảnh sau các hoạt động chính'],
      ));
    }

    return suggestions;
  }

  List<SmartSuggestion> _generatePatternBasedSuggestions(
    Map<String, dynamic> context,
    PatternAnalysis patterns,
  ) {
    final suggestions = <SmartSuggestion>[];

    final preferredHours = patterns.categoryTimePreferences;
    for (final entry in preferredHours.entries) {
      if (entry.value.isNotEmpty) {
        final avgHour = entry.value.reduce((a, b) => a + b) ~/ entry.value.length;
        final categoryId = entry.key;

        if (categoryId == 1) {
          suggestions.add(SmartSuggestion(
            title: 'Môn học theo thói quen',
            startHour: avgHour,
            startMinute: 0,
            endHour: avgHour + 2,
            endMinute: 0,
            categoryId: categoryId,
            eventType: 'study',
            reminderMinutes: 15,
            recurrence: 'WEEKLY',
            confidence: 0.70 + (entry.value.length * 0.02),
            reason: 'Dựa trên lịch sử học tập của bạn',
            factors: ['Phân tích lịch sử', 'Thói quen học tập cá nhân'],
          ));
        } else if (categoryId == 2) {
          suggestions.add(SmartSuggestion(
            title: 'Ca làm theo thói quen',
            startHour: avgHour,
            startMinute: 0,
            endHour: avgHour + 4,
            endMinute: 0,
            categoryId: categoryId,
            eventType: 'work',
            reminderMinutes: 15,
            recurrence: 'WEEKLY',
            confidence: 0.70 + (entry.value.length * 0.02),
            reason: 'Dựa trên lịch sử làm việc của bạn',
            factors: ['Phân tích lịch sử', 'Thói quen làm việc cá nhân'],
          ));
        }
      }
    }

    return suggestions;
  }

  /// Tính buffer thông minh dựa trên duration của khe trống
  int _calculateSmartBuffer(int gapDuration) {
    // Buffer nhỏ hơn cho gap ngắn, lớn hơn cho gap dài
    if (gapDuration < 90) return 15;      // Gap < 1.5h: buffer 15min
    if (gapDuration < 180) return 30;     // Gap 1.5-3h: buffer 30min
    if (gapDuration < 300) return 45;     // Gap 3-5h: buffer 45min
    return 60;                            // Gap > 5h: buffer 60min
  }

  /// Tính duration đề xuất tối ưu dựa trên gap size và pattern
  int _calculateOptimalDuration(int gapDuration, PatternAnalysis patterns) {
    // Nếu gap rất lớn, đề xuất theo average duration của user
    if (gapDuration >= 240) { // >= 4h
      final avgDuration = patterns.averageDuration.round();
      // Làm tròn đến 30 phút gần nhất
      return ((avgDuration + 15) ~/ 30) * 30;
    }
    // Gap vừa: dùng hầu hết gap trừ buffer
    if (gapDuration >= 120) { // >= 2h
      final buffer = _calculateSmartBuffer(gapDuration);
      return gapDuration - buffer;
    }
    // Gap nhỏ: dùng toàn bộ
    return gapDuration;
  }

  /// Chọn category và event type phù hợp dựa trên thời gian trong ngày
  ({int categoryId, String eventType, String title, String reason}) _suggestForTimeSlot(
    int startMinutes,
    int duration,
    PatternAnalysis patterns,
  ) {
    final hour = startMinutes ~/ 60;

    // Morning (6-12h): Ưu tiên study
    if (hour >= 6 && hour < 12) {
      if (patterns.categoryTimePreferences.containsKey(1)) {
        return (
          categoryId: 1,
          eventType: 'study',
          title: duration >= 120 ? 'Ca học buổi sáng' : 'Tự học ngắn',
          reason: 'Buổi sáng là thời điểm tập trung cao độ',
        );
      }
    }
    // Afternoon (12-18h): Work hoặc study
    if (hour >= 12 && hour < 18) {
      if (patterns.categoryTimePreferences.containsKey(2)) {
        return (
          categoryId: 2,
          eventType: 'work',
          title: duration >= 240 ? 'Ca làm chiều dài' : 'Ca làm part-time',
          reason: 'Khung giờ làm việc phổ biến',
        );
      }
      if (patterns.categoryTimePreferences.containsKey(1)) {
        return (
          categoryId: 1,
          eventType: 'study',
          title: 'Học buổi chiều',
          reason: 'Thời gian học tập thường xuyên của bạn',
        );
      }
    }
    // Evening (18-22h): Study hoặc overtime
    if (hour >= 18 && hour < 22) {
      if (duration >= 180) {
        return (
          categoryId: 3,
          eventType: 'overtime',
          title: 'Làm thêm buổi tối',
          reason: 'Thời gian dài phù hợp làm thêm',
        );
      }
      return (
        categoryId: 1,
        eventType: 'study',
        title: 'Ôn bài buổi tối',
        reason: 'Buổi tối yên tĩnh phù hợp tự học',
      );
    }

    // Default
    return (
      categoryId: 3,
      eventType: 'other',
      title: 'Thời gian trống',
      reason: 'Khe trống phát hiện trong lịch',
    );
  }

  List<SmartSuggestion> _generateConflictAvoidingSuggestions(
    Map<String, dynamic> context,
    List<FixedSchedule> existingSchedules,
  ) {
    final suggestions = <SmartSuggestion>[];

    if (existingSchedules.isEmpty) return suggestions;

    final patterns = context['patterns'] as PatternAnalysis;

    // Merge các slot chồng chéo trước khi tìm gap
    final busySlots = existingSchedules
        .map((s) => (start: s.startTimeMinutes, end: s.endTimeMinutes))
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));

    final merged = <({int start, int end})>[];
    for (final slot in busySlots) {
      if (merged.isEmpty || slot.start > merged.last.end + 5) {
        merged.add(slot);
      } else {
        final last = merged.removeLast();
        merged.add((start: last.start, end: slot.end > last.end ? slot.end : last.end));
      }
    }

    final gaps = <({int start, int end})>[];
    var currentEnd = 6 * 60; // Bắt đầu từ 6:00

    for (final slot in merged) {
      final buffer = _calculateSmartBuffer(slot.start - currentEnd);
      if (slot.start > currentEnd + buffer) {
        gaps.add((start: currentEnd + (buffer ~/ 2), end: slot.start - (buffer ~/ 2)));
      }
      if (slot.end > currentEnd) {
        currentEnd = slot.end;
      }
    }

    if (currentEnd < 22 * 60) {
      gaps.add((start: currentEnd, end: 22 * 60));
    }

    for (final gap in gaps) {
      final duration = gap.end - gap.start;
      if (duration >= 45) { // Giảm xuống 45 phút (linh hoạt hơn)
        final suggestedDuration = _calculateOptimalDuration(duration, patterns);
        // Confidence dựa trên: duration (40%), prime time (30%), pattern match (30%)
        var confidence = 0.5;
        confidence += (duration / 360).clamp(0.0, 0.4); // Duration factor
        final hour = gap.start ~/ 60;
        if (hour >= 9 && hour <= 11) confidence += 0.3; // Prime morning
        if (hour >= 14 && hour <= 16) confidence += 0.25; // Prime afternoon
        if (hour >= 19 && hour <= 21) confidence += 0.2; // Evening study
        confidence = confidence.clamp(0.5, 0.95);

        final suggestion = _suggestForTimeSlot(gap.start, suggestedDuration, patterns);

        suggestions.add(SmartSuggestion(
          title: suggestion.title,
          startHour: gap.start ~/ 60,
          startMinute: gap.start % 60,
          endHour: (gap.start + suggestedDuration) ~/ 60,
          endMinute: (gap.start + suggestedDuration) % 60,
          categoryId: suggestion.categoryId,
          eventType: suggestion.eventType,
          reminderMinutes: suggestedDuration >= 120 ? 30 : 15,
          recurrence: 'NONE',
          confidence: confidence,
          reason: suggestion.reason,
          factors: ['Khe trống $duration phút', 'Không xung đột lịch', 'Tối ưu thời gian'],
        ));
      }
    }

    return suggestions;
  }

  List<SmartSuggestion> _rankAndFilterSuggestions(
    List<SmartSuggestion> suggestions,
    PatternAnalysis patterns,
  ) {
    final unique = <String, SmartSuggestion>{};

    for (final s in suggestions) {
      final key = '${s.startHour}:${s.startMinute}-${s.endHour}:${s.endMinute}';
      if (!unique.containsKey(key) || unique[key]!.confidence < s.confidence) {
        unique[key] = s;
      }
    }

    final result = unique.values.toList()
      ..sort((a, b) => b.confidence.compareTo(a.confidence));

    return result.take(5).toList();
  }

  /// Tìm các khe trống thực tế trong ngày (hiệu quả hơn duyệt 30-phút)
  List<({int start, int end})> _findActualFreeSlots(
    List<({int start, int end})> busySlots,
    int preferredStart,
    int preferredEnd,
    int durationNeeded,
  ) {
    final freeSlots = <({int start, int end})>[];
    var cursor = preferredStart;

    for (final slot in busySlots) {
      if (slot.start > cursor && slot.start - cursor >= durationNeeded) {
        freeSlots.add((start: cursor, end: slot.start));
      }
      if (slot.end > cursor) {
        cursor = slot.end;
      }
    }

    if (preferredEnd - cursor >= durationNeeded) {
      freeSlots.add((start: cursor, end: preferredEnd));
    }

    return freeSlots;
  }

  SmartSuggestion? findOptimalSlot({
    required int durationMinutes,
    required DateTime startDate,
    required DateTime endDate,
    required List<FixedSchedule> existingSchedules,
    int preferredStartHour = 8,
    int preferredEndHour = 20,
    String? preferredEventType, // Thêm ưu tiên loại sự kiện
  }) {
    final patterns = analyzePatterns();
    final candidateSlots = <({int hour, int minute, double score, DateTime date})>[];

    final preferredStart = preferredStartHour * 60;
    final preferredEnd = preferredEndHour * 60;

    for (var day = 0; day < endDate.difference(startDate).inDays + 1; day++) {
      final date = startDate.add(Duration(days: day));
      final daySchedules = existingSchedules.where(
        (s) => s.dayOfWeek == date.weekday,
      ).toList();

      // Merge và sort busy slots
      final busySlots = daySchedules
          .map((s) => (start: s.startTimeMinutes, end: s.endTimeMinutes))
          .toList()
        ..sort((a, b) => a.start.compareTo(b.start));

      // Tìm các khe trống thực tế (không duyệt tất cả)
      final freeSlots = _findActualFreeSlots(
        busySlots,
        preferredStart,
        preferredEnd,
        durationMinutes,
      );

      for (final slot in freeSlots) {
        // Chỉ xét các điểm bắt đầu hợp lý trong khe trống
        final possibleStarts = <int>[];

        // Bắt đầu đầu khe (nếu đủ duration)
        if (slot.end - slot.start >= durationMinutes) {
          possibleStarts.add(slot.start);
        }

        // Bắt đầu theo giờ chẵn (8:00, 9:00...) nếu nằm trong khe
        for (var h = (slot.start ~/ 60) + 1; h < slot.end ~/ 60; h++) {
          final startAtHour = h * 60;
          if (startAtHour >= slot.start &&
              startAtHour + durationMinutes <= slot.end) {
            possibleStarts.add(startAtHour);
          }
        }

        // Bắt đầu theo thói quen người dùng
        final bestHour = patterns.mostActiveHour;
        final startAtBest = bestHour * 60;
        if (startAtBest > slot.start &&
            startAtBest + durationMinutes <= slot.end) {
          possibleStarts.add(startAtBest);
        }

        // Remove duplicates và tính score
        final uniqueStarts = possibleStarts.toSet().toList();
        for (final start in uniqueStarts) {
          final hour = start ~/ 60;
          final minute = start % 60;
          final score = _calculateSlotScore(
            hour: hour,
            minute: minute,
            patterns: patterns,
            dayOfWeek: date.weekday,
            duration: durationMinutes,
            preferredEventType: preferredEventType,
          );
          candidateSlots.add((
            hour: hour,
            minute: minute,
            score: score,
            date: date,
          ));
        }
      }
    }

    if (candidateSlots.isEmpty) return null;

    // Sort theo score giảm dần, ưu tiên ngày gần hơn nếu score =
    candidateSlots.sort((a, b) {
      final scoreCompare = b.score.compareTo(a.score);
      if (scoreCompare != 0) return scoreCompare;
      return a.date.compareTo(b.date);
    });

    final best = candidateSlots.first;

    // Xác định category và event type phù hợp
    final suggestion = _suggestForTimeSlot(
      best.hour * 60 + best.minute,
      durationMinutes,
      patterns,
    );

    return SmartSuggestion(
      title: durationMinutes >= 120
          ? '${suggestion.title} tối ưu'
          : suggestion.title,
      startHour: best.hour,
      startMinute: best.minute,
      endHour: (best.hour * 60 + best.minute + durationMinutes) ~/ 60,
      endMinute: (best.hour * 60 + best.minute + durationMinutes) % 60,
      categoryId: suggestion.categoryId,
      eventType: preferredEventType ?? suggestion.eventType,
      reminderMinutes: durationMinutes >= 120 ? 30 : 15,
      recurrence: 'NONE',
      confidence: best.score,
      reason: suggestion.reason,
      factors: ['Khe trống vàng', 'Thời gian lý tưởng', 'Phù hợp thói quen'],
    );
  }

  /// Tính điểm slot với nhiều yếu tố hơn
  double _calculateSlotScore({
    required int hour,
    required int minute,
    required PatternAnalysis patterns,
    required int dayOfWeek,
    int? duration,
    String? preferredEventType,
  }) {
    var score = 0.5;

    // 1. Pattern match (30%): Dựa trên lịch sử người dùng
    final hourFreq = patterns.hourlyDistribution[hour] ?? 0;
    score += (hourFreq * 0.03).clamp(0.0, 0.15);
    final dayFreq = patterns.dailyDistribution[dayOfWeek] ?? 0;
    score += (dayFreq * 0.02).clamp(0.0, 0.1);

    // 2. Prime time bonus (25%): Các khung giờ vàng
    if (hour >= 9 && hour <= 11) score += 0.25;     // Morning focus (cao nhất)
    if (hour >= 14 && hour <= 16) score += 0.20;    // Afternoon work
    if (hour >= 19 && hour <= 21) score += 0.15;    // Evening study
    if (hour >= 7 && hour < 9) score += 0.10;       // Early morning

    // 3. Energy level consideration (20%)
    // Giả định: Sáng cao điểm, chiều trung bình, tối giảm dần
    if (hour >= 6 && hour < 12) score += 0.20;      // High energy
    if (hour >= 12 && hour < 17) score += 0.15;     // Medium energy
    if (hour >= 17 && hour < 20) score += 0.10;     // Low-medium
    if (hour >= 20 || hour < 6) score += 0.05;      // Low energy (night)

    // 4. Duration fit bonus (15%): Slot dài được thưởng
    if (duration != null) {
      if (duration >= 120) {
        score += 0.15;             // >= 2h: high value
      } else if (duration >= 90) {
        score += 0.10;       // >= 1.5h: medium
      } else if (duration >= 60) {
        score += 0.05;       // >= 1h: low
      }
    }

    // 5. Event type alignment (10%)
    if (preferredEventType != null) {
      final typeFreq = patterns.typeDistribution[preferredEventType] ?? 0;
      score += (typeFreq * 0.01).clamp(0.0, 0.1);
    }

    // Penalties (giảm điểm)
    if (dayOfWeek >= DateTime.saturday) score -= 0.15; // Weekend penalty (tăng)
    if (hour < 6 || hour >= 23) score -= 0.20;        // Too early/late
    if (minute != 0 && minute != 30) score -= 0.05;   // Prefer round times

    return score.clamp(0.0, 1.0);
  }

  /// Đề xuất ngày tốt nhất để sắp xếp sự kiện dựa trên workload
  DateTime? suggestBestDay({
    required DateTime startDate,
    required DateTime endDate,
    required List<FixedSchedule> existingSchedules,
    required int durationMinutes,
  }) {
    DateTime? bestDay;
    double bestScore = 0;

    for (var day = 0; day < endDate.difference(startDate).inDays + 1; day++) {
      final date = startDate.add(Duration(days: day));
      final daySchedules = existingSchedules.where(
        (s) => s.dayOfWeek == date.weekday,
      ).toList();

      // Tính workload của ngày
      var busyMinutes = 0;
      for (final s in daySchedules) {
        busyMinutes += s.endTimeMinutes - s.startTimeMinutes;
      }

      // Score ngày: ưu tiên ngày có workload thấp, không quá nhẹ
      var dayScore = 0.5;

      // Workload balance: thích ngày 3-5h bận hơn ngày 0-1h hoặc >8h
      if (busyMinutes >= 180 && busyMinutes <= 300) {
        dayScore += 0.3; // 3-5h: optimal
      } else if (busyMinutes >= 120 && busyMinutes < 180) {
        dayScore += 0.2; // 2-3h: good
      } else if (busyMinutes >= 300 && busyMinutes <= 420) {
        dayScore += 0.1; // 5-7h: acceptable
      } else if (busyMinutes < 120) {
        dayScore += 0.05; // <2h: might be too free
      }
      // >7h: no bonus (avoid overloading)

      // Weekend penalty
      if (date.weekday >= DateTime.saturday) dayScore -= 0.2;

      // Có khe trống đủ dài?
      final hasSuitableSlot = findOptimalSlot(
        durationMinutes: durationMinutes,
        startDate: date,
        endDate: date,
        existingSchedules: existingSchedules,
      ) != null;

      if (hasSuitableSlot && dayScore > bestScore) {
        bestScore = dayScore;
        bestDay = date;
      }
    }

    return bestDay;
  }
}

class AdaptiveLearningEngine {
  final Map<String, int> _titleFrequency = {};
  final Map<int, List<int>> _timePreferences = {};
  final List<double> _completionRates = [];

  void recordEvent({
    required String title,
    required DateTime startTime,
    required int categoryId,
    required bool completed,
  }) {
    _titleFrequency[title] = (_titleFrequency[title] ?? 0) + 1;

    _timePreferences.putIfAbsent(categoryId, () => []);
    _timePreferences[categoryId]!.add(startTime.hour);

    _completionRates.add(completed ? 1.0 : 0.0);
    if (_completionRates.length > 100) {
      _completionRates.removeAt(0);
    }
  }

  List<String> getFrequentTitles({int limit = 5}) {
    final sorted = _titleFrequency.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(limit).map((e) => e.key).toList();
  }

  double getOverallCompletionRate() {
    if (_completionRates.isEmpty) return 0.0;
    return _completionRates.reduce((a, b) => a + b) / _completionRates.length;
  }

  int? predictBestHour(int categoryId) {
    final hours = _timePreferences[categoryId];
    if (hours == null || hours.isEmpty) return null;

    final freq = <int, int>{};
    for (final h in hours) {
      freq[h] = (freq[h] ?? 0) + 1;
    }

    return freq.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  Map<String, dynamic> getLearningInsights() {
    return {
      'frequentTitles': getFrequentTitles(),
      'completionRate': getOverallCompletionRate(),
      'timePreferences': _timePreferences,
      'learnedPatterns': _titleFrequency.length,
    };
  }
}
