import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/quick_add/quick_add_memory_store.dart';
import '../../../core/utils/vn_schedule_presets.dart';
import '../../../domain/entities/event.dart';
import '../../../domain/entities/fixed_schedule.dart';
import '../../bloc/timeline_bloc.dart';

class QuickAddBottomSheet extends StatefulWidget {
  const QuickAddBottomSheet({super.key, this.useDraggableSheet = true});

  final bool useDraggableSheet;

  @override
  State<QuickAddBottomSheet> createState() => _QuickAddBottomSheetState();
}

class _QuickAddBottomSheetState extends State<QuickAddBottomSheet> {
  static const List<int> _reminderOptions = [0, 15, 30, 60, 1440];

  final _memoryStore = QuickAddMemoryStore();
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _teacherController = TextEditingController();
  final _salaryController = TextEditingController();

  int _selectedSegment = 0;
  int _selectedDay = DateTime.now().weekday;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _startTime = _roundedNow();
  TimeOfDay _endTime = _plusMinutes(_roundedNow(), 60);
  int _selectedReminder = 15;
  String _selectedRecurrence = 'NONE';
  String _selectedEventType = 'other';
  bool _isSaving = false;
  bool _timeManuallyEdited = false;
  bool _hasAutoAppliedPreset = false;
  QuickAddMemory _memory = const QuickAddMemory();

  static TimeOfDay _roundedNow() {
    final now = TimeOfDay.now();
    return TimeOfDay(hour: now.hour, minute: now.minute < 30 ? 0 : 30);
  }

  static TimeOfDay _plusMinutes(TimeOfDay value, int minutes) {
    final totalMinutes = value.hour * 60 + value.minute + minutes;
    return TimeOfDay(
      hour: (totalMinutes ~/ 60) % 24,
      minute: totalMinutes % 60,
    );
  }

  int? _parseSalary(String text) {
    if (text.trim().isEmpty) return null;
    final cleaned = text.toLowerCase().replaceAll(RegExp(r'[^0-9k]'), '');
    if (cleaned.endsWith('k')) {
      final num = int.tryParse(cleaned.replaceAll('k', ''));
      if (num != null) return num * 1000;
    }
    return int.tryParse(cleaned);
  }

  int _normalizeReminder(int reminder) {
    if (_reminderOptions.contains(reminder)) {
      return reminder;
    }

    return _reminderOptions.reduce((best, candidate) {
      final bestDistance = (best - reminder).abs();
      final candidateDistance = (candidate - reminder).abs();
      return candidateDistance < bestDistance ? candidate : best;
    });
  }

  @override
  void initState() {
    super.initState();
    final timelineState = context.read<TimelineBloc>().state;
    if (timelineState is TimelineLoaded) {
      final selectedDate = timelineState.selectedDate;
      _selectedDate = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
      );
      _selectedDay = _selectedDate.weekday;
    }
    _loadMemoryForSegment();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _teacherController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  List<SmartSchedulePreset> get _presets => VnSchedulePresets.prioritized(
    segment: _selectedSegment,
    date: _targetPresetDate,
  );

  DateTime get _targetPresetDate {
    if (_selectedSegment == 3 || _selectedRecurrence == 'NONE') {
      return _selectedDate;
    }
    return _dateForWeekday(_selectedDate, _selectedDay);
  }

  SmartPresetRecommendation get _recommendedPreset =>
      VnSchedulePresets.recommend(
        segment: _selectedSegment,
        date: _targetPresetDate,
      );

  Future<void> _loadMemoryForSegment() async {
    final memory = await _memoryStore.load(_selectedSegment);
    if (!mounted) return;
    setState(() {
      _memory = memory;
      if (memory.lastReminder != null) {
        _selectedReminder = _normalizeReminder(memory.lastReminder!);
      }
      // Mặc định luôn là KHÔNG lặp lại theo yêu cầu của người dùng
      _selectedRecurrence = 'NONE';
    });
    if (!_hasAutoAppliedPreset || !_timeManuallyEdited) {
      _applyPreset(_recommendedPreset.preset, forceTitle: false, applyRecurrence: false);
      _hasAutoAppliedPreset = true;
    }
  }

