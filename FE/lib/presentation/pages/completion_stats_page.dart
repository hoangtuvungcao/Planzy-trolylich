import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/timeline_bloc.dart';
import '../../core/utils/schedule_display_utils.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fixed_schedule.dart';

class CompletionStatsPage extends StatefulWidget {
  const CompletionStatsPage({super.key});

  @override
  State<CompletionStatsPage> createState() => _CompletionStatsPageState();
}

class _CompletionStatsPageState extends State<CompletionStatsPage> {
  String _selectedFilter = 'week';

  List<_EventItem> _filterEvents(List<_EventItem> events) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    return events.where((e) {
      final eDate = DateTime(e.date.year, e.date.month, e.date.day);
      if (_selectedFilter == 'today') {
        return eDate.isAtSameMomentAs(today);
      } else if (_selectedFilter == 'week') {
        final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        return !eDate.isBefore(startOfWeek) && !eDate.isAfter(endOfWeek);
      } else if (_selectedFilter == 'month') {
        return eDate.year == today.year && eDate.month == today.month;
      }
      return true; // 'all'
    }).toList();
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          _buildFilterChip('today', 'Hôm nay'),
          const SizedBox(width: 8),
          _buildFilterChip('week', 'Tuần này'),
          const SizedBox(width: 8),
          _buildFilterChip('month', 'Tháng này'),
          const SizedBox(width: 8),
          _buildFilterChip('all', 'Kỳ học'),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final isSelected = _selectedFilter == value;
    final color = Theme.of(context).colorScheme.primary;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: color.withValues(alpha: 0.2),
      labelStyle: TextStyle(
        color: isSelected ? color : Colors.grey[700],
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      onSelected: (selected) {
        if (selected) {
          setState(() => _selectedFilter = value);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thống kê hoàn thành'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final state = context.read<TimelineBloc>().state;
              if (state is TimelineLoaded) {
                context.read<TimelineBloc>().add(RefreshTimeline(state.selectedDate));
              }
            },
          ),
        ],
      ),
      body: BlocBuilder<TimelineBloc, TimelineState>(
        builder: (context, state) {
          if (state is TimelineLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is TimelineError) {
            return Center(child: Text('Lỗi: ${state.message}'));
          }

          if (state is! TimelineLoaded) {
            return const Center(child: Text('Chưa có dữ liệu'));
          }

          final List<ScheduleOccurrence> occurrences = state.occurrences.cast<ScheduleOccurrence>();
          final allExtractedEvents = _extractEvents(occurrences, state.categories);
          final events = _filterEvents(allExtractedEvents);
          final stats = _calculateStats(events);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFilterChips(),
                _buildSummaryCards(stats),
                const SizedBox(height: 24),
                _buildProgressSection(stats),
                const SizedBox(height: 24),
                if (stats.expectedIncome > 0 || stats.earnedIncome > 0) ...[
                  _buildIncomeSection(stats),
                  const SizedBox(height: 24),
                ],
                _buildCategoryBreakdown(events),
                const SizedBox(height: 24),
                _buildRecentCompletedList(events, context),
                const SizedBox(height: 24),
                _buildPendingList(events, context),
              ],
            ),
          );
        },
      ),
    );
  }

  List<_EventItem> _extractEvents(List<ScheduleOccurrence> occurrences, List<Category> categories) {
    final events = <_EventItem>[];
    for (final occ in occurrences) {
      final info = ScheduleDisplayUtils.parse(occ.schedule);
      
      int? hourlyWage;
      try {
        if (occ.schedule.metaData != null) {
          final map = jsonDecode(occ.schedule.metaData!) as Map;
          
          if (map['rawMeta'] != null && map['rawMeta'] is String) {
            final rawMap = jsonDecode(map['rawMeta'] as String) as Map;
            hourlyWage = rawMap['hourlyWage'] as int?;
          } else {
            hourlyWage = map['hourlyWage'] as int?;
          }
        }
      } catch (_) {}

      final durationHours = (occ.schedule.endTimeMinutes - occ.schedule.startTimeMinutes) / 60.0;

      if (info.isEvent && info.eventId != null) {
        events.add(_EventItem(
          id: info.eventId!,
          title: info.title,
          eventType: info.eventType ?? 'other',
          isDone: info.isDone,
          date: occ.date,
          categoryId: occ.schedule.categoryId,
          originalSchedule: null,
          hourlyWage: hourlyWage,
          durationHours: durationHours,
        ));
      } else if (!info.isEvent && occ.schedule.id != null) {
        final categoryType = ScheduleDisplayUtils.categoryType(categories, occ.schedule.categoryId);
        events.add(_EventItem(
          id: occ.schedule.id!,
          title: info.title,
          eventType: categoryType ?? 'other',
          isDone: false,
          date: occ.date,
          categoryId: occ.schedule.categoryId,
          originalSchedule: occ.schedule,
          hourlyWage: hourlyWage,
          durationHours: durationHours,
        ));
      }
    }
    return events;
  }

  _CompletionStats _calculateStats(List<_EventItem> events) {
    final total = events.length;
    final completed = events.where((e) => e.isDone).length;
    final pending = total - completed;
    final completionRate = total > 0 ? (completed / total * 100).round() : 0;

    final byType = <String, _TypeStats>{};
    int expectedIncome = 0;
    int earnedIncome = 0;

    for (final event in events) {
      byType.putIfAbsent(event.eventType, () => _TypeStats(0, 0));
      final current = byType[event.eventType]!;
      byType[event.eventType] = _TypeStats(
        current.total + 1,
        current.completed + (event.isDone ? 1 : 0),
      );

      if (event.hourlyWage != null && event.durationHours > 0) {
        final income = (event.hourlyWage! * event.durationHours).round();
        if (event.isDone) {
          earnedIncome += income;
        } else {
          expectedIncome += income;
        }
      }
    }

    return _CompletionStats(
      total: total,
      completed: completed,
      pending: pending,
      completionRate: completionRate,
      byType: byType,
      expectedIncome: expectedIncome,
      earnedIncome: earnedIncome,
    );
  }

  Widget _buildSummaryCards(_CompletionStats stats) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            title: 'Tổng sự kiện',
            value: stats.total.toString(),
            icon: Icons.event_note,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            title: 'Hoàn thành',
            value: stats.completed.toString(),
            icon: Icons.check_circle,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            title: 'Chưa xong',
            value: stats.pending.toString(),
            icon: Icons.pending_actions,
            color: Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressSection(_CompletionStats stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.trending_up, color: Colors.purple),
                const SizedBox(width: 8),
                Text(
                  'Tỷ lệ hoàn thành',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: stats.total > 0 ? stats.completed / stats.total : 0,
                    minHeight: 12,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      stats.completionRate >= 80
                          ? Colors.green
                          : stats.completionRate >= 50
                              ? Colors.orange
                              : Colors.red,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  '${stats.completionRate}%',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _getMotivationalMessage(stats.completionRate),
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getMotivationalMessage(int rate) {
    if (rate >= 90) return 'Xuất sắc! Bạn đang làm rất tốt!';
    if (rate >= 70) return 'Tuyệt vời! Tiếp tục phong độ này nhé!';
    if (rate >= 50) return 'Khá tốt! Cố gắng thêm một chút nữa!';
    if (rate >= 30) return 'Bạn đang tiến bộ, đừng bỏ cuộc!';
    return 'Hãy bắt đầu với những việc nhỏ nhất!';
  }

  Widget _buildIncomeSection(_CompletionStats stats) {
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.payments, color: Colors.green),
                const SizedBox(width: 8),
                Text(
                  'Thu nhập (Lương theo giờ)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Đã nhận',
                    value: currencyFormat.format(stats.earnedIncome),
                    icon: Icons.account_balance_wallet,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    title: 'Dự kiến',
                    value: currencyFormat.format(stats.expectedIncome),
                    icon: Icons.monetization_on,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBreakdown(List<_EventItem> events) {
    final byType = <String, List<_EventItem>>{};
    for (final event in events) {
      byType.putIfAbsent(event.eventType, () => []);
      byType[event.eventType]!.add(event);
    }

    final sortedTypes = byType.entries.toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.pie_chart, color: Colors.teal),
                const SizedBox(width: 8),
                Text(
                  'Phân loại sự kiện',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...sortedTypes.map((entry) {
              final type = entry.key;
              final items = entry.value;
              final completed = items.where((e) => e.isDone).length;
              final rate = items.isNotEmpty ? (completed / items.length * 100).round() : 0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _getTypeIcon(type),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _getTypeLabel(type),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          '$completed/${items.length}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: items.isNotEmpty ? completed / items.length : 0,
                      minHeight: 6,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _getTypeColor(type),
                      ),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$rate% hoàn thành',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _getTypeIcon(String type) {
    final icon = switch (type) {
      'exam' => Icons.quiz,
      'deadline' => Icons.timer,
      'day_off' => Icons.beach_access,
      'make_up' => Icons.autorenew,
      'overtime' => Icons.work_history,
      'study' => Icons.school,
      'work' => Icons.work,
      'other' => Icons.person,
      _ => Icons.event,
    };
    return Icon(icon, size: 18, color: _getTypeColor(type));
  }

  Color _getTypeColor(String type) {
    return switch (type) {
      'exam' => Colors.redAccent,
      'deadline' => Colors.pinkAccent,
      'day_off' => Colors.blueGrey,
      'make_up' => Colors.cyan,
      'overtime' => Colors.orangeAccent,
      'study' => Colors.teal,
      'work' => Colors.orange,
      'other' => Colors.blue,
      _ => Colors.grey,
    };
  }

  String _getTypeLabel(String type) {
    return switch (type) {
      'exam' => 'Lịch thi',
      'deadline' => 'Deadline',
      'day_off' => 'Nghỉ phép',
      'make_up' => 'Học bù',
      'overtime' => 'Làm thêm',
      'study' => 'Lịch học',
      'work' => 'Ca làm',
      'other' => 'Cá nhân',
      _ => 'Khác',
    };
  }

  Widget _buildRecentCompletedList(List<_EventItem> events, BuildContext context) {
    final completed = events.where((e) => e.isDone).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final recent = completed.take(5).toList();

    if (recent.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.history, color: Colors.green),
                const SizedBox(width: 8),
                Text(
                  'Vừa hoàn thành',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...recent.map((e) => _buildEventListTile(e, context, showDate: true)),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingList(List<_EventItem> events, BuildContext context) {
    final pending = events.where((e) => !e.isDone).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final upcoming = pending.take(5).toList();

    if (upcoming.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.celebration, size: 48, color: Colors.green[300]),
                const SizedBox(height: 12),
                Text(
                  'Tuyệt vời! Không còn việc nào chờ xử lý!',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.pending, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  'Cần hoàn thành',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...upcoming.map((e) => _buildEventListTile(e, context, showDate: true)),
          ],
        ),
      ),
    );
  }

  Widget _buildEventListTile(_EventItem event, BuildContext context, {required bool showDate}) {
    final isOverdue = !event.isDone && event.date.isBefore(DateTime.now());

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: event.isDone ? Colors.green[100] : Colors.orange[100],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          event.isDone ? Icons.check : Icons.pending,
          size: 18,
          color: event.isDone ? Colors.green : Colors.orange,
        ),
      ),
      title: Text(
        event.title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          decoration: event.isDone ? TextDecoration.lineThrough : null,
          color: event.isDone ? Colors.grey : Colors.black87,
        ),
      ),
      subtitle: showDate
          ? Text(
              '${_formatDate(event.date)} • ${_getTypeLabel(event.eventType)}',
              style: TextStyle(
                fontSize: 12,
                color: isOverdue ? Colors.red : Colors.grey[600],
              ),
            )
          : Text(_getTypeLabel(event.eventType)),
      trailing: event.isDone
          ? null
          : TextButton(
              onPressed: () {
                if (event.originalSchedule != null) {
                  context.read<TimelineBloc>().add(
                    ToggleScheduleOccurrenceComplete(event.originalSchedule!, event.date, isDone: true),
                  );
                } else {
                  context.read<TimelineBloc>().add(
                    ToggleEventComplete(event.id, isDone: true),
                  );
                }
              },
              child: const Text('Xong'),
            ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _EventItem {
  final int id;
  final String title;
  final String eventType;
  final bool isDone;
  final DateTime date;
  final int categoryId;
  final FixedSchedule? originalSchedule;
  final int? hourlyWage;
  final double durationHours;

  _EventItem({
    required this.id,
    required this.title,
    required this.eventType,
    required this.isDone,
    required this.date,
    required this.categoryId,
    this.originalSchedule,
    this.hourlyWage,
    this.durationHours = 0.0,
  });
}

class _CompletionStats {
  final int total;
  final int completed;
  final int pending;
  final int completionRate;
  final Map<String, _TypeStats> byType;
  final int expectedIncome;
  final int earnedIncome;

  _CompletionStats({
    required this.total,
    required this.completed,
    required this.pending,
    required this.completionRate,
    required this.byType,
    required this.expectedIncome,
    required this.earnedIncome,
  });
}

class _TypeStats {
  final int total;
  final int completed;

  _TypeStats(this.total, this.completed);
}
