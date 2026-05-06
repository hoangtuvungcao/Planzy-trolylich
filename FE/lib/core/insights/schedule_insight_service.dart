import 'package:flutter/material.dart';

import '../utils/schedule_display_utils.dart';

/// Mức chất lượng khe trống
enum SlotQuality {
  gold,    // >= 120p, prime time, gần nhất
  silver,  // >= 90p, giờ tốt
  bronze,  // >= 60p, giờ thường
}

class FreeSlotSuggestion {
  final DateTime date;
  final int startMinutes;
  final int endMinutes;
  final int score;
  final SlotQuality quality;

  const FreeSlotSuggestion({
    required this.date,
    required this.startMinutes,
    required this.endMinutes,
    this.score = 0,
    this.quality = SlotQuality.bronze,
  });

  int get durationMinutes => endMinutes - startMinutes;

  /// Nhãn thời gian: Sáng / Chiều / Tối
  String get timeOfDayLabel {
    final hour = startMinutes ~/ 60;
    if (hour < 12) return 'Sáng';
    if (hour < 18) return 'Chiều';
    return 'Tối';
  }

  /// Icon thời gian
  IconData get timeOfDayIcon {
    final hour = startMinutes ~/ 60;
    if (hour < 12) return Icons.wb_sunny_outlined;
    if (hour < 18) return Icons.wb_cloudy_outlined;
    return Icons.nightlight_outlined;
  }

  /// Mô tả chất lượng
  String get qualityLabel {
    switch (quality) {
      case SlotQuality.gold:
        return 'Vàng';
      case SlotQuality.silver:
        return 'Bạc';
      case SlotQuality.bronze:
        return 'Đồng';
    }
  }

  /// Mô tả đầy đủ: "2h 30p tập trung · Sáng"
  String get durationLabel {
    final h = durationMinutes ~/ 60;
    final m = durationMinutes % 60;
    if (h > 0 && m > 0) return '${h}h ${m}p';
    if (h > 0) return '${h}h';
    return '${m}p';
  }

  /// Số ngày từ reference date
  int daysFrom(DateTime reference) {
    final slotDay = DateTime(date.year, date.month, date.day);
    final refDay = DateTime(reference.year, reference.month, reference.day);
    return slotDay.difference(refDay).inDays;
  }

  /// Nhãn ngày: Hôm nay / Ngày mai / Thứ X
  String dayLabel(DateTime reference) {
    final diff = daysFrom(reference);
    if (diff == 0) return 'Hôm nay';
    if (diff == 1) return 'Ngày mai';
    const weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    return weekdays[date.weekday - 1];
  }
}

class DayLoadInsight {
  final DateTime date;
  final int busyMinutes;
  final int itemCount;

  const DayLoadInsight({
    required this.date,
    required this.busyMinutes,
    required this.itemCount,
  });
}

class ScheduleInsightService {
  const ScheduleInsightService._();

  static List<FreeSlotSuggestion> findFreeSlotsForDate(
    List<ScheduleOccurrence> occurrences,
    DateTime date, {
    int minDurationMinutes = 60,
    int dayStartMinutes = 6 * 60,
    int dayEndMinutes = 22 * 60,
    DateTime? referenceDate,
  }) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final ref = referenceDate ?? DateTime.now();
    final dayItems =
        occurrences
            .where(
              (item) =>
                  item.date.year == normalizedDate.year &&
                  item.date.month == normalizedDate.month &&
                  item.date.day == normalizedDate.day,
            )
            .map(
              (item) => (
                item.schedule.startTimeMinutes.clamp(
                  dayStartMinutes,
                  dayEndMinutes,
                ),
                item.schedule.endTimeMinutes.clamp(
                  dayStartMinutes,
                  dayEndMinutes,
                ),
              ),
            )
            .where((slot) => slot.$2 > slot.$1)
            .toList()
          ..sort((a, b) => a.$1.compareTo(b.$1));

    final merged = <(int, int)>[];
    for (final slot in dayItems) {
      if (merged.isEmpty || slot.$1 > merged.last.$2) {
        merged.add(slot);
        continue;
      }
      final previous = merged.removeLast();
      merged.add((previous.$1, slot.$2 > previous.$2 ? slot.$2 : previous.$2));
    }

    final result = <FreeSlotSuggestion>[];
    var cursor = dayStartMinutes;
    for (final slot in merged) {
      if (slot.$1 - cursor >= minDurationMinutes) {
        final suggestion = FreeSlotSuggestion(
          date: normalizedDate,
          startMinutes: cursor,
          endMinutes: slot.$1,
          score: _slotScore(
            FreeSlotSuggestion(date: normalizedDate, startMinutes: cursor, endMinutes: slot.$1),
            ref,
          ),
          quality: _determineQuality(cursor, slot.$1 - cursor),
        );
        result.add(suggestion);
      }
      if (slot.$2 > cursor) {
        cursor = slot.$2;
      }
    }