  void _applyPreset(SmartSchedulePreset preset, {bool forceTitle = false, bool applyRecurrence = true}) {
    setState(() {
      if (forceTitle || _titleController.text.trim().isEmpty) {
        _titleController.text = preset.title;
      }
      _startTime = TimeOfDay(
        hour: preset.startHour,
        minute: preset.startMinute,
      );
      _endTime = TimeOfDay(hour: preset.endHour, minute: preset.endMinute);
      _selectedReminder = _normalizeReminder(preset.reminder);
      
      if (applyRecurrence) {
        _selectedRecurrence = preset.recurrence;
      }
      if (preset.eventType != null) {
        _selectedEventType = preset.eventType!;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      if (!_timeManuallyEdited) {
        _applyPreset(_recommendedPreset.preset, forceTitle: false);
      }
    }
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked == null) return;
    setState(() {
      _timeManuallyEdited = true;
      if (isStart) {
        _startTime = picked;
      } else {
        _endTime = picked;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    final startMinutes = _startTime.hour * 60 + _startTime.minute;
    final endMinutes = _endTime.hour * 60 + _endTime.minute;
    if (endMinutes <= startMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Giờ kết thúc phải sau giờ bắt đầu')),
      );
      return;
    }

    setState(() => _isSaving = true);
    final timelineBloc = context.read<TimelineBloc>();
    final currentTimelineDate = timelineBloc.state is TimelineLoaded
        ? (timelineBloc.state as TimelineLoaded).selectedDate
        : DateTime.now();
    final categoryId = _resolveCategoryId(timelineBloc);

    try {
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);
      late final DateTime targetDateAfterSave;
      if (_selectedSegment == 3) {
        final startEpoch = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
          _startTime.hour,
          _startTime.minute,
        );
        final endEpoch = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
          _endTime.hour,
          _endTime.minute,
        );
        final event = EventEntity(
          categoryId: categoryId,
          title: _titleController.text.trim(),
          startEpoch: startEpoch,
          endEpoch: endEpoch,
          eventType: _selectedEventType,
          location: _locationController.text.trim(),
          description: _descriptionController.text.trim(),
          remindMinutesBefore: _selectedReminder,
          recurrenceRule: _selectedRecurrence == 'NONE'
              ? 'NONE'
              : _selectedRecurrence,
          metaData: jsonEncode({'source': 'quick_add_redesign'}),
        );
        // Use BLoC event instead of direct API call
        timelineBloc.add(AddEventEntry(event));
        targetDateAfterSave = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
        );
      } else {
        final targetDate = _selectedRecurrence == 'NONE'
            ? DateTime(
                _selectedDate.year,
                _selectedDate.month,
                _selectedDate.day,
              )
            : _dateForWeekday(currentTimelineDate, _selectedDay);
        final metaData = switch (_selectedSegment) {
          0 => {
            'subjectName': _titleController.text.trim(),
            'teacherName': _teacherController.text.trim(),
            'anchorDate': targetDate.toIso8601String(),
            if (_selectedRecurrence == 'NONE')
              'exactDate': targetDate.toIso8601String(),
          },
          1 => {
            'jobName': _titleController.text.trim(),
            'salary': _parseSalary(_salaryController.text)?.toString() ?? _salaryController.text.trim(),
            'hourlyWage': _parseSalary(_salaryController.text),
            'anchorDate': targetDate.toIso8601String(),
            if (_selectedRecurrence == 'NONE')
              'exactDate': targetDate.toIso8601String(),
          },
          _ => {
            'eventName': _titleController.text.trim(),
            'anchorDate': targetDate.toIso8601String(),
            if (_selectedRecurrence == 'NONE')
              'exactDate': targetDate.toIso8601String(),
          },
        };

        final schedule = FixedSchedule(
          categoryId: categoryId,
          dayOfWeek: _selectedDay,
          startTimeMinutes: startMinutes,
          endTimeMinutes: endMinutes,
          location: _locationController.text.trim(),
          description: _descriptionController.text.trim(),
          remindMinutesBefore: _selectedReminder,
          recurrenceRule: _selectedRecurrence,
          metaData: jsonEncode(metaData),
        );
        // Use BLoC event instead of direct API call
        timelineBloc.add(AddScheduleEntry(schedule));
        targetDateAfterSave = targetDate;
      }

      await _memoryStore.save(
        segment: _selectedSegment,
        title: _titleController.text.trim(),
        location: _locationController.text.trim(),
        teacher: _teacherController.text.trim(),
        salary: _salaryController.text.trim(),
        reminder: _selectedReminder,
        recurrence: _selectedRecurrence,
      );
      if (!mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _selectedSegment == 3
                ? 'Đã thêm sự kiện ngày ${DateFormat('dd/MM/yyyy').format(targetDateAfterSave)}'
                : _selectedRecurrence == 'NONE'
                ? 'Đã thêm lịch ngày ${DateFormat('dd/MM/yyyy').format(targetDateAfterSave)}'
                : 'Đã thêm lịch vào ${_weekdayLabel(_selectedDay)}',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không thể lưu lịch: $error')));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  int _resolveCategoryId(TimelineBloc timelineBloc) {
    final state = timelineBloc.state;
    if (state is! TimelineLoaded) {
      throw StateError('Danh mục chưa sẵn sàng. Hãy tải lại timeline.');
    }

    final expectedType = switch (_selectedSegment) {
      0 => 'study',
      1 => 'work',
      _ => 'other',
    };

    final category = state.categories.firstWhere(
      (item) => item.type == expectedType && item.id != null,
      orElse: () {
        if (state.categories.isEmpty) {
          throw StateError('Không tìm thấy danh mục mặc định cho tài khoản này.');
        }
        return state.categories.first;
      },
    );

    return category.id!;
  }

  DateTime _dateForWeekday(DateTime anchor, int weekday) {
    final normalized = DateTime(anchor.year, anchor.month, anchor.day);
    final delta = weekday - normalized.weekday;
    return normalized.add(Duration(days: delta));
  }

  String _weekdayLabel(int weekday) {
    const labels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    return labels[weekday - 1];
  }

  String _formatTime(TimeOfDay value) {
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Widget _buildEventTypeChip(String value, String label, IconData icon, Color color) {
    final isSelected = _selectedEventType == value;
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: isSelected ? Colors.white : color),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
      selected: isSelected,
      selectedColor: color,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      onSelected: (selected) {
        if (selected) {
          setState(() => _selectedEventType = value);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = _buildContent(context);
    if (!widget.useDraggableSheet) {
      return Container(
        color: Theme.of(context).colorScheme.surface,
        child: content,
      );
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.82,
      maxChildSize: 0.96,
      minChildSize: 0.55,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: _buildContent(context, scrollController: scrollController),
        );
      },
    );
  }

  Widget _buildContent(
    BuildContext context, {
    ScrollController? scrollController,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final bottomPadding = widget.useDraggableSheet
        ? MediaQuery.of(context).viewInsets.bottom + 24
        : 24.0;

    final hasRecents =
        _memory.recentTitles.isNotEmpty ||
        _memory.recentLocations.isNotEmpty ||
        (_selectedSegment == 0 && _memory.recentTeachers.isNotEmpty) ||
        (_selectedSegment == 1 && _memory.recentSalaries.isNotEmpty);

    final body = Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Thêm lịch siêu nhanh',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          Text(
            'Không dùng AI. Ưu tiên preset, lịch sử gần đây và thao tác ít chạm.',
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Học')),
              ButtonSegment(value: 1, label: Text('Làm')),
              ButtonSegment(value: 2, label: Text('Cá nhân')),
              ButtonSegment(value: 3, label: Text('Sự kiện')),
            ],
            selected: {_selectedSegment},
            onSelectionChanged: (selection) {
              setState(() {
                _selectedSegment = selection.first;
                _selectedRecurrence = 'NONE';
                _timeManuallyEdited = false;
                _titleController.clear(); // Xoá title cũ để nhận title của segment mới
              });
              _loadMemoryForSegment();
            },
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.58),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: scheme.primary.withValues(alpha: 0.22)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.auto_awesome_outlined,
                  color: scheme.onPrimaryContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gợi ý lúc này: ${_recommendedPreset.preset.label}',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _recommendedPreset.reason,
                        style: TextStyle(
                          color: scheme.onPrimaryContainer.withValues(
                            alpha: 0.82,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.tonal(
                  onPressed: () => _applyPreset(
                    _recommendedPreset.preset,
                    forceTitle: false,
                  ),
                  child: const Text('Áp dụng'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Preset thông minh',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Điền sẵn theo khung giờ phổ biến của học sinh, sinh viên Việt Nam.',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _presets.map((preset) {
                    return ActionChip(
                      label: Text(preset.label),
                      onPressed: () => _applyPreset(preset),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          if (hasRecents) ...[
            const SizedBox(height: 16),
            _RecentValuesPanel(
              memory: _memory,
              selectedSegment: _selectedSegment,
              onTitleSelected: (value) =>
                  setState(() => _titleController.text = value),
              onLocationSelected: (value) =>
                  setState(() => _locationController.text = value),
              onTeacherSelected: (value) =>
                  setState(() => _teacherController.text = value),
              onSalarySelected: (value) =>
                  setState(() => _salaryController.text = value),
            ),
          ],
          const SizedBox(height: 18),
          TextFormField(
            controller: _titleController,
            decoration: InputDecoration(
              labelText: _selectedSegment == 1
                  ? 'Tên công việc'
                  : _selectedSegment == 3
                  ? 'Tiêu đề sự kiện'
                  : 'Tên lịch',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Vui lòng nhập tên lịch';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          if (_selectedSegment == 3 || _selectedRecurrence == 'NONE')
            _SelectionCard(
              label: _selectedSegment == 3 ? 'Ngày diễn ra' : 'Ngày áp dụng',
              value: DateFormat('dd/MM/yyyy').format(_selectedDate),
              icon: Icons.calendar_today_outlined,
              onTap: _pickDate,
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lặp vào thứ',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(7, (index) {
                    final day = index + 1;
                    return ChoiceChip(
                      label: Text(_weekdayLabel(day)),
                      selected: _selectedDay == day,
                      onSelected: (_) {
                        setState(() => _selectedDay = day);
                        if (!_timeManuallyEdited) {
                          _applyPreset(
                            _recommendedPreset.preset,
                            forceTitle: false,
                          );
                        }
                      },
                    );
                  }),
                ),
              ],
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SelectionCard(
                  label: 'Bắt đầu',
                  value: _formatTime(_startTime),
                  icon: Icons.schedule_outlined,
                  onTap: () => _pickTime(true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SelectionCard(
                  label: 'Kết thúc',
                  value: _formatTime(_endTime),
                  icon: Icons.timelapse_outlined,
                  onTap: () => _pickTime(false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_selectedSegment == 3) ...[
            Text(
              'Loại sự kiện',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildEventTypeChip('exam', 'Thi', Icons.quiz, Colors.redAccent),
                _buildEventTypeChip('deadline', 'Deadline', Icons.timer, Colors.pinkAccent),
                _buildEventTypeChip('day_off', 'Nghỉ', Icons.beach_access, Colors.blueGrey),
                _buildEventTypeChip('make_up', 'Học bù', Icons.autorenew, Colors.cyan),
                _buildEventTypeChip('overtime', 'Tăng ca', Icons.work_history, Colors.orangeAccent),
                _buildEventTypeChip('other', 'Khác', Icons.event, Colors.teal),
              ],
            ),
            const SizedBox(height: 14),
          ],
          TextFormField(
            controller: _locationController,
            decoration: InputDecoration(
              labelText: _selectedSegment == 0 ? 'Phòng học' : 'Địa điểm',
            ),
          ),
          if (_selectedSegment == 0) ...[
            const SizedBox(height: 14),
            TextFormField(
              controller: _teacherController,
              decoration: const InputDecoration(labelText: 'Giảng viên'),
            ),
          ],
          if (_selectedSegment == 1) ...[
            const SizedBox(height: 14),
            TextFormField(
              controller: _salaryController,
              decoration: const InputDecoration(labelText: 'Lương / giờ (VNĐ) - VD: 20k, 25000'),
            ),
          ],
          const SizedBox(height: 14),
          DropdownButtonFormField<int>(
            initialValue: _normalizeReminder(_selectedReminder),
            decoration: const InputDecoration(labelText: 'Nhắc trước'),
            items: const [
              DropdownMenuItem(value: 0, child: Text('Tắt nhắc')),
              DropdownMenuItem(value: 15, child: Text('15 phút')),
              DropdownMenuItem(value: 30, child: Text('30 phút')),
              DropdownMenuItem(value: 60, child: Text('1 giờ')),
              DropdownMenuItem(value: 1440, child: Text('1 ngày')),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedReminder = value);
              }
            },
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _selectedRecurrence,
            decoration: const InputDecoration(labelText: 'Lặp lại'),
            items: const [
              DropdownMenuItem(value: 'NONE', child: Text('Không lặp')),
              DropdownMenuItem(value: 'DAILY', child: Text('Mỗi ngày')),
              DropdownMenuItem(value: 'WEEKLY', child: Text('Mỗi tuần')),
              DropdownMenuItem(value: 'MONTHLY', child: Text('Mỗi tháng')),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedRecurrence = value;
                  if (value != 'NONE') {
                    _selectedDay = _selectedDate.weekday;
                  }
                });
              }
            },
          ),
          const SizedBox(height: 8),
          Text(
            _selectedRecurrence == 'NONE'
                ? 'Lịch này chỉ xuất hiện đúng 1 ngày trong tháng và tuần.'
                : 'Lịch này sẽ lặp lại theo quy tắc đã chọn.',
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _descriptionController,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Ghi chú'),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _isSaving ? null : _save,
            icon: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_circle_outline),
            label: Text(_isSaving ? 'Đang lưu...' : 'Lưu lịch'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 54),
            ),
          ),
        ],
      ),
    );

    return SingleChildScrollView(
      controller: scrollController,
      padding: EdgeInsets.fromLTRB(18, 18, 18, bottomPadding),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: body,
        ),
      ),
    );
  }
}

