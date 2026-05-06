import 'dart:convert';

import 'package:flutter/material.dart';

import '../../domain/entities/category.dart';
import '../../domain/entities/fixed_schedule.dart';

class ScheduleOccurrence {
  final DateTime date;
  final FixedSchedule schedule;

  const ScheduleOccurrence({required this.date, required this.schedule});

  DateTime get start =>
      ScheduleDisplayUtils.dateTimeAtMinutes(date, schedule.startTimeMinutes);

  DateTime get end =>
      ScheduleDisplayUtils.dateTimeAtMinutes(date, schedule.endTimeMinutes);
}

class ScheduleDisplayInfo {
  final String title;
  final String? subtitle;
  final bool isEvent;
  final String? eventType;
  final int? eventId;
  final bool isDone;
  final bool isOverride;

  const ScheduleDisplayInfo({
    required this.title,
    this.subtitle,
    this.isEvent = false,
    this.eventType,
    this.eventId,
    this.isDone = false,
    this.isOverride = false,
  });
}

class ScheduleDisplayUtils {
  static Map<String, dynamic> metadataMap(FixedSchedule schedule) {
    final raw = schedule.metaData;
    if (raw == null || raw.trim().isEmpty) {
      return <String, dynamic>{};
    }

    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  static String? withFixedScheduleSourceId(FixedSchedule schedule) {
    final scheduleId = schedule.id;
    if (scheduleId == null) {
      return schedule.metaData;
    }

    final map = metadataMap(schedule);
    final existingId = _asInt(map['fixedScheduleId']);
    if (existingId == scheduleId && map.isNotEmpty) {
      return schedule.metaData;
    }

    map['fixedScheduleId'] = scheduleId;
    return jsonEncode(map);
  }

  static int? sourceFixedScheduleId(FixedSchedule schedule) {
    final info = parse(schedule);
    if (info.isEvent) {
      return null;
    }

    final map = metadataMap(schedule);
    return _asInt(map['fixedScheduleId']) ?? schedule.id;
  }

  static int? _asInt(Object? value) {
    return switch (value) {
      int v => v,
      num v => v.toInt(),
      String v => int.tryParse(v.trim()),
      _ => null,
    };
  }

  static DateTime dateTimeAtMinutes(DateTime date, int totalMinutes) {
    final base = DateTime(date.year, date.month, date.day);
    return base.add(Duration(minutes: totalMinutes));
  }

  static int normalizeMinutesOfDay(int minutes) {
    final normalized = minutes % (24 * 60);
    return normalized < 0 ? normalized + (24 * 60) : normalized;
  }

  static ScheduleDisplayInfo parse(FixedSchedule schedule) {
    var title = 'Lịch #${schedule.id ?? 'Mới'}';
    String? subtitle;
    var isEvent = false;
    String? eventType;
    int? eventId;
    var isDone = false;
    var isOverride = false;

    final map = metadataMap(schedule);
    if (map.isNotEmpty) {
      if (map['kind'] == 'event') {
        isEvent = true;
        eventType = map['eventType'] as String?;
        eventId = _asInt(map['eventId']);
        isDone = map['isDone'] == true;
        isOverride = map['isOverride'] == true;
        title = (map['eventTitle'] as String?)?.trim().isNotEmpty == true
            ? (map['eventTitle'] as String).trim()
            : title;
      } else if ((map['subjectName'] as String?)?.trim().isNotEmpty == true) {
        title = (map['subjectName'] as String?)?.trim().isNotEmpty == true
            ? (map['subjectName'] as String).trim()
            : title;
        subtitle = map['teacherName'] as String?;
      } else if ((map['jobName'] as String?)?.trim().isNotEmpty == true) {
        title = (map['jobName'] as String?)?.trim().isNotEmpty == true
            ? (map['jobName'] as String).trim()
            : title;
        subtitle = map['salary'] as String?;
      } else if ((map['eventName'] as String?)?.trim().isNotEmpty == true) {
        title = (map['eventName'] as String?)?.trim().isNotEmpty == true
            ? (map['eventName'] as String).trim()
            : title;
      } else if ((map['title'] as String?)?.trim().isNotEmpty == true) {
        title = (map['title'] as String).trim();
      }
    }

    return ScheduleDisplayInfo(
      title: title,
      subtitle: subtitle,
      isEvent: isEvent,
      eventType: eventType,
      eventId: eventId,
      isDone: isDone,
      isOverride: isOverride,
    );
  }

  static String categoryName(List<Category> categories, int categoryId) {
    return findCategory(categories, categoryId)?.name ?? 'Nhóm $categoryId';
  }

  static Category? findCategory(Iterable<Category> categories, int categoryId) {
    for (final category in categories) {
      if (category.id == categoryId) {
        return category;
      }
    }
    return null;
  }

  static String? categoryType(List<Category> categories, int categoryId) {
    return findCategory(categories, categoryId)?.type;
  }

  static Color colorForCategory(
    List<Category> categories,
    int categoryId, {
    Color fallback = Colors.blueGrey,
  }) {
    return parseColor(findCategory(categories, categoryId)?.color) ?? fallback;
  }

  static Color? parseColor(String? rawColor) {
    if (rawColor == null || rawColor.trim().isEmpty) {
      return null;
    }

    final normalized = rawColor.trim().replaceFirst('#', '');
    if (normalized.startsWith('0x') || normalized.startsWith('0X')) {
      final value = int.tryParse(normalized.substring(2), radix: 16);
      return value == null ? null : Color(value);
    }

    if (normalized.length == 6) {
      final value = int.tryParse(normalized, radix: 16);
      return value == null ? null : Color(0xFF000000 | value);
    }

    if (normalized.length == 8) {
      final value = int.tryParse(normalized, radix: 16);
      return value == null ? null : Color(value);
    }

    return null;
  }

  static Color foregroundOn(Color background) {
    final brightness = ThemeData.estimateBrightnessForColor(background);
    return brightness == Brightness.dark
        ? Colors.white
        : const Color(0xFF14201D);
  }

  static String formatTime(int minutes) {
    final normalized = normalizeMinutesOfDay(minutes);
    final hour = normalized ~/ 60;
    final minute = normalized % 60;
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  static String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  static String formatMonthYear(DateTime date) {
    return 'Tháng ${date.month}/${date.year}';
  }

  static String searchableText(
    ScheduleOccurrence occurrence,
    List<Category> categories,
  ) {
    final info = parse(occurrence.schedule);
    return [
      info.title,
      info.subtitle,
      occurrence.schedule.location,
      occurrence.schedule.description,
      info.eventType,
      categoryName(categories, occurrence.schedule.categoryId),
      formatDate(occurrence.date),
    ].whereType<String>().join(' ').toLowerCase();
  }
}
