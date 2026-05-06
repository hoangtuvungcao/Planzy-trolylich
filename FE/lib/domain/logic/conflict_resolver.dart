import '../entities/event.dart';
import '../entities/fixed_schedule.dart';
import '../../core/utils/schedule_display_utils.dart';

enum ConflictDecision { block, warn, suggest, none }

class ConflictResult {
  final ConflictDecision decision;
  final List<String> reasons;

  const ConflictResult(this.decision, this.reasons);
}

class ConflictResolver {
  ConflictResult checkEventConflict(
    EventEntity newEvent,
    List<FixedSchedule> fixedSchedules,
    List<EventEntity> events,
  ) {
    ConflictDecision decision = ConflictDecision.none;
    final List<String> reasons = [];

    bool overlaps(DurationRange a, DurationRange b) {
      return a.start.isBefore(b.end) && b.start.isBefore(a.end);
    }

    final newRange = DurationRange(newEvent.startEpoch, newEvent.endEpoch);

    // Check against fixed schedules (same weekday assumed)
    for (final fs in fixedSchedules) {
      final range = DurationRange.fromMinutes(
        newEvent.startEpoch,
        fs.startTimeMinutes,
        fs.endTimeMinutes,
      );
      if (overlaps(newRange, range)) {
        decision = _maxDecision(decision, ConflictDecision.warn);
        reasons.add('Trùng lịch cố định (category ${fs.categoryId}).');
      }
    }

    // Check against other events
    for (final ev in events) {
      if (ev.id == newEvent.id) continue;
      final range = DurationRange(ev.startEpoch, ev.endEpoch);
      if (!overlaps(newRange, range)) continue;

      if (ev.eventType == 'exam') {
        decision = _maxDecision(decision, ConflictDecision.block);
        reasons.add('Đụng lịch thi khác: ${ev.title}.');
      } else if (ev.eventType == 'deadline' || ev.eventType == 'make_up') {
        decision = _maxDecision(decision, ConflictDecision.warn);
        reasons.add('Đụng deadline/sự kiện: ${ev.title}.');
      } else {
        decision = _maxDecision(decision, ConflictDecision.suggest);
        reasons.add('Đụng sự kiện: ${ev.title}.');
      }
    }

    // If the new event itself là exam, nâng mức Block nếu đã có đụng
    if (newEvent.eventType == 'exam' &&
        decision.index < ConflictDecision.block.index) {
      if (reasons.isNotEmpty) {
        decision = ConflictDecision.block;
        reasons.add('Sự kiện mới là lịch thi nên không được trùng.');
      }
    }

    return ConflictResult(decision, reasons);
  }

  ConflictDecision _maxDecision(ConflictDecision a, ConflictDecision b) {
    return a.index >= b.index ? a : b;
  }
}

class DurationRange {
  final DateTime start;
  final DateTime end;

  DurationRange(this.start, this.end);

  factory DurationRange.fromMinutes(
    DateTime date,
    int startMinutes,
    int endMinutes,
  ) {
    final start = ScheduleDisplayUtils.dateTimeAtMinutes(date, startMinutes);
    final end = ScheduleDisplayUtils.dateTimeAtMinutes(date, endMinutes);
    return DurationRange(start, end);
  }
}
