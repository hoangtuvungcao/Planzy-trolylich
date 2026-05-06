import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/utils/schedule_display_utils.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/fixed_schedule.dart';

class VerticalTimeline extends StatefulWidget {
  final List<FixedSchedule> schedules;
  final List<Category> categories;
  final DateTime selectedDate;
  final bool embedded;

  const VerticalTimeline({
    super.key,
    required this.schedules,
    required this.categories,
    required this.selectedDate,
    this.embedded = false,
  });

  @override
  State<VerticalTimeline> createState() => _VerticalTimelineState();
}

class _VerticalTimelineState extends State<VerticalTimeline> {
  static const int _dayStartMinutes = 6 * 60;
  static const int _dayEndMinutes = 22 * 60;

  Timer? _timer;
  late DateTime _currentTime;

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      setState(() {
        _currentTime = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = [...widget.schedules]
      ..sort((a, b) => a.startTimeMinutes.compareTo(b.startTimeMinutes));
    final currentIndex = _findCurrentIndex(items);
    final nextIndex = _findNextIndex(items);
    final focusGap = _findFocusGap(items);

    if (items.isEmpty) {
      return _EmptyDayCard(selectedDate: widget.selectedDate);
    }

    final content = [
      _DayRhythmCard(
        selectedDate: widget.selectedDate,
        schedules: items,
        currentIndex: currentIndex,
        nextIndex: nextIndex,
        focusGap: focusGap,
        currentTime: _currentTime,
      ),
      const SizedBox(height: 16),
      ..._buildEntries(
        context: context,
        scheme: scheme,
        schedules: items,
        currentIndex: currentIndex,
        nextIndex: nextIndex,
      ),
    ];

    if (widget.embedded) {
      return Column(children: content);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 120),
      children: content,
    );
  }

  List<Widget> _buildEntries({
    required BuildContext context,
    required ColorScheme scheme,
    required List<FixedSchedule> schedules,
    required int currentIndex,
    required int nextIndex,
  }) {
    final children = <Widget>[];
    var previousEnd = _dayStartMinutes;

    for (var index = 0; index < schedules.length; index++) {
      final schedule = schedules[index];
      final gapMinutes = schedule.startTimeMinutes - previousEnd;
      if (gapMinutes >= 30) {
        children.add(
          _GapCard(
            startMinutes: previousEnd,
            endMinutes: schedule.startTimeMinutes,
            isUpcoming: _isToday &&
                _currentTimeMinutes >= previousEnd &&
                _currentTimeMinutes <= schedule.startTimeMinutes,
          ),
        );
        children.add(const SizedBox(height: 12));
      }

      children.add(
        _FlowEventCard(
          schedule: schedule,
          categories: widget.categories,
          selectedDate: widget.selectedDate,
          isCurrent: index == currentIndex,
          isNext: index == nextIndex,
        ),
      );
      if (index != schedules.length - 1) {
        children.add(const SizedBox(height: 12));
      }
      previousEnd = schedule.endTimeMinutes;
    }

    final endGap = _dayEndMinutes - previousEnd;
    if (endGap >= 45) {
      children.add(const SizedBox(height: 12));
      children.add(
        _GapCard(
          startMinutes: previousEnd,
          endMinutes: _dayEndMinutes,
          isUpcoming: _isToday && _currentTimeMinutes >= previousEnd,
        ),
      );
    }

    final totalBusyMinutes = schedules.fold<int>(
      0,
      (sum, item) => sum + item.endTimeMinutes - item.startTimeMinutes,
    );
    final remaining = (_dayEndMinutes - _dayStartMinutes) - totalBusyMinutes;

    children.add(const SizedBox(height: 16));
    children.add(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.28),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: scheme.secondaryContainer,
              foregroundColor: scheme.onSecondaryContainer,
              child: const Icon(Icons.insights_outlined),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tóm tắt hôm nay',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Hôm nay có ${schedules.length} lịch, bận ${_formatDuration(totalBusyMinutes)} và còn trống ${_formatDuration(remaining.clamp(0, 24 * 60))} từ 06:00 đến 22:00.',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return children;
  }

