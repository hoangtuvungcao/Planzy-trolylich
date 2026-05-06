import 'dart:convert';

import 'package:demo/core/di/injection_container.dart';
import 'package:demo/core/notifications/notification_bootstrap.dart';
import 'package:demo/core/utils/schedule_display_utils.dart';
import 'package:demo/core/utils/vn_schedule_presets.dart';
import 'package:demo/domain/entities/category.dart';
import 'package:demo/domain/entities/event.dart';
import 'package:demo/domain/entities/fixed_schedule.dart';
import 'package:demo/domain/usecases/event_usecases.dart';
import 'package:demo/domain/usecases/fixed_schedule_usecases.dart';
import 'package:demo/presentation/bloc/timeline_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ListViewTimeline extends StatelessWidget {
  final List<FixedSchedule> schedules;
  final List<Category> categories;
  final DateTime selectedDate;
  final bool embedded;

  const ListViewTimeline({
    super.key,
    required this.schedules,
    required this.categories,
    required this.selectedDate,
    this.embedded = false,
  });

  @override
  Widget build(BuildContext context) {
    final sortedSchedules = _sortByTime(schedules);
    final scheme = Theme.of(context).colorScheme;

    if (sortedSchedules.isEmpty) {
      return Center(
        child: Text(
          'Ngày này chưa có lịch nào',
          style: TextStyle(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    if (embedded) {
      return Column(
        children: sortedSchedules
            .map((schedule) => _buildEventCard(context, schedule))
            .toList(),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 120),
      itemCount: sortedSchedules.length,
      itemBuilder: (context, index) {
        final schedule = sortedSchedules[index];
        return _buildEventCard(context, schedule);
      },
    );
  }

  Widget _buildEventCard(BuildContext context, FixedSchedule schedule) {
    final info = ScheduleDisplayUtils.parse(schedule);
    final startTime = ScheduleDisplayUtils.formatTime(
      schedule.startTimeMinutes,
    );
    final endTime = ScheduleDisplayUtils.formatTime(schedule.endTimeMinutes);
    final durationMinutes = schedule.endTimeMinutes - schedule.startTimeMinutes;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: scheme.surfaceContainerHigh,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _showDetailsSheet(context, schedule),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 8,
                height: 88,
                decoration: BoxDecoration(
                  color: _getColorForCategory(schedule.categoryId),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          info.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: scheme.onSurface,
                          ),
                        ),
                        if (info.eventType != null)
                          _TagChip(
                            label: _eventTypeLabel(info.eventType!),
                            color: scheme.primaryContainer,
                            textColor: scheme.onPrimaryContainer,
                          ),
                        if (info.isDone)
                          _TagChip(
                            label: 'Đã xong',
                            color: scheme.tertiaryContainer,
                            textColor: scheme.onTertiaryContainer,
                          ),
                      ],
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
                        '$startTime - $endTime • ${_formatDuration(durationMinutes)}',
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (schedule.location != null &&
                        schedule.location!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Địa điểm: ${schedule.location}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ),
                    if (schedule.description != null &&
                        schedule.description!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          schedule.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  IconButton(
                    tooltip: 'Sửa nhanh',
                    onPressed: () => _showEditSheet(context, schedule),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: 'Xóa lịch',
                    onPressed: () => _deleteSchedule(context, schedule),
                    icon: Icon(
                      Icons.delete_outline,
                      color: scheme.error,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showDetailsSheet(BuildContext context, FixedSchedule schedule) {
    final info = ScheduleDisplayUtils.parse(schedule);
    final scheme = Theme.of(context).colorScheme;
    return showModalBottomSheet<void>(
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
                const SizedBox(height: 12),
                _InfoLine(
                  label: 'Thời gian',
                  value:
                      '${ScheduleDisplayUtils.formatTime(schedule.startTimeMinutes)} - ${ScheduleDisplayUtils.formatTime(schedule.endTimeMinutes)}',
                ),
                if (schedule.location?.trim().isNotEmpty == true)
                  _InfoLine(
                    label: 'Địa điểm',
                    value: schedule.location!.trim(),
                  ),
                if (schedule.description?.trim().isNotEmpty == true)
                  _InfoLine(
                    label: 'Ghi chú',
                    value: schedule.description!.trim(),
                  ),
                if (schedule.remindMinutesBefore > 0)
                  _InfoLine(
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
                          _showEditSheet(context, schedule);
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Sửa'),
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
                        'Sửa lịch',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (presets.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Khung giờ nhanh',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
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
                        decoration: const InputDecoration(
                          labelText: 'Tiêu đề',
                          border: OutlineInputBorder(),
                        ),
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
                              label: Text(
                                'Bắt đầu ${startTime.format(context)}',
                              ),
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
                              label: Text(
                                'Kết thúc ${endTime.format(context)}',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: locationController,
                        decoration: const InputDecoration(
                          labelText: 'Địa điểm',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Ghi chú',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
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
                              debugPrint('ListView save failed: $error');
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
                          child: isSaving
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
          .where((event) {
            return event.id == info.eventId;
          })
          .cast<EventEntity?>()
          .firstWhere((event) => event != null, orElse: () => null);
      if (sourceEvent == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không tìm thấy dữ liệu event cần sửa.'),
          ),
        );
        return false;
      }

      try {
        final updatedEvent = sourceEvent.copyWith(
          title: title.isEmpty ? sourceEvent.title : title,
          startEpoch: DateTime(
            selectedDate.year,
            selectedDate.month,
            selectedDate.day,
          ).add(Duration(minutes: startMinutes)),
          endEpoch: DateTime(
            selectedDate.year,
            selectedDate.month,
            selectedDate.day,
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

  List<FixedSchedule> _sortByTime(List<FixedSchedule> list) {
    final sorted = [...list];
    sorted.sort((a, b) => a.startTimeMinutes.compareTo(b.startTimeMinutes));
    return sorted;
  }

  String _formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final remainder = minutes % 60;
    if (hours <= 0) {
      return '$remainder phút';
    }
    if (remainder == 0) {
      return '$hours giờ';
    }
    return '$hours giờ $remainder phút';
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

  String _eventTypeLabel(String eventType) {
    return switch (eventType) {
      'exam' => 'Thi',
      'deadline' => 'Deadline',
      'day_off' => 'Nghỉ',
      'make_up' => 'Học bù',
      'overtime' => 'Tăng ca',
      _ => 'Sự kiện',
    };
  }

  Color _getColorForCategory(int categoryId) {
    return ScheduleDisplayUtils.colorForCategory(categories, categoryId);
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;

  const _TagChip({
    required this.label,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final String label;
  final String value;

  const _InfoLine({required this.label, required this.value});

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