class _RecentValuesPanel extends StatelessWidget {
  const _RecentValuesPanel({
    required this.memory,
    required this.selectedSegment,
    required this.onTitleSelected,
    required this.onLocationSelected,
    required this.onTeacherSelected,
    required this.onSalarySelected,
  });

  final QuickAddMemory memory;
  final int selectedSegment;
  final ValueChanged<String> onTitleSelected;
  final ValueChanged<String> onLocationSelected;
  final ValueChanged<String> onTeacherSelected;
  final ValueChanged<String> onSalarySelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dùng gần đây',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            'Chạm để điền lại các giá trị bạn hay dùng.',
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          if (memory.recentTitles.isNotEmpty) ...[
            const SizedBox(height: 12),
            _RecentChipRow(
              label: 'Tên lịch',
              values: memory.recentTitles,
              onSelected: onTitleSelected,
            ),
          ],
          if (memory.recentLocations.isNotEmpty) ...[
            const SizedBox(height: 10),
            _RecentChipRow(
              label: 'Địa điểm',
              values: memory.recentLocations,
              onSelected: onLocationSelected,
            ),
          ],
          if (selectedSegment == 0 && memory.recentTeachers.isNotEmpty) ...[
            const SizedBox(height: 10),
            _RecentChipRow(
              label: 'Giảng viên',
              values: memory.recentTeachers,
              onSelected: onTeacherSelected,
            ),
          ],
          if (selectedSegment == 1 && memory.recentSalaries.isNotEmpty) ...[
            const SizedBox(height: 10),
            _RecentChipRow(
              label: 'Lương',
              values: memory.recentSalaries,
              onSelected: onSalarySelected,
            ),
          ],
        ],
      ),
    );
  }
}

class _RecentChipRow extends StatelessWidget {
  const _RecentChipRow({
    required this.label,
    required this.values,
    required this.onSelected,
  });

  final String label;
  final List<String> values;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: values.map((value) {
            return ActionChip(
              label: Text(value),
              onPressed: () => onSelected(value),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _SelectionCard extends StatelessWidget {
  const _SelectionCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