  bool get _isToday {
    return widget.selectedDate.year == _currentTime.year &&
        widget.selectedDate.month == _currentTime.month &&
        widget.selectedDate.day == _currentTime.day;
  }

  int get _currentTimeMinutes => _currentTime.hour * 60 + _currentTime.minute;

  int _findCurrentIndex(List<FixedSchedule> schedules) {
    if (!_isToday) return -1;
    for (var i = 0; i < schedules.length; i++) {
      final item = schedules[i];
      if (_currentTimeMinutes >= item.startTimeMinutes &&
          _currentTimeMinutes < item.endTimeMinutes) {
        return i;
      }
    }
    return -1;
  }

  int _findNextIndex(List<FixedSchedule> schedules) {
    if (_isToday) {
      for (var i = 0; i < schedules.length; i++) {
        if (schedules[i].startTimeMinutes > _currentTimeMinutes) {
          return i;
        }
      }
      return -1;
    }
    return schedules.isEmpty ? -1 : 0;
  }

  _FocusGap? _findFocusGap(List<FixedSchedule> schedules) {
    var cursor = _dayStartMinutes;
    _FocusGap? best;

    for (final item in schedules) {
      final start = item.startTimeMinutes.clamp(_dayStartMinutes, _dayEndMinutes);
      final end = item.endTimeMinutes.clamp(_dayStartMinutes, _dayEndMinutes);
      if (start - cursor >= 45) {
        final candidate = _FocusGap(startMinutes: cursor, endMinutes: start);
        if (best == null || candidate.durationMinutes > best.durationMinutes) {
          best = candidate;
        }
      }
      if (end > cursor) {
        cursor = end;
      }
    }

    if (_dayEndMinutes - cursor >= 45) {
      final candidate = _FocusGap(startMinutes: cursor, endMinutes: _dayEndMinutes);
      if (best == null || candidate.durationMinutes > best.durationMinutes) {
        best = candidate;
      }
    }

    return best;
  }

  static String _formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final remain = minutes % 60;
    if (hours <= 0) return '${remain}p';
    if (remain == 0) return '${hours}h';
    return '${hours}h ${remain}p';
  }
}

class _DayRhythmCard extends StatelessWidget {
  const _DayRhythmCard({
    required this.selectedDate,
    required this.schedules,
    required this.currentIndex,
    required this.nextIndex,
    required this.focusGap,
    required this.currentTime,
  });