    if (dayEndMinutes - cursor >= minDurationMinutes) {
      final suggestion = FreeSlotSuggestion(
        date: normalizedDate,
        startMinutes: cursor,
        endMinutes: dayEndMinutes,
        score: _slotScore(
          FreeSlotSuggestion(date: normalizedDate, startMinutes: cursor, endMinutes: dayEndMinutes),
          ref,
        ),
        quality: _determineQuality(cursor, dayEndMinutes - cursor),
      );
      result.add(suggestion);
    }

    return result;
  }

  static FreeSlotSuggestion? findBestFocusSlot(
    List<ScheduleOccurrence> occurrences,
    DateTime fromDate, {
    int searchDays = 7,
    int minDurationMinutes = 90,
  }) {
    return findTopFocusSlots(
      occurrences,
      fromDate,
      searchDays: searchDays,
      minDurationMinutes: minDurationMinutes,
    ).firstOrNull;
  }

  /// Tìm top N khe trống tốt nhất trong searchDays ngày tới
  static List<FreeSlotSuggestion> findTopFocusSlots(
    List<ScheduleOccurrence> occurrences,
    DateTime fromDate, {
    int searchDays = 7,
    int minDurationMinutes = 90,
    int topN = 5,
  }) {
    final allSlots = <FreeSlotSuggestion>[];
    for (var offset = 0; offset < searchDays; offset++) {
      final targetDate = DateTime(
        fromDate.year,
        fromDate.month,
        fromDate.day + offset,
      );
      final slots = findFreeSlotsForDate(
        occurrences,
        targetDate,
        minDurationMinutes: minDurationMinutes,
        referenceDate: fromDate,
      );
      allSlots.addAll(slots);
    }

    // Sắp xếp theo score giảm dần, lấy top N
    allSlots.sort((a, b) => b.score.compareTo(a.score));
    return allSlots.take(topN).toList();
  }

  static DayLoadInsight? findLightestDay(
    List<ScheduleOccurrence> occurrences,
    DateTime fromDate, {
    int days = 7,
  }) {
    DayLoadInsight? best;
    for (var offset = 0; offset < days; offset++) {
      final targetDate = DateTime(
        fromDate.year,
        fromDate.month,
        fromDate.day + offset,
      );
      final insight = analyzeDay(occurrences, targetDate);
      if (best == null ||
          insight.busyMinutes < best.busyMinutes ||
          (insight.busyMinutes == best.busyMinutes &&
              insight.itemCount < best.itemCount)) {
        best = insight;
      }
    }
    return best;
  }

  static DayLoadInsight analyzeDay(
    List<ScheduleOccurrence> occurrences,
    DateTime date,
  ) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final dayItems = occurrences
        .where(
          (item) =>
              item.date.year == normalizedDate.year &&
              item.date.month == normalizedDate.month &&
              item.date.day == normalizedDate.day,
        )
        .toList();

    var busyMinutes = 0;
    for (final item in dayItems) {
      busyMinutes +=
          item.schedule.endTimeMinutes - item.schedule.startTimeMinutes;
    }
    return DayLoadInsight(
      date: normalizedDate,
      busyMinutes: busyMinutes,
      itemCount: dayItems.length,
    );
  }

  static String workloadLabel(int busyMinutes) {
    if (busyMinutes <= 120) return 'Nhẹ';
    if (busyMinutes <= 300) return 'Cân bằng';
    if (busyMinutes <= 480) return 'Dày';
    return 'Căng';
  }

  static double workloadProgress(int busyMinutes) {
    return (busyMinutes / 600).clamp(0.0, 1.0);
  }

  /// Tính điểm slot với nhiều yếu tố: duration, proximity, time of day
  static int _slotScore(FreeSlotSuggestion slot, DateTime referenceDate) {
    final dayDistance = DateTime(slot.date.year, slot.date.month, slot.date.day)
        .difference(
          DateTime(referenceDate.year, referenceDate.month, referenceDate.day),
        )
        .inDays;

    final hour = slot.startMinutes ~/ 60;

    // Base score: duration càng dài càng tốt
    var score = slot.durationMinutes * 10;

    // Distance penalty: ngày gần hơn tốt hơn
    score -= dayDistance * 20; // Tăng penalty lên 20 (từ 15)

    // Start time preference: ưu tiên giờ bắt đầu sớm nhưng không quá sớm
    // 9:00 là tối ưu (9*60=540), càng xa càng trừ nhiều
    final optimalStart = 9 * 60; // 9:00 AM
    final startDiff = (slot.startMinutes - optimalStart).abs();
    score -= (startDiff ~/ 15); // Trừ 1 điểm mỗi 15 phút cách xa 9:00

    // Prime time bonus: 9-11h và 14-16h được thưởng
    if (hour >= 9 && hour <= 11) score += 50;     // Morning focus
    if (hour >= 14 && hour <= 16) score += 40;    // Afternoon work
    if (hour >= 19 && hour <= 21) score += 30;    // Evening study

    // Duration quality bonus: slot >= 90 phút được thưởng thêm
    if (slot.durationMinutes >= 120) {
      score += 30;
    } else if (slot.durationMinutes >= 90) {
      score += 20;
    } else if (slot.durationMinutes >= 60) {
      score += 10;
    }

    return score;
  }

  /// Xác định chất lượng khe trống dựa trên duration và prime time
  static SlotQuality _determineQuality(int startMinutes, int durationMinutes) {
    final hour = startMinutes ~/ 60;
    final isPrimeTime = (hour >= 9 && hour <= 11) || (hour >= 14 && hour <= 16);

    if (durationMinutes >= 120 && isPrimeTime) return SlotQuality.gold;
    if (durationMinutes >= 90 && isPrimeTime) return SlotQuality.gold;
    if (durationMinutes >= 120) return SlotQuality.silver;
    if (durationMinutes >= 90) return SlotQuality.silver;
    if (durationMinutes >= 60) return SlotQuality.bronze;
    return SlotQuality.bronze;
  }

  /// Tìm ngày có workload cân bằng nhất để thêm sự kiện
  static DayLoadInsight? findOptimalDayForNewEvent(
    List<ScheduleOccurrence> occurrences,
    DateTime fromDate, {
    int days = 7,
    int minFreeMinutes = 60,
  }) {
    DayLoadInsight? best;
    var bestScore = -9999;

    for (var offset = 0; offset < days; offset++) {
      final targetDate = DateTime(
        fromDate.year,
        fromDate.month,
        fromDate.day + offset,
      );
      final insight = analyzeDay(occurrences, targetDate);

      // Tính score ngày: ưu tiên workload cân bằng (2-5h bận)
      var score = 0;

      if (insight.busyMinutes >= 120 && insight.busyMinutes <= 300) {
        score += 50; // 2-5h: optimal balance
      } else if (insight.busyMinutes < 120) {
        score += 20; // <2h: có thể thêm
      } else if (insight.busyMinutes <= 420) {
        score += 10; // 5-7h: vẫn được
      }
      // >7h: không thưởng (tránh quá tải)

      // Ưu tiên ngày có ít sự kiện (ít chuyển context)
      score -= insight.itemCount * 5;

      // Distance penalty
      score -= offset * 10;

      // Weekend penalty (tránh cuối tuần trừ khi cần)
      if (targetDate.weekday >= DateTime.saturday) score -= 30;

      // Có đủ khe trống không?
      final slots = findFreeSlotsForDate(
        occurrences,
        targetDate,
        minDurationMinutes: minFreeMinutes,
      );
      if (slots.isEmpty) {
        score -= 100; // Không có slot nào: trừ nhiều
      } else {
        // Có slot tốt: thưởng thêm
        final bestSlot = slots.reduce((a, b) =>
          a.durationMinutes > b.durationMinutes ? a : b);
        score += bestSlot.durationMinutes ~/ 10;
      }

      if (score > bestScore) {
        bestScore = score;
        best = insight;
      }
    }
    return best;
  }

  /// Phân tích workload theo tuần để đề xuất cân bằng
  static Map<String, dynamic> analyzeWeeklyBalance(
    List<ScheduleOccurrence> occurrences,
    DateTime fromDate,
  ) {
    final days = <DayLoadInsight>[];
    var totalBusy = 0;
    var maxBusy = 0;
    var minBusy = 9999;

    for (var i = 0; i < 7; i++) {
      final date = fromDate.add(Duration(days: i));
      final insight = analyzeDay(occurrences, date);
      days.add(insight);
      totalBusy += insight.busyMinutes;
      if (insight.busyMinutes > maxBusy) maxBusy = insight.busyMinutes;
      if (insight.busyMinutes < minBusy) minBusy = insight.busyMinutes;
    }

    final avgBusy = totalBusy ~/ 7;
    final variance = maxBusy - minBusy;

    // Đánh giá mức độ cân bằng
    String balanceStatus;
    if (variance <= 60) {
      balanceStatus = 'Rất cân bằng';
    } else if (variance <= 180) {
      balanceStatus = 'Khá cân bằng';
    } else if (variance <= 300) {
      balanceStatus = 'Hơi bất cân bằng';
    } else {
      balanceStatus = 'Cần điều chỉnh';
    }

    return {
      'dailyLoads': days,
      'averageBusyMinutes': avgBusy,
      'maxBusyMinutes': maxBusy,
      'minBusyMinutes': minBusy,
      'variance': variance,
      'balanceStatus': balanceStatus,
      'busiestDay': days.reduce((a, b) =>
        a.busyMinutes > b.busyMinutes ? a : b),
      'lightestDay': days.reduce((a, b) =>
        a.busyMinutes < b.busyMinutes ? a : b),
    };
  }
}
