import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/insights/schedule_insight_service.dart';
import '../../core/utils/schedule_display_utils.dart';
import '../bloc/timeline_bloc.dart';

class SearchPage extends StatefulWidget {
  final String initialQuery;
  final int? initialCategoryId;
  final String initialEventType;
  final String initialDoneFilter;
  final int initialRangeDays;
  final String? initialTitle;

  const SearchPage({
    super.key,
    this.initialQuery = '',
    this.initialCategoryId,
    this.initialEventType = 'all',
    this.initialDoneFilter = 'all',
    this.initialRangeDays = 0,
    this.initialTitle,
  });

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _queryController = TextEditingController();
  int? _selectedCategoryId;
  String _eventType = 'all';
  String _doneFilter = 'all';
  int _rangeDays = 0;

  @override
  void initState() {
    super.initState();
    _queryController.text = widget.initialQuery;
    _selectedCategoryId = widget.initialCategoryId;
    _eventType = widget.initialEventType;
    _doneFilter = widget.initialDoneFilter;
    _rangeDays = widget.initialRangeDays;
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.initialTitle ?? 'Tìm kiếm & bộ lọc')),
      body: BlocBuilder<TimelineBloc, TimelineState>(
        builder: (context, state) {
          if (state is TimelineLoading || state is TimelineInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is! TimelineLoaded) {
            return const Center(child: Text('Không có dữ liệu để tìm kiếm'));
          }

          final results = _filterOccurrences(state);
          final List<ScheduleOccurrence> occurrences = state.occurrences.cast<ScheduleOccurrence>();
          final bestSlot = ScheduleInsightService.findBestFocusSlot(
            occurrences,
            DateTime.now(),
            searchDays: 3,
            minDurationMinutes: 90,
          );

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              TextField(
                controller: _queryController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Tiêu đề, địa điểm, mô tả...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  suffixIcon: _queryController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _queryController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.clear),
                        ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _QuickFilterChip(
                    label: 'Hôm nay',
                    selected: _rangeDays == 1,
                    onTap: () => setState(() => _rangeDays = 1),
                  ),
                  _QuickFilterChip(
                    label: '7 ngày tới',
                    selected: _rangeDays == 7,
                    onTap: () => setState(() => _rangeDays = 7),
                  ),
                  _QuickFilterChip(
                    label: 'Deadline',
                    selected: _eventType == 'deadline',
                    onTap: () => setState(() => _eventType = 'deadline'),
                  ),
                  _QuickFilterChip(
                    label: 'Chưa xong',
                    selected: _doneFilter == 'pending',
                    onTap: () => setState(() => _doneFilter = 'pending'),
                  ),
                  ActionChip(
                    label: const Text('Đặt lại'),
                    onPressed: () {
                      setState(() {
                        _selectedCategoryId = null;
                        _eventType = 'all';
                        _doneFilter = 'all';
                        _rangeDays = 0;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          size: 18,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Gợi ý nổi bật',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        if (bestSlot != null)
                          _QualityBadge(quality: bestSlot.quality),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (bestSlot == null) ...[
                      Text(
                        'Chưa có khe 90 phút',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Khe trống vàng sẽ hiện ở đây khi app tìm thấy một khoảng trống đủ dài.',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ] else ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            bestSlot.durationLabel,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            bestSlot.timeOfDayIcon,
                            size: 14,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            bestSlot.timeOfDayLabel,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${bestSlot.dayLabel(DateTime.now())} • ${ScheduleDisplayUtils.formatTime(bestSlot.startMinutes)} – ${ScheduleDisplayUtils.formatTime(bestSlot.endMinutes)}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildCategoryFilter(state),
                          const SizedBox(width: 8),
                          _buildEventTypeFilter(),
                          const SizedBox(width: 8),
                          _buildDoneFilter(),
                          const SizedBox(width: 8),
                          _buildRangeFilter(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${results.length} kết quả',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  if (_selectedCategoryId != null ||
                      _eventType != 'all' ||
                      _doneFilter != 'all' ||
                      _rangeDays != 0)
                    Text(
                      'Đang lọc',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (results.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: Text('Không tìm thấy kết quả phù hợp')),
                )
              else
                ...results.map((occurrence) {
                  final info = ScheduleDisplayUtils.parse(occurrence.schedule);
                  final categoryName = ScheduleDisplayUtils.categoryName(
                    state.categories,
                    occurrence.schedule.categoryId,
                  );
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Icon(
                          info.eventType == 'deadline'
                              ? Icons.timer
                              : info.eventType == 'exam'
                              ? Icons.quiz
                              : Icons.event_note,
                        ),
                      ),
                      title: Text(info.title),
                      subtitle: Text(
                        '${ScheduleDisplayUtils.formatDate(occurrence.date)} • '
                        '${ScheduleDisplayUtils.formatTime(occurrence.schedule.startTimeMinutes)}'
                        ' - ${ScheduleDisplayUtils.formatTime(occurrence.schedule.endTimeMinutes)}'
                        '\n$categoryName'
                        '${occurrence.schedule.location?.trim().isNotEmpty == true ? ' • ${occurrence.schedule.location}' : ''}',
                      ),
                      isThreeLine: true,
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
          );
        },
      ),
    );
  }

  Widget _buildCategoryFilter(TimelineLoaded state) {
    return DropdownButton<int?>(
      value: _selectedCategoryId,
      hint: const Text('Danh mục'),
      items: [
        const DropdownMenuItem<int?>(value: null, child: Text('Tất cả')),
        ...state.categories.map(
          (category) => DropdownMenuItem<int?>(
            value: category.id,
            child: Text(category.name),
          ),
        ),
      ],
      onChanged: (value) => setState(() => _selectedCategoryId = value),
    );
  }

  Widget _buildEventTypeFilter() {
    return DropdownButton<String>(
      value: _eventType,
      items: const [
        DropdownMenuItem(value: 'all', child: Text('Mọi loại')),
        DropdownMenuItem(value: 'exam', child: Text('Thi')),
        DropdownMenuItem(value: 'deadline', child: Text('Deadline')),
        DropdownMenuItem(value: 'make_up', child: Text('Học bù')),
        DropdownMenuItem(value: 'other', child: Text('Khác')),
      ],
      onChanged: (value) => setState(() => _eventType = value ?? 'all'),
    );
  }

  Widget _buildDoneFilter() {
    return DropdownButton<String>(
      value: _doneFilter,
      items: const [
        DropdownMenuItem(value: 'all', child: Text('Mọi trạng thái')),
        DropdownMenuItem(value: 'done', child: Text('Đã xong')),
        DropdownMenuItem(value: 'pending', child: Text('Chưa xong')),
      ],
      onChanged: (value) => setState(() => _doneFilter = value ?? 'all'),
    );
  }

  Widget _buildRangeFilter() {
    return DropdownButton<int>(
      value: _rangeDays,
      items: const [
        DropdownMenuItem(value: 0, child: Text('Toàn học kỳ')),
        DropdownMenuItem(value: 1, child: Text('Hôm nay')),
        DropdownMenuItem(value: 7, child: Text('7 ngày')),
        DropdownMenuItem(value: 30, child: Text('30 ngày')),
      ],
      onChanged: (value) => setState(() => _rangeDays = value ?? 0),
    );
  }

  List<ScheduleOccurrence> _filterOccurrences(TimelineLoaded state) {
    final now = DateTime.now();
    final lowerQuery = _queryController.text.trim().toLowerCase();
    final List<ScheduleOccurrence> occurrences = state.occurrences.cast<ScheduleOccurrence>();

    return occurrences.where((occurrence) {
      final info = ScheduleDisplayUtils.parse(occurrence.schedule);
      if (_selectedCategoryId != null &&
          occurrence.schedule.categoryId != _selectedCategoryId) {
        return false;
      }
      if (_eventType != 'all' && info.eventType != _eventType) {
        return false;
      }
      if (_doneFilter != 'all') {
        if (!info.isEvent) return false;
        if (_doneFilter == 'done' && !info.isDone) return false;
        if (_doneFilter == 'pending' && info.isDone) return false;
      }
      if (_rangeDays > 0 &&
          occurrence.start.isAfter(now.add(Duration(days: _rangeDays)))) {
        return false;
      }
      if (lowerQuery.isEmpty) return true;
      return ScheduleDisplayUtils.searchableText(
        occurrence,
        state.categories,
      ).contains(lowerQuery);
    }).toList();
  }
}

class _QuickFilterChip extends StatelessWidget {
  const _QuickFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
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