  final DateTime selectedDate;
  final List<FixedSchedule> schedules;
  final int currentIndex;
  final int nextIndex;
  final _FocusGap? focusGap;
  final DateTime currentTime;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final current = currentIndex >= 0 ? schedules[currentIndex] : null;
    final next = nextIndex >= 0 ? schedules[nextIndex] : null;
    final headline = current != null
        ? 'Đang diễn ra'
        : next != null
            ? 'Sắp bắt đầu'
            : 'Đã hết lịch hôm nay';
    final mainText = current != null
        ? ScheduleDisplayUtils.parse(current).title
        : next != null
            ? ScheduleDisplayUtils.parse(next).title
            : 'Không còn lịch nào trong hôm nay';
    final supporting = current != null
        ? 'Diễn ra từ ${ScheduleDisplayUtils.formatTime(current.startTimeMinutes)} đến ${ScheduleDisplayUtils.formatTime(current.endTimeMinutes)}'
        : next != null
            ? 'Bắt đầu lúc ${ScheduleDisplayUtils.formatTime(next.startTimeMinutes)}'
            : focusGap != null
                ? 'Khoảng trống dài nhất: ${ScheduleDisplayUtils.formatTime(focusGap!.startMinutes)} - ${ScheduleDisplayUtils.formatTime(focusGap!.endMinutes)}'
                : 'Bạn có thể thêm lịch mới hoặc dành thời gian nghỉ ngơi.';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            scheme.primaryContainer,
            scheme.tertiaryContainer.withValues(alpha: 0.86),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 420,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        ScheduleDisplayUtils.formatDate(selectedDate),
                        style: TextStyle(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      headline,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: scheme.onPrimaryContainer.withValues(alpha: 0.82),
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      mainText,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      supporting,
                      style: TextStyle(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.82),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                width: 230,
                decoration: BoxDecoration(
                  color: scheme.onPrimaryContainer.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.08),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Thông tin nhanh',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 10),
                    _MetricLine(
                      label: 'Bây giờ',
                      value:
                          '${currentTime.hour.toString().padLeft(2, '0')}:${currentTime.minute.toString().padLeft(2, '0')}',
                      color: scheme.onPrimaryContainer,
                    ),
                    const SizedBox(height: 6),
                    _MetricLine(
                      label: 'Tổng lịch',
                      value: '${schedules.length}',
                      color: scheme.onPrimaryContainer,
                    ),
                    const SizedBox(height: 6),
                    _MetricLine(
                      label: 'Trống dài nhất',
                      value: focusGap == null
                          ? 'Không có'
                          : VerticalTimelineStateFormatter.formatDuration(
                              focusGap!.durationMinutes,
                            ),
                      color: scheme.onPrimaryContainer,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FlowEventCard extends StatelessWidget {
  const _FlowEventCard({
    required this.schedule,
    required this.categories,
    required this.selectedDate,
    required this.isCurrent,
    required this.isNext,
  });

  final FixedSchedule schedule;
  final List<Category> categories;
  final DateTime selectedDate;
  final bool isCurrent;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final info = ScheduleDisplayUtils.parse(schedule);
    final palette = _paletteForSchedule(context, schedule, info);
    final durationMinutes = schedule.endTimeMinutes - schedule.startTimeMinutes;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: isCurrent
              ? palette.base.withValues(alpha: 0.42)
              : isNext
                  ? scheme.secondary.withValues(alpha: 0.34)
                  : scheme.outlineVariant.withValues(alpha: 0.24),
          width: isCurrent ? 1.6 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: (isCurrent ? palette.base : scheme.shadow).withValues(
              alpha: isCurrent ? 0.16 : 0.05,
            ),
            blurRadius: isCurrent ? 22 : 14,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 92,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  palette.base.withValues(alpha: 0.18),
                  palette.base.withValues(alpha: 0.06),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(26),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ScheduleDisplayUtils.formatTime(schedule.startTimeMinutes),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: scheme.onSurface,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ScheduleDisplayUtils.formatTime(schedule.endTimeMinutes),
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    VerticalTimelineStateFormatter.formatDuration(durationMinutes),
                    style: TextStyle(
                      color: palette.base,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _StatusChip(
                        icon: isCurrent
                            ? Icons.play_circle_outline
                            : isNext
                                ? Icons.upcoming_outlined
                                : _iconForInfo(schedule, info),
                        label: isCurrent
                            ? 'Đang diễn ra'
                            : isNext
                                ? 'Sắp bắt đầu'
                                : _labelForInfo(schedule, info),
                        background: palette.soft,
                        foreground: palette.base,
                      ),
                      if (info.isDone)
                        _StatusChip(
                          icon: Icons.check_circle_outline,
                          label: 'Đã xong',
                          background: scheme.tertiaryContainer,
                          foreground: scheme.onTertiaryContainer,
                        ),
                      if (info.isOverride)
                        _StatusChip(
                          icon: Icons.layers_outlined,
                          label: 'Ghi đè',
                          background: scheme.secondaryContainer,
                          foreground: scheme.onSecondaryContainer,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    info.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  if (info.subtitle?.trim().isNotEmpty == true) ...[
                    const SizedBox(height: 6),
                    Text(
                      info.subtitle!.trim(),
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (schedule.location?.trim().isNotEmpty == true) ...[
                    const SizedBox(height: 12),
                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      text: schedule.location!.trim(),
                    ),
                  ],
                  if (schedule.description?.trim().isNotEmpty == true) ...[
                    const SizedBox(height: 8),
                    _InfoRow(
                      icon: Icons.notes_outlined,
                      text: schedule.description!.trim(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  _EventPalette _paletteForSchedule(
    BuildContext context,
    FixedSchedule schedule,
    ScheduleDisplayInfo info,
  ) {
    final scheme = Theme.of(context).colorScheme;

    if (info.isEvent) {
      switch (info.eventType) {
        case 'exam':
          return _EventPalette(
            base: const Color(0xFFC9683C),
            soft: const Color(0xFFF8E0D5),
          );
        case 'deadline':
          return _EventPalette(
            base: const Color(0xFFB3475A),
            soft: const Color(0xFFF5DCE1),
          );
        case 'overtime':
          return _EventPalette(
            base: const Color(0xFF8F5D1E),
            soft: const Color(0xFFF5E7D1),
          );
        case 'day_off':
          return _EventPalette(
            base: Colors.blueGrey,
            soft: Colors.blueGrey.shade100,
          );
        case 'make_up':
          return _EventPalette(
            base: Colors.cyan.shade700,
            soft: Colors.cyan.shade100,
          );
        default:
          return _EventPalette(
            base: scheme.tertiary,
            soft: scheme.tertiaryContainer,
          );
      }
    }

    final categoryType = ScheduleDisplayUtils.categoryType(
      categories,
      schedule.categoryId,
    );
    switch (categoryType) {
      case 'study':
        return const _EventPalette(
          base: Color(0xFF2D6A63),
          soft: Color(0xFFDDEFEA),
        );
      case 'work':
        return const _EventPalette(
          base: Color(0xFF805D2C),
          soft: Color(0xFFF6E9D4),
        );
      default:
        final base = ScheduleDisplayUtils.colorForCategory(
          categories,
          schedule.categoryId,
          fallback: scheme.primary,
        );
        return _EventPalette(
          base: base,
          soft: base.withValues(alpha: 0.16),
        );
    }
  }

  IconData _iconForInfo(FixedSchedule schedule, ScheduleDisplayInfo info) {
    if (info.isEvent) {
      switch (info.eventType) {
        case 'exam':
          return Icons.quiz_outlined;
        case 'deadline':
          return Icons.timer_outlined;
        case 'overtime':
          return Icons.work_history_outlined;
        case 'day_off':
          return Icons.beach_access_outlined;
        case 'make_up':
          return Icons.autorenew_outlined;
      }
      return Icons.event_outlined;
    }
    final categoryType = ScheduleDisplayUtils.categoryType(
      categories,
      schedule.categoryId,
    );
    return switch (categoryType) {
      'work' => Icons.work_outline,
      'other' => Icons.person_outline,
      _ => Icons.school_outlined,
    };
  }

  String _labelForInfo(FixedSchedule schedule, ScheduleDisplayInfo info) {
    if (info.isEvent) {
      switch (info.eventType) {
        case 'exam':
          return 'Lịch thi';
        case 'deadline':
          return 'Deadline';
        case 'overtime':
          return 'Tăng ca';
        case 'day_off':
          return 'Nghỉ';
        case 'make_up':
          return 'Học bù';
        default:
          return 'Sự kiện';
      }
    }
    return switch (
      ScheduleDisplayUtils.categoryType(categories, schedule.categoryId)
    ) {
      'study' => 'Lịch học',
      'work' => 'Ca làm',
      _ => 'Việc cá nhân',
    };
  }
}

class _GapCard extends StatelessWidget {
  const _GapCard({
    required this.startMinutes,
    required this.endMinutes,
    required this.isUpcoming,
  });

  final int startMinutes;
  final int endMinutes;
  final bool isUpcoming;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final duration = endMinutes - startMinutes;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isUpcoming
            ? scheme.secondaryContainer.withValues(alpha: 0.7)
            : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isUpcoming
              ? scheme.secondary.withValues(alpha: 0.32)
              : scheme.outlineVariant.withValues(alpha: 0.24),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isUpcoming ? Icons.auto_awesome_outlined : Icons.coffee_outlined,
            color: isUpcoming ? scheme.secondary : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isUpcoming
                  ? 'Khoảng trống tiếp theo ${VerticalTimelineStateFormatter.formatDuration(duration)} • ${ScheduleDisplayUtils.formatTime(startMinutes)} - ${ScheduleDisplayUtils.formatTime(endMinutes)}'
                  : 'Đang trống ${VerticalTimelineStateFormatter.formatDuration(duration)} • ${ScheduleDisplayUtils.formatTime(startMinutes)} - ${ScheduleDisplayUtils.formatTime(endMinutes)}',
              style: TextStyle(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: scheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricLine extends StatelessWidget {
  const _MetricLine({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: color.withValues(alpha: 0.82),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _EmptyDayCard extends StatelessWidget {
  const _EmptyDayCard({required this.selectedDate});

  final DateTime selectedDate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final ultraShortHeight = constraints.maxHeight < 72;
        final shortHeight = constraints.maxHeight < 220;
        final veryShortHeight = constraints.maxHeight < 140;
        final padding = veryShortHeight ? 14.0 : (shortHeight ? 18.0 : 28.0);
        final avatarRadius = veryShortHeight ? 20.0 : (shortHeight ? 24.0 : 30.0);
        final titleStyle = (veryShortHeight
                ? Theme.of(context).textTheme.titleMedium
                : shortHeight
                    ? Theme.of(context).textTheme.titleLarge
                    : Theme.of(context).textTheme.headlineSmall)
            ?.copyWith(fontWeight: FontWeight.w900);

        if (ultraShortHeight) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.event_available_outlined,
                      size: 16,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Ngày ${ScheduleDisplayUtils.formatDate(selectedDate)} chưa có lịch',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Container(
              padding: EdgeInsets.all(padding),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    scheme.primaryContainer,
                    scheme.surfaceContainerLow,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: avatarRadius,
                      backgroundColor: scheme.surface,
                      child: Icon(
                        Icons.auto_awesome_motion_outlined,
                        color: scheme.primary,
                        size: avatarRadius,
                      ),
                    ),
                    SizedBox(height: veryShortHeight ? 8 : 16),
                    Text(
                      'Ngày ${ScheduleDisplayUtils.formatDate(selectedDate)} chưa có lịch',
                      maxLines: veryShortHeight ? 2 : 3,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: titleStyle,
                    ),
                    if (!veryShortHeight) ...[
                      const SizedBox(height: 10),
                      Text(
                        shortHeight
                            ? 'Bạn có thể thêm lịch mới hoặc để trống ngày này để nghỉ ngơi.'
                            : 'Ngày này hiện chưa có lịch nào. Bạn có thể thêm việc cần làm, buổi học mới hoặc giữ trống để nghỉ ngơi.',
                        maxLines: shortHeight ? 2 : 4,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EventPalette {
  const _EventPalette({required this.base, required this.soft});

  final Color base;
  final Color soft;
}

class _FocusGap {
  const _FocusGap({required this.startMinutes, required this.endMinutes});

  final int startMinutes;
  final int endMinutes;

  int get durationMinutes => endMinutes - startMinutes;
}

class VerticalTimelineStateFormatter {
  const VerticalTimelineStateFormatter._();

  static String formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final remain = minutes % 60;
    if (hours <= 0) return '${remain}p';
    if (remain == 0) return '${hours}h';
    return '${hours}h ${remain}p';
  }
}
