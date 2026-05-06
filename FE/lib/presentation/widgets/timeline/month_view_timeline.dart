import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/notifications/notification_bootstrap.dart';
import '../../../core/utils/schedule_display_utils.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/fixed_schedule.dart';
import '../../../domain/usecases/event_usecases.dart';
import '../../../domain/usecases/fixed_schedule_usecases.dart';
import '../../bloc/timeline_bloc.dart';

class MonthViewTimeline extends StatefulWidget {
  final List<FixedSchedule> schedules;
  final List<Category> categories;
  final DateTime selectedDate;
  final Map<DateTime, List<FixedSchedule>> weeklyCache;
  final ValueChanged<DateTime>? onDateSelected;
  final bool embedded;

  const MonthViewTimeline({
    super.key,
    required this.schedules,
    required this.categories,
    required this.selectedDate,
    this.weeklyCache = const {},
    this.onDateSelected,
    this.embedded = false,
  });

  @override
  State<MonthViewTimeline> createState() => _MonthViewTimelineState();
}

class _MonthViewTimelineState extends State<MonthViewTimeline> {
  late DateTime displayedMonth;

  @override
  void initState() {
    super.initState();
    displayedMonth = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
    );
  }

  @override
  void didUpdateWidget(covariant MonthViewTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate.year != widget.selectedDate.year ||
        oldWidget.selectedDate.month != widget.selectedDate.month) {
      displayedMonth = DateTime(
        widget.selectedDate.year,
        widget.selectedDate.month,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final firstDayOfMonth = DateTime(
      displayedMonth.year,
      displayedMonth.month,
      1,
    );
    final lastDayOfMonth = DateTime(
      displayedMonth.year,
      displayedMonth.month + 1,
      0,
    );
    final daysInMonth = lastDayOfMonth.day;
    final firstWeekday = firstDayOfMonth.weekday;

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewportWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.of(context).size.width;
        final compactCell = viewportWidth / 7 < 68;
        final grid = GridView.builder(
          shrinkWrap: widget.embedded,
          physics: widget.embedded
              ? const NeverScrollableScrollPhysics()
              : null,
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 120),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: compactCell ? 0.82 : 1.02,
          ),
          itemCount: (firstWeekday - 1) + daysInMonth,
          itemBuilder: (context, index) {
            if (index < firstWeekday - 1) {
              return const SizedBox.shrink();
            }

            final dayNumber = index - (firstWeekday - 1) + 1;
            final date = DateTime(
              displayedMonth.year,
              displayedMonth.month,
              dayNumber,
            );

            return _buildDayCell(date, compactCell: compactCell);
          },
        );

        return Column(
          children: [
            _buildMonthHeader(compact: compactCell),
            _buildWeekDayLabels(compact: compactCell),
            if (widget.embedded) grid else Expanded(child: grid),
          ],
        );
      },
    );
  }

  Widget _buildMonthHeader({required bool compact}) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 8, 8, 6),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.75),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            constraints: BoxConstraints.tightFor(
              width: compact ? 36 : 44,
              height: compact ? 36 : 44,
            ),
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              setState(() {
                displayedMonth = DateTime(
                  displayedMonth.year,
                  displayedMonth.month - 1,
                );
              });
            },
          ),
          Expanded(
            child: Text(
              ScheduleDisplayUtils.formatMonthYear(displayedMonth),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 15 : 18,
                fontWeight: FontWeight.bold,
                color: scheme.onSurface,
              ),
            ),
          ),
          IconButton(
            constraints: BoxConstraints.tightFor(
              width: compact ? 36 : 44,
              height: compact ? 36 : 44,
            ),
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              setState(() {
                displayedMonth = DateTime(
                  displayedMonth.year,
                  displayedMonth.month + 1,
                );
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWeekDayLabels({required bool compact}) {
    final scheme = Theme.of(context).colorScheme;
    const days = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: Row(
        children: days.map((day) {
          return Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(vertical: compact ? 6 : 8),
              alignment: Alignment.center,
              child: Text(
                day,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: compact ? 10 : 12,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDayCell(DateTime date, {required bool compactCell}) {
    final scheme = Theme.of(context).colorScheme;
    final key = DateTime(date.year, date.month, date.day);
    final daySchedules = widget.weeklyCache[key] ?? const <FixedSchedule>[];
    final isSelected =
        widget.selectedDate.day == date.day &&
        widget.selectedDate.month == date.month &&
        widget.selectedDate.year == date.year;

    final isToday =
        DateTime.now().day == date.day &&
        DateTime.now().month == date.month &&
        DateTime.now().year == date.year;

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () {
        widget.onDateSelected?.call(date);
        if (daySchedules.isNotEmpty) {
          _showDayDetails(date, daySchedules);
        }
      },
      child: Container(
        margin: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected
                ? scheme.primary
                : isToday
                ? scheme.primary.withValues(alpha: 0.45)
                : scheme.outlineVariant.withValues(alpha: 0.45),
            width: isSelected ? 1.4 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
          color: isSelected
              ? scheme.primaryContainer.withValues(alpha: 0.72)
              : isToday
              ? scheme.primaryContainer.withValues(alpha: 0.42)
              : daySchedules.isNotEmpty
              ? scheme.surfaceContainerLow
              : scheme.surface,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(4),
              child: Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: compactCell ? 12 : 13,
                  fontWeight: FontWeight.w700,
                  color: isSelected || isToday
                      ? scheme.primary
                      : scheme.onSurface,
                ),
              ),
            ),
            Expanded(
              child: compactCell
                  ? _CompactMonthMarkers(
                      schedules: daySchedules,
                      categories: widget.categories,
                    )
                  : SingleChildScrollView(
                      child: Column(
                        children: daySchedules.take(2).map((schedule) {
                          final info = ScheduleDisplayUtils.parse(schedule);
                          final chipColor = _getColorForCategory(
                            schedule.categoryId,
                          );
                          final chipForeground =
                              ScheduleDisplayUtils.foregroundOn(chipColor);
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 2,
                              vertical: 1,
                            ),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: chipColor,
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: [
                                  BoxShadow(
                                    color: chipColor.withValues(alpha: 0.18),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ScheduleDisplayUtils.formatTime(
                                      schedule.startTimeMinutes,
                                    ),
                                    style: TextStyle(
                                      color: chipForeground.withValues(
                                        alpha: 0.76,
                                      ),
                                      fontSize: 8,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    info.title,
                                    style: TextStyle(
                                      color: chipForeground,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
            ),
            if (daySchedules.length > (compactCell ? 3 : 2))
              Padding(
                padding: const EdgeInsets.all(2),
                child: Text(
                  '+${daySchedules.length - (compactCell ? 3 : 2)}',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: scheme.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDayDetails(
    DateTime date,
    List<FixedSchedule> daySchedules,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lịch ngày ${date.day}/${date.month}/${date.year}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: daySchedules.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final schedule = daySchedules[index];
                      final info = ScheduleDisplayUtils.parse(schedule);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          info.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${ScheduleDisplayUtils.formatTime(schedule.startTimeMinutes)} - ${ScheduleDisplayUtils.formatTime(schedule.endTimeMinutes)}'
                          '${schedule.location?.trim().isNotEmpty == true ? ' • ${schedule.location}' : ''}',
                        ),
                        trailing: IconButton(
                          tooltip: 'Xóa lịch',
                          icon: Icon(
                            Icons.delete_outline,
                            color: Theme.of(context).colorScheme.error,
                          ),
                          onPressed: () async {
                            final navigator = Navigator.of(sheetContext);
                            await _deleteSchedule(this.context, schedule);
                            if (!mounted) return;
                            navigator.pop();
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getColorForCategory(int categoryId) {
    return ScheduleDisplayUtils.colorForCategory(widget.categories, categoryId);
  }

  Future<void> _deleteSchedule(
    BuildContext context,
    FixedSchedule schedule,
  ) async {
    final info = ScheduleDisplayUtils.parse(schedule);
    final shouldDelete = await showDialog<bool>(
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
    if (shouldDelete != true || !context.mounted) {
      return;
    }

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
      context.read<TimelineBloc>().add(RefreshTimeline(widget.selectedDate));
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
}

class _CompactMonthMarkers extends StatelessWidget {
  final List<FixedSchedule> schedules;
  final List<Category> categories;

  const _CompactMonthMarkers({
    required this.schedules,
    required this.categories,
  });

  @override
  Widget build(BuildContext context) {
    if (schedules.isEmpty) {
      return const SizedBox.shrink();
    }

    final visibleSchedules = schedules.take(3).toList();
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            for (final schedule in visibleSchedules)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: ScheduleDisplayUtils.colorForCategory(
                    categories,
                    schedule.categoryId,
                  ),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
