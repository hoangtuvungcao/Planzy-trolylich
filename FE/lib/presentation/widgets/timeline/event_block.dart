import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/timeline_bloc.dart';
import '../../../core/utils/schedule_display_utils.dart';
import '../../../domain/entities/fixed_schedule.dart';

class EventBlock extends StatelessWidget {
  final FixedSchedule schedule;

  const EventBlock({super.key, required this.schedule});

  String _formatTime(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return '$h:${m.toString().padLeft(2, '0')}';
  }

  String _formatReminderTime(int minutes) {
    if (minutes < 60) {
      return '$minutes phút';
    } else if (minutes < 1440) {
      return '${minutes ~/ 60} giờ';
    } else {
      return '${minutes ~/ 1440} ngày';
    }
  }

  String _formatRecurrence(String rule) {
    switch (rule.toUpperCase()) {
      case 'DAILY':
        return 'Mỗi ngày';
      case 'WEEKLY':
        return 'Mỗi tuần';
      case 'MONTHLY':
        return 'Mỗi tháng';
      default:
        return rule;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryId = schedule.categoryId;
    IconData iconData = Icons.event;
    String prefix = 'Lịch học';
    bool isEvent = false;
    String? eventType;
    int? eventId;
    bool isOverride = false;
    bool isDone = false;
    Color mainColor;
    Color accentColor;

    // Calculate block height to determine what to display
    final blockHeight =
        ((schedule.endTimeMinutes - schedule.startTimeMinutes) / 60) * 60.0;
    final isCompact = blockHeight < 100.0;

    ColorPair paletteFromCategory(int categoryId) {
      switch (categoryId) {
        case 1:
          return ColorPair(Colors.indigoAccent, Colors.blueAccent);
        case 2:
          return ColorPair(Colors.orange, Colors.amber);
        case 3:
          return ColorPair(Colors.purple, Colors.deepPurpleAccent);
        default:
          return ColorPair(Colors.blueGrey, Colors.teal);
      }
    }

    ColorPair paletteFromEventType(String? type) {
      switch (type) {
        case 'exam':
          return ColorPair(Colors.redAccent, Colors.deepOrange);
        case 'deadline':
          return ColorPair(Colors.pinkAccent, Colors.purpleAccent);
        case 'day_off':
          return ColorPair(Colors.blueGrey, Colors.grey);
        case 'make_up':
          // Avoid confusion with "Học" category (indigo)
          return ColorPair(Colors.cyan, Colors.teal);
        case 'overtime':
          return ColorPair(Colors.orangeAccent, Colors.amber);
        default:
          return ColorPair(Colors.teal, Colors.greenAccent);
      }
    }

    ColorPair palette = paletteFromCategory(categoryId);

    String title = '$prefix ${schedule.id ?? "Mới"}';
    String? subTitle;

    if (schedule.metaData != null && schedule.metaData!.isNotEmpty) {
      try {
        final map = jsonDecode(schedule.metaData!) as Map<String, dynamic>;
        if (map['kind'] == 'event') {
          isEvent = true;
          eventId = map['eventId'] as int?;
          eventType = map['eventType'] as String?;
          isOverride = map['isOverride'] == true;
          isDone = map['isDone'] == true;
          title = map['eventTitle'] as String? ?? title;
          palette = paletteFromEventType(eventType);
        } else if (categoryId == 1) {
          title = map['subjectName'] as String? ?? title;
          subTitle = map['teacherName'] as String?;
        } else if (categoryId == 2) {
          title = map['jobName'] as String? ?? title;
          subTitle = map['salary'] as String?;
        } else {
          title = map['eventName'] as String? ?? title;
        }
      } catch (e) {
        // ignore JSON errors
      }
    }

    if (isEvent) {
      prefix = 'Sự kiện';
      iconData = switch (eventType) {
        'exam' => Icons.quiz,
        'deadline' => Icons.timer,
        'day_off' => Icons.beach_access,
        'make_up' => Icons.autorenew,
        'overtime' => Icons.work_history,
        _ => Icons.event,
      };
    } else {
      if (categoryId == 1) {
        prefix = 'Lịch học';
        iconData = Icons.menu_book;
      } else if (categoryId == 2) {
        prefix = 'Làm việc';
        iconData = Icons.work;
      } else if (categoryId == 3) {
        prefix = 'Cá nhân';
        iconData = Icons.person;
      }
    }

    mainColor = palette.primary;
    accentColor = palette.secondary;

    return GestureDetector(
      onTap: () => _showDetailDialog(
        context,
        title,
        prefix,
        iconData,
        isEvent,
        eventType,
        isOverride,
        isDone,
        subTitle,
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 4, right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              mainColor.withValues(alpha: 0.92),
              accentColor.withValues(alpha: 0.82),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.18),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: mainColor.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(iconData, size: 12, color: Colors.white),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: isDone ? 0.6 : 1.0),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      decoration: isDone ? TextDecoration.lineThrough : null,
                      decorationColor: Colors.white70,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isEvent && eventType != null)
                  _Badge(
                    label: _getEventTypeName(eventType),
                    color: Colors.white.withValues(alpha: 0.12),
                    textColor: Colors.white,
                  ),
                if (isEvent && eventId != null)
                  InkWell(
                    onTap: () {
                      context.read<TimelineBloc>().add(
                        ToggleEventComplete(eventId!, isDone: !isDone),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 4),
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: isDone
                            ? Colors.green.withValues(alpha: 0.3)
                            : Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Icon(
                        isDone ? Icons.check_circle : Icons.check_circle_outline,
                        size: 16,
                        color: isDone ? Colors.greenAccent : Colors.white70,
                      ),
                    ),
                  ),
                InkWell(
                  onTap: () {
                    final timelineBloc = context.read<TimelineBloc>();
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Xóa lịch?'),
                        content: const Text(
                          'Bạn có chắc chắn muốn xóa lịch này không?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Hủy'),
                          ),
                          TextButton(
                            onPressed: () {
                              if (isEvent) {
                                final targetId = eventId ?? schedule.id;
                                if (targetId != null) {
                                  timelineBloc.add(DeleteEventEntry(targetId));
                                }
                              } else if (ScheduleDisplayUtils.sourceFixedScheduleId(schedule) != null) {
                                timelineBloc.add(
                                  DeleteScheduleEvent(
                                    ScheduleDisplayUtils.sourceFixedScheduleId(
                                      schedule,
                                    )!,
                                  ),
                                );
                              }
                              Navigator.pop(ctx);
                            },
                            child: const Text(
                              'Xóa',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Icon(
                    Icons.close,
                    size: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
            Flexible(
              child: Text(
                '${_formatTime(schedule.startTimeMinutes)} • ${_formatTime(schedule.endTimeMinutes)}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.92),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                  shadows: const [
                    Shadow(
                      color: Colors.black26,
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (!isCompact && subTitle != null && subTitle.isNotEmpty)
              Flexible(
                child: Text(
                  'Giáo viên / Lương:\n$subTitle',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (!isCompact && isEvent && eventType != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'Loại: ${_getEventTypeName(eventType)}${isOverride ? ' (ghi đè)' : ''}${isDone ? ' - xong' : ''}',
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (!isCompact &&
                schedule.location != null &&
                schedule.location!.isNotEmpty) ...[
              const Spacer(),
              Flexible(
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 12,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        schedule.location!,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 11,
                          shadows: const [
                            Shadow(
                              color: Colors.black26,
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getEventTypeName(String type) {
    switch (type) {
      case 'exam': return 'THI';
      case 'deadline': return 'DEADLINE';
      case 'day_off': return 'NGHỈ';
      case 'make_up': return 'HỌC BÙ';
      case 'overtime': return 'TĂNG CA';
      default: return 'SỰ KIỆN';
    }
  }

  void _showDetailDialog(
    BuildContext context,
    String title,
    String prefix,
    IconData iconData,
    bool isEvent,
    String? eventType,
    bool isOverride,
    bool isDone,
    String? subTitle,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(iconData),
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Thời gian: ${_formatTime(schedule.startTimeMinutes)} - ${_formatTime(schedule.endTimeMinutes)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              if (schedule.location != null &&
                  schedule.location!.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(Icons.location_on, size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(schedule.location!)),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              // NEW: Description/Notes
              if (schedule.description != null &&
                  schedule.description!.isNotEmpty) ...[
                Text(
                  'Ghi chú:',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    schedule.description!,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              // NEW: Reminders
              if (schedule.remindMinutesBefore > 0) ...[
                Row(
                  children: [
                    Icon(Icons.notifications, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Nhắc nhở: ${_formatReminderTime(schedule.remindMinutesBefore)} trước',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              // NEW: Recurrence
              if (schedule.recurrenceRule != null &&
                  schedule.recurrenceRule!.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(Icons.repeat, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Lặp lại: ${_formatRecurrence(schedule.recurrenceRule!)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              if (subTitle != null && subTitle.isNotEmpty) ...[
                Text(
                  'Giáo viên / Lương:',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(subTitle, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 8),
              ],
              if (isEvent && eventType != null) ...[
                Text(
                  'Loại: ${_getEventTypeName(eventType)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                if (isOverride || isDone) ...[
                  const SizedBox(height: 4),
                  if (isOverride)
                    const Text(
                      '📌 Ghi đè lịch cứng',
                      style: TextStyle(fontSize: 12),
                    ),
                  if (isDone)
                    const Text(
                      '✓ Đã hoàn thành',
                      style: TextStyle(fontSize: 12),
                    ),
                ],
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }
}

class ColorPair {
  final Color primary;
  final Color secondary;
  const ColorPair(this.primary, this.secondary);
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;
  const _Badge({
    required this.label,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24, width: 0.5),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontSize: 9,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
