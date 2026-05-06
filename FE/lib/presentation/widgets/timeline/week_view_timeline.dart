import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/notifications/notification_bootstrap.dart';
import '../../../core/utils/schedule_display_utils.dart';
import '../../../core/utils/vn_schedule_presets.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/event.dart';
import '../../../domain/entities/fixed_schedule.dart';
import '../../../domain/usecases/event_usecases.dart';
import '../../../domain/usecases/fixed_schedule_usecases.dart';
import '../../bloc/timeline_bloc.dart';

class WeekViewTimeline extends StatelessWidget {
  final List<FixedSchedule> schedules;
  final List<Category> categories;
  final DateTime selectedDate;
  final Map<DateTime, List<FixedSchedule>> weeklyCache;
  final bool embedded;

  const WeekViewTimeline({
    super.key,
    required this.schedules,
    required this.categories,
    required this.selectedDate,
    this.weeklyCache = const {},
    this.embedded = false,
  });

  @override
  Widget build(BuildContext context) {
    final weekStart = selectedDate.subtract(
      Duration(days: selectedDate.weekday - 1),
    );
    final compact = MediaQuery.of(context).size.width < 640;
    final content = Column(
      children: [
        _buildWeekHeader(context, weekStart, compact: compact),
        const SizedBox(height: 12),
        _buildWeekAgenda(context, weekStart),
      ],
    );

    if (embedded) {
      return content;
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 120),
      children: [content],
    );
  }

  Widget _buildWeekHeader(
    BuildContext context,
    DateTime weekStart, {
    required bool compact,
  }) {
    final today = DateTime.now();
    final days = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: List.generate(7, (index) {
        final day = weekStart.add(Duration(days: index));
        final isToday =
            today.day == day.day &&
            today.month == day.month &&
            today.year == day.year;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 2 : 3),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 4,
                vertical: compact ? 7 : 8,
              ),
              decoration: BoxDecoration(
                color: isToday
                    ? scheme.primaryContainer
                    : scheme.surfaceContainerLow,
                border: Border.all(
                  color: isToday
                      ? scheme.primary
                      : scheme.outlineVariant.withValues(alpha: 0.5),
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    days[index],
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: compact ? 11 : 12,
                      color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${day.day}',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: compact ? 12 : 13,
                      color: isToday ? scheme.primary : scheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildWeekAgenda(BuildContext context, DateTime weekStart) {
    final children = <Widget>[];

    for (var index = 0; index < 7; index++) {
      final dayDate = weekStart.add(Duration(days: index));
      final daySchedules = _sortSchedules(_schedulesForDate(dayDate));
      children.add(
        _buildDaySection(
          context,
          dayDate: dayDate,
          schedules: daySchedules,
        ),
      );
      if (index != 6) {
        children.add(const SizedBox(height: 12));
      }
    }

    return Column(children: children);
  }

  Widget _buildDaySection(
    BuildContext context, {
    required DateTime dayDate,
    required List<FixedSchedule> schedules,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final isToday = _isSameDate(dayDate, DateTime.now());

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isToday
              ? scheme.primary.withValues(alpha: 0.5)
              : scheme.outlineVariant.withValues(alpha: 0.32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _weekdayLabel(dayDate.weekday),
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ScheduleDisplayUtils.formatDate(dayDate),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isToday
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${schedules.length} lịch',
                  style: TextStyle(
                    color: isToday
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (schedules.isEmpty)
            Text(
              'Không có lịch trong ngày này.',
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            )
          else
            Column(
              children: [
                for (var index = 0; index < schedules.length; index++) ...[
                  _buildWeekScheduleCard(
                    context,
                    schedule: schedules[index],
                    occurrenceDate: dayDate,
                  ),
                  if (index != schedules.length - 1) const SizedBox(height: 10),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildWeekScheduleCard(
    BuildContext context, {
    required FixedSchedule schedule,
    required DateTime occurrenceDate,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final info = ScheduleDisplayUtils.parse(schedule);
    final color = _getColorForCategory(schedule.categoryId);
    final start = ScheduleDisplayUtils.formatTime(schedule.startTimeMinutes);
    final end = ScheduleDisplayUtils.formatTime(schedule.endTimeMinutes);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showDetailsSheet(context, schedule, occurrenceDate),
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 8,
                height: 80,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.title,
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$start - $end',
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (schedule.location?.trim().isNotEmpty == true) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Địa điểm: ${schedule.location!.trim()}',
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ],
                    if (schedule.description?.trim().isNotEmpty == true) ...[
                      const SizedBox(height: 4),
                      Text(
                        schedule.description!.trim(),
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getColorForCategory(int categoryId) {
    return ScheduleDisplayUtils.colorForCategory(categories, categoryId);
  }

  Future<void> _showDetailsSheet(
    BuildContext context,
    FixedSchedule schedule,
    DateTime occurrenceDate,
  ) async {
    final info = ScheduleDisplayUtils.parse(schedule);
    final scheme = Theme.of(context).colorScheme;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Chạm vào các nút bên dưới để sửa hoặc xóa lịch này.',
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _WeekInfoLine(
                  label: 'Ngày',
                  value: ScheduleDisplayUtils.formatDate(occurrenceDate),
                ),
                _WeekInfoLine(
                  label: 'Thời gian',
                  value:
                      '${ScheduleDisplayUtils.formatTime(schedule.startTimeMinutes)} - ${ScheduleDisplayUtils.formatTime(schedule.endTimeMinutes)}',
                ),
                if (schedule.location?.trim().isNotEmpty == true)
                  _WeekInfoLine(
                    label: 'Địa điểm',
                    value: schedule.location!.trim(),
                  ),
                if (schedule.description?.trim().isNotEmpty == true)
                  _WeekInfoLine(
                    label: 'Ghi chú',
                    value: schedule.description!.trim(),
                  ),
                if (schedule.remindMinutesBefore > 0)
                  _WeekInfoLine(
                    label: 'Nhắc trước',
                    value: _formatReminder(schedule.remindMinutesBefore),
                  ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          _showEditSheet(context, schedule, occurrenceDate);
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Chỉnh sửa'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: scheme.errorContainer,
                          foregroundColor: scheme.onErrorContainer,
                        ),
                        onPressed: () async {
                          Navigator.pop(sheetContext);
                          await _deleteSchedule(context, schedule);
                        },
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Xóa'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showEditSheet(
    BuildContext context,
    FixedSchedule schedule,
    DateTime occurrenceDate,
  ) async {
    final parentContext = context;
    final info = ScheduleDisplayUtils.parse(schedule);
    final presets = VnSchedulePresets.forCategoryType(
      ScheduleDisplayUtils.categoryType(categories, schedule.categoryId),
    );
    final titleController = TextEditingController(text: info.title);
    final locationController = TextEditingController(
      text: schedule.location ?? '',
    );
    final descriptionController = TextEditingController(
      text: schedule.description ?? '',
    );
    var startTime = TimeOfDay(
      hour:
          ScheduleDisplayUtils.normalizeMinutesOfDay(
            schedule.startTimeMinutes,
          ) ~/
          60,
      minute:
          ScheduleDisplayUtils.normalizeMinutesOfDay(
            schedule.startTimeMinutes,
          ) %
          60,
    );
    var endTime = TimeOfDay(
      hour:
          ScheduleDisplayUtils.normalizeMinutesOfDay(schedule.endTimeMinutes) ~/
          60,
      minute:
          ScheduleDisplayUtils.normalizeMinutesOfDay(schedule.endTimeMinutes) %
          60,
    );
    var isSaving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  16 + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sửa lịch trong tuần',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sau khi lưu, giao diện tuần sẽ cập nhật ngay.',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (presets.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: presets.map((preset) {
                            return ActionChip(
                              label: Text(preset.label),
                              onPressed: () {
                                setSheetState(() {
                                  startTime = TimeOfDay(
                                    hour: preset.startHour,
                                    minute: preset.startMinute,
                                  );
                                  endTime = TimeOfDay(
                                    hour: preset.endHour,
                                    minute: preset.endMinute,
                                  );
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 12),
                      TextField(
                        controller: titleController,
                        decoration: const InputDecoration(labelText: 'Tiêu đề'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: startTime,
                                );
                                if (picked != null) {
                                  setSheetState(() => startTime = picked);
                                }
                              },
                              icon: const Icon(Icons.schedule),
                              label: Text('Bắt đầu ${startTime.format(context)}'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: endTime,
                                );
                                if (picked != null) {
                                  setSheetState(() => endTime = picked);
                                }
                              },
                              icon: const Icon(Icons.schedule_send),
                              label: Text('Kết thúc ${endTime.format(context)}'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: locationController,
                        decoration: const InputDecoration(labelText: 'Địa điểm'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(labelText: 'Ghi chú'),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () async {
                            if (isSaving) return;

                            final messenger = ScaffoldMessenger.maybeOf(
                              parentContext,
                            );

                            try {
                              final startMinutes =
                                  startTime.hour * 60 + startTime.minute;
                              final endMinutes =
                                  endTime.hour * 60 + endTime.minute;
                              if (endMinutes <= startMinutes) {
                                messenger?.showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Giờ kết thúc phải sau giờ bắt đầu.',
                                    ),
                                  ),
                                );
                                return;
                              }

                              setSheetState(() {
                                isSaving = true;
                              });

                              final saved = await _saveScheduleEdits(
                                parentContext,
                                schedule: schedule,
                                occurrenceDate: occurrenceDate,
                                title: titleController.text.trim(),
                                location: locationController.text.trim(),
                                description: descriptionController.text.trim(),
                                startMinutes: startMinutes,
                                endMinutes: endMinutes,
                              );
                              if (saved && context.mounted) {
                                Navigator.pop(sheetContext);
                              }
                            } catch (error, stackTrace) {
                              debugPrint('WeekView save failed: $error');
                              debugPrintStack(stackTrace: stackTrace);
                              messenger?.showSnackBar(
                                SnackBar(
                                  content: Text('Lưu thay đổi thất bại: $error'),
                                ),
                              );
                            } finally {
                              if (context.mounted) {
                                setSheetState(() {
                                  isSaving = false;
                                });
                              }
                            }
                          },
                          icon: const Icon(Icons.save_outlined),
                          label: isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                  ),
                                )
                              : const Text('Lưu thay đổi'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<bool> _saveScheduleEdits(
    BuildContext context, {
    required FixedSchedule schedule,
    required DateTime occurrenceDate,
    required String title,
    required String location,
    required String description,
    required int startMinutes,
    required int endMinutes,
  }) async {
    final timelineState = context.read<TimelineBloc>().state;
    final timelineBloc = context.read<TimelineBloc>();
    final messenger = ScaffoldMessenger.maybeOf(context);
    final info = ScheduleDisplayUtils.parse(schedule);

    if (info.isEvent) {
      if (timelineState is! TimelineLoaded || info.eventId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Chưa tìm được event gốc để cập nhật lịch này.'),
          ),
        );
        return false;
      }
      final sourceEvent = timelineState.allEvents
          .where((event) => event.id == info.eventId)
          .cast<EventEntity?>()
          .firstWhere((event) => event != null, orElse: () => null);
      if (sourceEvent == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không tìm thấy dữ liệu event cần sửa.')),
        );
        return false;
      }

      try {
        final updatedEvent = sourceEvent.copyWith(
          title: title.isEmpty ? sourceEvent.title : title,
          startEpoch: DateTime(
            occurrenceDate.year,
            occurrenceDate.month,
            occurrenceDate.day,
          ).add(Duration(minutes: startMinutes)),
          endEpoch: DateTime(
            occurrenceDate.year,
            occurrenceDate.month,
            occurrenceDate.day,
          ).add(Duration(minutes: endMinutes)),
          location: location.isEmpty ? null : location,
          description: description.isEmpty ? null : description,
        );
        await sl<UpdateEvent>()(updatedEvent);
      } catch (error) {
        messenger?.showSnackBar(
          SnackBar(content: Text('Không thể cập nhật lịch: $error')),
        );
        return false;
      }
    } else {
      final targetId = ScheduleDisplayUtils.sourceFixedScheduleId(schedule);
      if (targetId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không tìm thấy ID lịch để cập nhật.')),
        );
        return false;
      }

      try {
        final updatedSchedule = schedule.copyWith(
          id: targetId,
          startTimeMinutes: startMinutes,
          endTimeMinutes: endMinutes,
          location: location.isEmpty ? null : location,
          description: description.isEmpty ? null : description,
          metaData: _updatedMetaData(schedule, title),
        );
        await sl<UpdateFixedSchedule>()(updatedSchedule);
      } catch (error) {
        messenger?.showSnackBar(
          SnackBar(content: Text('Không thể cập nhật lịch: $error')),
        );
        return false;
      }
    }

    await sl<NotificationBootstrap>().syncUpcomingReminders();
    if (!context.mounted) return false;
    timelineBloc.add(RefreshTimeline(selectedDate));
    messenger?.showSnackBar(const SnackBar(content: Text('Đã cập nhật lịch.')));
    return true;
  }

  Future<void> _deleteSchedule(
    BuildContext context,
    FixedSchedule schedule,
  ) async {
    final info = ScheduleDisplayUtils.parse(schedule);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa lịch?'),
        content: Text('Bạn có chắc muốn xóa "${info.title}" không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      if (info.isEvent) {
        final targetId = info.eventId ?? schedule.id;
        if (targetId == null) {
          throw StateError('Không tìm thấy ID sự kiện để xóa.');
        }
        await sl<DeleteEvent>()(targetId);
      } else {
        final targetId = ScheduleDisplayUtils.sourceFixedScheduleId(schedule);
        if (targetId == null) {
          throw StateError('Không tìm thấy ID lịch để xóa.');
        }
        await sl<DeleteFixedSchedule>()(targetId);
      }
      await sl<NotificationBootstrap>().syncUpcomingReminders();
      if (!context.mounted) return;
      context.read<TimelineBloc>().add(RefreshTimeline(selectedDate));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Đã xóa "${info.title}".')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể xóa lịch: $error')),
      );
    }
  }

  String? _updatedMetaData(FixedSchedule schedule, String title) {
    Map<String, dynamic> map = {};
    if (schedule.metaData?.trim().isNotEmpty == true) {
      try {
        map = Map<String, dynamic>.from(jsonDecode(schedule.metaData!));
      } catch (_) {
        map = {};
      }
    }

    if (title.trim().isNotEmpty) {
      final categoryType = ScheduleDisplayUtils.categoryType(
        categories,
        schedule.categoryId,
      );
      if (categoryType == 'study') {
        map['subjectName'] = title.trim();
      } else if (categoryType == 'work') {
        map['jobName'] = title.trim();
      } else {
        map['eventName'] = title.trim();
      }
    }

    return map.isEmpty ? schedule.metaData : jsonEncode(map);
  }

  String _formatReminder(int minutes) {
    if (minutes >= 1440) {
      return '${minutes ~/ 1440} ngày';
    }
    if (minutes >= 60) {
      return '${minutes ~/ 60} giờ';
    }
    return '$minutes phút';
  }

  List<FixedSchedule> _schedulesForDate(DateTime date) {
    final key = DateTime(date.year, date.month, date.day);
    final fromCache = weeklyCache[key];
    if (fromCache != null) return fromCache;
    return schedules.where((s) => s.dayOfWeek == date.weekday).toList();
  }

  List<FixedSchedule> _sortSchedules(List<FixedSchedule> items) {
    final sorted = [...items];
    sorted.sort((a, b) => a.startTimeMinutes.compareTo(b.startTimeMinutes));
    return sorted;
  }

  bool _isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _weekdayLabel(int weekday) {
    return switch (weekday) {
      DateTime.monday => 'Thứ 2',
      DateTime.tuesday => 'Thứ 3',
      DateTime.wednesday => 'Thứ 4',
      DateTime.thursday => 'Thứ 5',
      DateTime.friday => 'Thứ 6',
      DateTime.saturday => 'Thứ 7',
      _ => 'Chủ nhật',
    };
  }
}

class _WeekInfoLine extends StatelessWidget {
  final String label;
  final String value;

  const _WeekInfoLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}
