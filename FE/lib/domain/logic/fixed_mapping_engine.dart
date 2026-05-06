import 'dart:convert';

import '../../domain/entities/semester.dart';
import '../../domain/entities/fixed_schedule.dart';

class FixedMappingEngine {
  /// Maps all fixed schedules to specific dates within the semester
  /// Returns a map of dates (with time set to midnight) to list of schedules.
  Map<DateTime, List<FixedSchedule>> mapSchedulesToSemester(
    Semester semester,
    List<FixedSchedule> allSchedules,
  ) {
    final Map<DateTime, List<FixedSchedule>> mappedSchedules = {};

    // Ensure start and end dates are midnight to midnight
    DateTime current = DateTime(
      semester.startDate.year,
      semester.startDate.month,
      semester.startDate.day,
    );
    final DateTime end = DateTime(
      semester.endDate.year,
      semester.endDate.month,
      semester.endDate.day,
    );

    while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
      final schedulesForDay = allSchedules
          .where((schedule) => _occursOnDate(schedule, current, semester))
          .toList();

      if (schedulesForDay.isNotEmpty) {
        // Store using Date only (midnight) as the key
        mappedSchedules[current] = schedulesForDay;
      }

      current = current.add(const Duration(days: 1));
    }

    return mappedSchedules;
  }

  bool _occursOnDate(
    FixedSchedule schedule,
    DateTime current,
    Semester semester,
  ) {
    final currentDate = DateTime(current.year, current.month, current.day);
    final meta = _metadata(schedule);
    final anchor = _resolveAnchorDate(schedule, semester);
    final anchorDate = DateTime(anchor.year, anchor.month, anchor.day);
    final rule = _resolveRule(schedule, meta);

    if (currentDate.isBefore(anchorDate)) {
      return false;
    }

    switch (rule) {
      case 'NONE':
        return currentDate == anchorDate;
      case 'DAILY':
        return true;
      case 'MONTHLY':
        final lastDayOfMonth = DateTime(
          currentDate.year,
          currentDate.month + 1,
          0,
        ).day;
        final desiredDay = anchorDate.day <= lastDayOfMonth
            ? anchorDate.day
            : lastDayOfMonth;
        return currentDate.day == desiredDay;
      case 'WEEKLY':
      default:
        return currentDate.weekday == schedule.dayOfWeek;
    }
  }

  DateTime _resolveAnchorDate(FixedSchedule schedule, Semester semester) {
    final meta = _metadata(schedule);
    final rawExactDate = meta['exactDate'] ?? meta['anchorDate'];
    if (rawExactDate is String) {
      final parsed = DateTime.tryParse(rawExactDate);
      if (parsed != null) {
        return DateTime(parsed.year, parsed.month, parsed.day);
      }
    }

    final semesterStart = DateTime(
      semester.startDate.year,
      semester.startDate.month,
      semester.startDate.day,
    );
    final rule = _resolveRule(schedule, meta);
    if (rule == 'DAILY' || rule == 'MONTHLY') {
      return semesterStart;
    }

    var date = semesterStart;
    while (date.weekday != schedule.dayOfWeek) {
      date = date.add(const Duration(days: 1));
    }

    return date;
  }

  Map<String, dynamic> _metadata(FixedSchedule schedule) {
    final raw = schedule.metaData;
    if (raw == null || raw.trim().isEmpty) {
      return const {};
    }

    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return const {};
    }
  }

  String _resolveRule(
    FixedSchedule schedule,
    Map<String, dynamic> meta,
  ) {
    final rawRule = schedule.recurrenceRule?.trim().toUpperCase();
    if (rawRule != null && rawRule.isNotEmpty) {
      return rawRule;
    }

    // Backward compatibility: older FE saved one-time fixed schedules with
    // exactDate metadata but a null recurrence rule.
    if (meta['exactDate'] is String) {
      return 'NONE';
    }

    return 'WEEKLY';
  }
}
