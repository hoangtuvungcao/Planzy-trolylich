import '../../domain/entities/event.dart';
import '../../domain/entities/semester.dart';

class RecurringEventEngine {
  /// Generate recurring event instances from startDate to endDate
  List<EventEntity> generateRecurringInstances(
    EventEntity baseEvent,
    DateTime startDate,
    DateTime endDate,
  ) {
    if (baseEvent.recurrenceRule == null ||
        baseEvent.recurrenceRule == 'NONE' ||
        baseEvent.recurrenceRule!.isEmpty) {
      return [baseEvent];
    }

    final instances = <EventEntity>[];
    final rule = baseEvent.recurrenceRule!.toUpperCase();

    final baseStart = baseEvent.startEpoch;
    final baseDuration = baseEvent.endEpoch.difference(baseStart);

    DateTime currentStart = baseStart;
    while (currentStart.isBefore(startDate)) {
      currentStart = _nextOccurrence(currentStart, rule, baseStart.day);
      if (currentStart.isAtSameMomentAs(baseStart)) {
        break;
      }
    }

    while (!currentStart.isAfter(endDate)) {
      final instanceEnd = currentStart.add(baseDuration);
      if (!instanceEnd.isBefore(startDate) && !currentStart.isAfter(endDate)) {
        instances.add(
          EventEntity(
            id: currentStart.isAtSameMomentAs(baseStart) ? baseEvent.id : null,
            categoryId: baseEvent.categoryId,
            title: baseEvent.title,
            startEpoch: currentStart,
            endEpoch: instanceEnd,
            eventType: baseEvent.eventType,
            isDone: currentStart.isAtSameMomentAs(baseStart)
                ? baseEvent.isDone
                : false,
            isOverride: baseEvent.isOverride,
            location: baseEvent.location,
            description: baseEvent.description,
            remindMinutesBefore: baseEvent.remindMinutesBefore,
            recurrenceRule: baseEvent.recurrenceRule,
            metaData: baseEvent.metaData,
          ),
        );
      }

      currentStart = _nextOccurrence(currentStart, rule, baseStart.day);
    }

    return instances;
  }

  /// Generate instances for semester
  List<EventEntity> generateForSemester(
    EventEntity baseEvent,
    Semester semester,
  ) {
    return generateRecurringInstances(
      baseEvent,
      semester.startDate,
      semester.endDate,
    );
  }

  DateTime _nextOccurrence(DateTime current, String rule, int preferredDay) {
    switch (rule) {
      case 'DAILY':
        return current.add(const Duration(days: 1));
      case 'WEEKLY':
        return current.add(const Duration(days: 7));
      case 'MONTHLY':
        final nextMonthBase = DateTime(current.year, current.month + 2, 0);
        final nextDay = preferredDay <= nextMonthBase.day
            ? preferredDay
            : nextMonthBase.day;
        return DateTime(
          current.year,
          current.month + 1,
          nextDay,
          current.hour,
          current.minute,
        );
      default:
        return current.add(const Duration(days: 1));
    }
  }
}
