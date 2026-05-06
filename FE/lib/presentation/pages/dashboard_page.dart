import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/insights/schedule_insight_service.dart';
import '../../core/utils/schedule_display_utils.dart';
import '../bloc/timeline_bloc.dart';
import 'quick_add_page.dart';
import 'search_page.dart';

class DashboardPage extends StatelessWidget {
  final int focusDays;
  final String? focusTitle;

  const DashboardPage({super.key, this.focusDays = 0, this.focusTitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(focusTitle ?? 'Tổng quan lịch')),
      body: DashboardContent(focusDays: focusDays, focusTitle: focusTitle),
    );
  }
}

class DashboardContent extends StatelessWidget {
  final int focusDays;
  final String? focusTitle;

  const DashboardContent({super.key, this.focusDays = 0, this.focusTitle});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<TimelineBloc, TimelineState>(
      builder: (context, state) {
        if (state is TimelineLoading || state is TimelineInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is! TimelineLoaded) {
          return const Center(child: Text('Không có dữ liệu để thống kê'));
        }

        final List<ScheduleOccurrence> occurrences = state.occurrences.cast<ScheduleOccurrence>();
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final weekEnd = today.add(const Duration(days: 7));
        final monthEnd = today.add(const Duration(days: 30));
        final upcomingWeek = occurrences
            .where(
              (item) =>
                  !item.start.isBefore(today) && item.start.isBefore(weekEnd),
            )
            .toList();
        final upcomingMonth = occurrences
            .where(
              (item) =>
                  !item.start.isBefore(today) &&
                  item.start.isBefore(monthEnd),
            )
            .toList();
        final todayItems = occurrences
            .where((item) => _sameDay(item.date, today))
            .toList();
        final eventItems = occurrences
            .where((item) => ScheduleDisplayUtils.parse(item.schedule).isEvent)
            .toList();
        final completedItems = eventItems
            .where((item) => ScheduleDisplayUtils.parse(item.schedule).isDone)
            .length;
        final completionRate = eventItems.isEmpty
            ? 0
            : ((completedItems / eventItems.length) * 100).round();
        final upcomingDeadlines = upcomingWeek
            .where(
              (item) =>
                  ScheduleDisplayUtils.parse(item.schedule).eventType ==
                  'deadline',
            )
            .toList();
        final upcomingExams = upcomingMonth
            .where(
              (item) =>
                  ScheduleDisplayUtils.parse(item.schedule).eventType == 'exam',
            )
            .toList();
        final pendingEvents = eventItems
            .where((item) => !ScheduleDisplayUtils.parse(item.schedule).isDone)
            .toList();
        final busiest = _findBusiestDay(occurrences);
        final bestSlot = ScheduleInsightService.findBestFocusSlot(
          occurrences,
          today,
          searchDays: 7,
          minDurationMinutes: 90,
        );
        final topSlots = ScheduleInsightService.findTopFocusSlots(
          occurrences,
          today,
          searchDays: 7,
          minDurationMinutes: 60,
          topN: 5,
        );
        final lightestDay = ScheduleInsightService.findLightestDay(
          occurrences,
          today,
          days: 7,
        );
        final nextThreeSlots = <FreeSlotSuggestion>[
          for (var offset = 0; offset < 7; offset++)
            ...ScheduleInsightService.findFreeSlotsForDate(
              occurrences,
              DateTime(today.year, today.month, today.day + offset),
              minDurationMinutes: 60,
              referenceDate: today,
            ),
        ]..sort((a, b) => b.score.compareTo(a.score));
        final topThreeSlots = nextThreeSlots.take(3).toList();

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1280),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        scheme.primaryContainer,
                        scheme.tertiaryContainer.withValues(alpha: 0.9),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        focusTitle ?? 'Thao tác nhanh.',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: scheme.onPrimaryContainer,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        focusDays > 0
                            ? 'Chế độ tập trung đang ưu tiên $focusDays ngày sắp tới để bạn chốt việc nhanh hơn.'
                            : 'Chọn một thao tác nhanh bên dưới để bắt đầu.',
                        style: TextStyle(
                          color: scheme.onPrimaryContainer.withValues(
                            alpha: 0.82,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FilledButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => BlocProvider.value(
                                    value: context.read<TimelineBloc>(),
                                    child: const SearchPage(
                                      initialTitle: 'Deadline sắp tới',
                                      initialEventType: 'deadline',
                                      initialRangeDays: 7,
                                    ),
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.timer_outlined),
                            label: const Text('Deadline 7 ngày'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => BlocProvider.value(
                                    value: context.read<TimelineBloc>(),
                                    child: const SearchPage(
                                      initialTitle: 'Lịch thi tháng này',
                                      initialEventType: 'exam',
                                      initialRangeDays: 30,
                                    ),
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.quiz_outlined),
                            label: const Text('Lịch thi'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  fullscreenDialog: true,
                                  builder: (_) => BlocProvider.value(
                                    value: context.read<TimelineBloc>(),
                                    child: const QuickAddPage(),
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.add_circle_outline),
                            label: const Text('Thêm mục mới'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _MetricCard(
                      title: 'Hôm nay',
                      value: '${todayItems.length}',
                      subtitle: 'Lịch trong ngày',
                      icon: Icons.today_outlined,
                    ),
                    _MetricCard(
                      title: '7 ngày tới',
                      value: '${upcomingWeek.length}',
                      subtitle: 'Mục sắp diễn ra',
                      icon: Icons.upcoming_outlined,
                    ),
                    _MetricCard(
                      title: 'Deadline',
                      value: '${upcomingDeadlines.length}',
                      subtitle: 'Trong 7 ngày tới',
                      icon: Icons.flag_outlined,
                    ),
                    _MetricCard(
                      title: 'Hoàn thành',
                      value: '$completionRate%',
                      subtitle: '$completedItems/${eventItems.length} sự kiện',
                      icon: Icons.check_circle_outline,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 680;
                    final cardWidth = wide
                        ? (constraints.maxWidth - 12) / 2
                        : constraints.maxWidth;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: cardWidth,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.auto_awesome,
                                        size: 20,
                                        color: scheme.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Khe trống vàng',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(fontWeight: FontWeight.w800),
                                      ),
                                      const Spacer(),
                                      if (bestSlot != null)
                                        _QualityBadge(quality: bestSlot.quality),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  if (bestSlot == null) ...[
                                    Text(
                                      'Chưa có khe 90 phút',
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall
                                          ?.copyWith(fontWeight: FontWeight.w900),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Tự quét 7 ngày tới để tìm khoảng học sâu hoặc xử lý việc tốt nhất.',
                                      style: TextStyle(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ] else ...[
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.baseline,
                                      textBaseline: TextBaseline.alphabetic,
                                      children: [
                                        Text(
                                          bestSlot.durationLabel,
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineSmall
                                              ?.copyWith(fontWeight: FontWeight.w900),
                                        ),
                                        const SizedBox(width: 8),
                                        Icon(
                                          bestSlot.timeOfDayIcon,
                                          size: 18,
                                          color: scheme.primary,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          bestSlot.timeOfDayLabel,
                                          style: TextStyle(
                                            color: scheme.primary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.calendar_today_outlined,
                                          size: 14,
                                          color: scheme.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          bestSlot.dayLabel(today),
                                          style: TextStyle(
                                            color: scheme.onSurfaceVariant,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Icon(
                                          Icons.schedule_outlined,
                                          size: 14,
                                          color: scheme.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${ScheduleDisplayUtils.formatTime(bestSlot.startMinutes)} – ${ScheduleDisplayUtils.formatTime(bestSlot.endMinutes)}',
                                          style: TextStyle(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    // Duration bar
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: (bestSlot.durationMinutes / 180).clamp(0.0, 1.0),
                                        minHeight: 6,
                                        backgroundColor: scheme.surfaceContainerHighest,
                                        color: _qualityColor(bestSlot.quality, scheme),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    // Top 3 slots preview
                                    if (topSlots.length > 1) ...[
                                      const Divider(height: 20),
                                      Text(
                                        'Còn ${topSlots.length - 1} khe khác',
                                        style: TextStyle(
                                          color: scheme.onSurfaceVariant,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      ...topSlots.skip(1).take(2).map((s) => Padding(
                                        padding: const EdgeInsets.only(bottom: 4),
                                        child: Row(
                                          children: [
                                            _QualityDot(quality: s.quality),
                                            const SizedBox(width: 6),
                                            Text(
                                              '${s.dayLabel(today)} · ${s.durationLabel}',
                                              style: TextStyle(
                                                color: scheme.onSurfaceVariant,
                                                fontSize: 12,
                                              ),
                                            ),
                                            const Spacer(),
                                            Text(
                                              ScheduleDisplayUtils.formatTime(s.startMinutes),
                                              style: TextStyle(
                                                color: scheme.onSurfaceVariant,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )),
                                    ],
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Radar tải lịch',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    lightestDay == null
                                        ? 'Chưa có dữ liệu'
                                        : ScheduleInsightService.workloadLabel(
                                            lightestDay.busyMinutes,
                                          ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.w900),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    lightestDay == null
                                        ? 'Ngày nhẹ nhất sẽ hiện ở đây khi lịch đã có đủ dữ liệu.'
                                        : '${ScheduleDisplayUtils.formatDate(lightestDay.date)} • ${lightestDay.itemCount} mục',
                                    style: TextStyle(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 680;
                    final cardWidth = wide
                        ? (constraints.maxWidth - 12) / 2
                        : constraints.maxWidth;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: cardWidth,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Ngày bận nhất',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    busiest == null
                                        ? 'Chưa có dữ liệu'
                                        : ScheduleDisplayUtils.formatDate(
                                            busiest.$1,
                                          ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.w900),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    busiest == null
                                        ? 'Hãy thêm lịch để hệ thống tính tải công việc.'
                                        : '${busiest.$2} mục trong ngày',
                                    style: TextStyle(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Cần xử lý',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    '${pendingEvents.length}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.w900),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Sự kiện chưa hoàn thành',
                                    style: TextStyle(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                Text(
                  'Khoảng trống đề xuất',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                if (topThreeSlots.isEmpty)
                  const Card(
                    child: ListTile(
                      title: Text(
                        'Chưa tìm thấy khoảng trống phù hợp trong 7 ngày tới',
                      ),
                    ),
                  )
                else
                  ...topThreeSlots.map(
                    (slot) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _qualityColor(slot.quality, scheme).withValues(alpha: 0.15),
                          child: Icon(
                            slot.timeOfDayIcon,
                            color: _qualityColor(slot.quality, scheme),
                            size: 20,
                          ),
                        ),
                        title: Row(
                          children: [
                            Text('${slot.durationLabel} tập trung'),
                            const SizedBox(width: 8),
                            _QualityDot(quality: slot.quality),
                            const SizedBox(width: 4),
                            Text(
                              slot.qualityLabel,
                              style: TextStyle(
                                fontSize: 11,
                                color: _qualityColor(slot.quality, scheme),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          '${slot.dayLabel(today)} · ${slot.timeOfDayLabel} · ${ScheduleDisplayUtils.formatTime(slot.startMinutes)} – ${ScheduleDisplayUtils.formatTime(slot.endMinutes)}',
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 18),
                Text(
                  'Cần chú ý',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                if (upcomingDeadlines.isEmpty && upcomingExams.isEmpty)
                  const Card(
                    child: ListTile(
                      title: Text(
                        '7 ngày tới chưa có deadline hoặc lịch thi nổi bật',
                      ),
                    ),
                  )
                else ...[
                  ...upcomingDeadlines.take(3).map(
                        (item) => _PriorityTile(
                          icon: Icons.timer_outlined,
                          title: ScheduleDisplayUtils.parse(item.schedule).title,
                          subtitle:
                              '${ScheduleDisplayUtils.formatDate(item.date)} • ${ScheduleDisplayUtils.formatTime(item.schedule.startTimeMinutes)}',
                          tone: scheme.errorContainer,
                          foreground: scheme.onErrorContainer,
                        ),
                      ),
                  ...upcomingExams.take(3).map(
                        (item) => _PriorityTile(
                          icon: Icons.school_outlined,
                          title: ScheduleDisplayUtils.parse(item.schedule).title,
                          subtitle:
                              '${ScheduleDisplayUtils.formatDate(item.date)} • ${ScheduleDisplayUtils.formatTime(item.schedule.startTimeMinutes)}',
                          tone: scheme.secondaryContainer,
                          foreground: scheme.onSecondaryContainer,
                        ),
                      ),
                ],
                const SizedBox(height: 18),
                Text(
                  'Sắp tới',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                if (upcomingWeek.isEmpty)
                  const Card(
                    child: ListTile(
                      title: Text('7 ngày tới chưa có lịch nổi bật'),
                    ),
                  )
                else
                  ...upcomingWeek.take(8).map((item) {
                    final info = ScheduleDisplayUtils.parse(item.schedule);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: _tileColor(
                            context,
                            info.eventType,
                            item.schedule.categoryId,
                          ).withValues(alpha: 0.16),
                          child: Icon(
                            _tileIcon(info.eventType, item.schedule.categoryId),
                            color: _tileColor(context, info.eventType, item.schedule.categoryId),
                          ),
                        ),
                        title: Text(info.title),
                        subtitle: Text(
                          '${ScheduleDisplayUtils.formatDate(item.date)} • '
                          '${ScheduleDisplayUtils.formatTime(item.schedule.startTimeMinutes)}'
                          '${item.schedule.location?.trim().isNotEmpty == true ? ' • ${item.schedule.location}' : ''}',
                        ),
                        trailing: info.isDone
                            ? Icon(
                                Icons.check_circle,
                                color: Theme.of(context).colorScheme.tertiary,
                              )
                            : null,
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  (DateTime, int)? _findBusiestDay(List<ScheduleOccurrence> occurrences) {
    if (occurrences.isEmpty) return null;
    final counts = <DateTime, int>{};
    for (final occurrence in occurrences) {
      final key = DateTime(
        occurrence.date.year,
        occurrence.date.month,
        occurrence.date.day,
      );
      counts.update(key, (value) => value + 1, ifAbsent: () => 1);
    }
    final entry = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return (entry.key, entry.value);
  }

  IconData _tileIcon(String? eventType, int? categoryId) {
    if (eventType != null) {
      switch (eventType) {
        case 'deadline': return Icons.timer_outlined;
        case 'exam': return Icons.quiz_outlined;
        case 'overtime': return Icons.work_history_outlined;
        case 'day_off': return Icons.beach_access_outlined;
        case 'make_up': return Icons.autorenew_outlined;
      }
    }
    if (categoryId != null) {
      if (categoryId == 1) return Icons.menu_book_outlined;
      if (categoryId == 2) return Icons.work_outline;
      if (categoryId == 3) return Icons.person_outline;
    }
    return Icons.event_note_outlined;
  }

  Color _tileColor(BuildContext context, String? eventType, int? categoryId) {
    final scheme = Theme.of(context).colorScheme;
    if (eventType != null) {
      switch (eventType) {
        case 'deadline': return scheme.error;
        case 'exam': return scheme.secondary;
        case 'overtime': return scheme.tertiary;
        case 'day_off': return Colors.blueGrey;
        case 'make_up': return Colors.cyan;
      }
    }
    if (categoryId != null) {
      if (categoryId == 1) return Colors.indigo;
      if (categoryId == 2) return Colors.orange;
      if (categoryId == 3) return Colors.purple;
    }
    return scheme.primary;
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 170,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: scheme.primary),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(subtitle, style: TextStyle(color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityTile extends StatelessWidget {
  const _PriorityTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.foreground,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color tone;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tone,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Icon(icon, color: foreground),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: TextStyle(color: foreground)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Color _qualityColor(SlotQuality quality, ColorScheme scheme) {
  switch (quality) {
    case SlotQuality.gold:
      return const Color(0xFFFFB300); // Amber 700
    case SlotQuality.silver:
      return const Color(0xFF78909C); // Blue Grey 400
    case SlotQuality.bronze:
      return const Color(0xFF8D6E63); // Brown 400
  }
}

class _QualityBadge extends StatelessWidget {
  const _QualityBadge({required this.quality});
  final SlotQuality quality;

  @override
  Widget build(BuildContext context) {
    final color = _qualityColor(quality, Theme.of(context).colorScheme);
    final label = switch (quality) {
      SlotQuality.gold => 'Vàng',
      SlotQuality.silver => 'Bạc',
      SlotQuality.bronze => 'Đồng',
    };
    final icon = switch (quality) {
      SlotQuality.gold => Icons.workspace_premium,
      SlotQuality.silver => Icons.verified,
      SlotQuality.bronze => Icons.check_circle_outline,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _QualityDot extends StatelessWidget {
  const _QualityDot({required this.quality});
  final SlotQuality quality;

  @override
  Widget build(BuildContext context) {
    final color = _qualityColor(quality, Theme.of(context).colorScheme);
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
