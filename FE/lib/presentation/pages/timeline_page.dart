import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_service.dart';
import '../../core/di/injection_container.dart';
import '../../core/notifications/notification_bootstrap.dart';
import '../../core/utils/schedule_display_utils.dart';
import '../bloc/timeline_bloc.dart';
import '../widgets/quick_add/quick_add_bottom_sheet.dart';
import '../widgets/timeline/list_view_timeline.dart';
import '../widgets/timeline/month_view_timeline.dart';
import '../widgets/timeline/vertical_timeline.dart';
import '../widgets/timeline/week_view_timeline.dart';
import 'completion_stats_page.dart';
import 'dashboard_page.dart';
import 'profile_page.dart';
import 'quick_add_page.dart';
import 'search_page.dart';

class TimelinePage extends StatefulWidget {
  const TimelinePage({super.key});

  @override
  State<TimelinePage> createState() => _TimelinePageState();
}

class _TimelinePageState extends State<TimelinePage>
    with SingleTickerProviderStateMixin {
  int _viewMode = 0;
  bool _notificationsEnabled = true;
  bool _notificationStatusReady = false;
  TabController? _homeTabController;

  TabController get homeTabController {
    return _homeTabController ??= TabController(length: 2, vsync: this);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setupNotifications();
    });
  }

  @override
  void dispose() {
    _homeTabController?.dispose();
    super.dispose();
  }

  Future<void> _setupNotifications() async {
    final bootstrap = sl<NotificationBootstrap>();
    final enabled = await bootstrap.initializeAndCheckStatus();
    if (!mounted) return;
    setState(() {
      _notificationsEnabled = enabled;
      _notificationStatusReady = true;
    });
    if (enabled) {
      await bootstrap.syncUpcomingReminders();
      return;
    }

    final shouldRequest =
            await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Bật thông báo'),
                content: const Text(
                  'Ứng dụng cần quyền thông báo để nhắc lịch học, deadline và sự kiện đúng giờ.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Để sau'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Cho phép'),
                  ),
                ],
              ),
            ) ??
        false;
    if (!shouldRequest || !mounted) return;

    final granted = await bootstrap.requestPermissions();
    if (!mounted) return;
    setState(() {
      _notificationsEnabled = granted;
      _notificationStatusReady = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          granted
              ? 'Đã bật thông báo và đồng bộ nhắc nhở sắp tới'
              : 'Thông báo chưa được cấp quyền. App vẫn hoạt động nhưng sẽ không nhắc lịch.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final compact = MediaQuery.of(context).size.width < 720;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: compact ? 76 : 82,
        titleSpacing: compact ? 16 : 24,
        title: Padding(
          padding: EdgeInsets.only(top: compact ? 10 : 8),
          child: compact
              ? const Text(
                  'Lịch của bạn',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Lịch của bạn'),
                    const SizedBox(height: 2),
                    Text(
                      'Xem lịch theo ngày, tuần hoặc tháng trong một màn hình.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(top: compact ? 8 : 6),
            child: IconButton(
              tooltip: 'Thống kê hoàn thành',
              onPressed: _openCompletionStats,
              icon: const Icon(Icons.task_alt),
            ),
          ),
          if (_notificationStatusReady)
            Padding(
              padding: EdgeInsets.only(top: compact ? 8 : 6),
              child: IconButton(
                tooltip: _notificationsEnabled
                    ? 'Thông báo đang bật'
                    : 'Thông báo đang tắt',
                onPressed: _notificationsEnabled ? null : _setupNotifications,
                icon: Icon(
                  _notificationsEnabled
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.only(top: compact ? 8 : 6),
            child: IconButton(
              tooltip: 'Hồ sơ',
              onPressed: _openProfile,
              icon: const Icon(Icons.person_outline),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: compact ? 8 : 6),
            child: IconButton(
              tooltip: 'Đăng xuất',
              onPressed: _logout,
              icon: const Icon(Icons.logout),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: compact ? 8 : 6),
            child: IconButton(
              tooltip: 'Tìm kiếm',
              onPressed: _openSearch,
              icon: const Icon(Icons.search),
            ),
          ),
          SizedBox(width: compact ? 4 : 12),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(compact ? 54 : 68),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              compact ? 16 : 24,
              compact ? 0 : 4,
              compact ? 16 : 24,
              compact ? 8 : 12,
            ),
            child: _HomeTabBar(controller: homeTabController),
          ),
        ),
      ),
      backgroundColor: scheme.surface,
      body: SafeArea(
        top: false,
        child: BlocBuilder<TimelineBloc, TimelineState>(
          builder: (context, state) {
            final selectedDate = state is TimelineLoaded
                ? state.selectedDate
                : DateTime.now();

            return Column(
              children: [
                if (_notificationStatusReady && !_notificationsEnabled)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: _NotificationBanner(
                      onPressed: _setupNotifications,
                      compact: compact,
                    ),
                  ),
                Expanded(
                  child: TabBarView(
                    controller: homeTabController,
                    children: [
                      _buildScheduleTab(state, scheme, selectedDate),
                      const DashboardContent(),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openQuickAdd,
        icon: const Icon(Icons.add),
        label: const Text('Thêm lịch'),
      ),
    );
  }

  Widget _buildScheduleTab(
    TimelineState state,
    ColorScheme scheme,
    DateTime selectedDate,
  ) {
    final compact = MediaQuery.of(context).size.width < 720;
    final loadedState = state is TimelineLoaded ? state : null;
    final selectedCount = loadedState?.currentSchedules.length ?? 0;
    final occurrences = loadedState?.occurrences ?? const [];
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final todayCount = occurrences.where((item) => _sameDay(item.date, todayOnly)).length;
    final nextWeekCount = occurrences
        .where(
          (item) =>
              !item.start.isBefore(todayOnly) &&
              item.start.isBefore(todayOnly.add(const Duration(days: 7))),
        )
        .length;
    final semesterName =
        loadedState?.activeSemester?.name ?? 'Chưa có kỳ học đang kích hoạt';

    return LayoutBuilder(
      builder: (context, constraints) {
        final panelMinHeight = constraints.maxHeight;
        final timelineHeight =
            (constraints.maxHeight * 0.76).clamp(480.0, 860.0);

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(
            compact ? 16 : 24,
            16,
            compact ? 16 : 24,
            compact ? 104 : 24,
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 1280,
                minHeight: panelMinHeight - 32,
              ),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.42),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.shadow.withValues(alpha: 0.06),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                      child: Column(
                        children: [
                          _buildCompactScheduleHeader(
                            scheme: scheme,
                            selectedDate: selectedDate,
                            semesterName: semesterName,
                            selectedCount: selectedCount,
                            todayCount: todayCount,
                            nextWeekCount: nextWeekCount,
                            compact: compact,
                          ),
                          const SizedBox(height: 12),
                          _DateNavigatorCard(
                            viewMode: _viewMode,
                            selectedDate: selectedDate,
                            onPrevious: () => _shiftSelectedDate(-1),
                            onToday: _jumpToToday,
                            onNext: () => _shiftSelectedDate(1),
                          ),
                          const SizedBox(height: 12),
                          _buildViewModeStrip(scheme),
                        ],
                      ),
                    ),
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: scheme.outlineVariant.withValues(alpha: 0.24),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: compact
                          ? _buildTimelineContent(state, embedded: true)
                          : SizedBox(
                              height: timelineHeight,
                              child: _buildTimelineContent(state),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCompactScheduleHeader({
    required ColorScheme scheme,
    required DateTime selectedDate,
    required String semesterName,
    required int selectedCount,
    required int todayCount,
    required int nextWeekCount,
    required bool compact,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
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
              Text(
                'Kỳ học: $semesterName',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          SizedBox(height: compact ? 10 : 12),
          if (compact)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _HeaderChip(
                  icon: Icons.event_note_outlined,
                  label: '$selectedCount lịch trong ngày',
                ),
                _HeaderChip(
                  icon: Icons.today_outlined,
                  label: '$todayCount lịch hôm nay',
                ),
                _HeaderChip(
                  icon: Icons.upcoming_outlined,
                  label: '$nextWeekCount lịch trong 7 ngày tới',
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: _CompactStatPill(
                    label: 'Trong ngày',
                    value: '$selectedCount',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CompactStatPill(
                    label: 'Hôm nay',
                    value: '$todayCount',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CompactStatPill(
                    label: '7 ngày tới',
                    value: '$nextWeekCount',
                  ),
                ),
              ],
            ),
          SizedBox(height: compact ? 10 : 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _openSearch,
                  icon: const Icon(Icons.tune),
                  label: Text(compact ? 'Lọc lịch' : 'Tìm và lọc'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: _jumpToToday,
                  icon: const Icon(Icons.today_outlined),
                  label: const Text('Hôm nay'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildViewModeStrip(ColorScheme scheme) {
    final compact = MediaQuery.of(context).size.width < 640;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.34),
        ),
      ),
      child: compact
          ? Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildViewModeButton(
                        0,
                        'Ngày',
                        Icons.today_outlined,
                        compact: true,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildViewModeButton(
                        1,
                        'Danh sách',
                        Icons.view_agenda_outlined,
                        compact: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildViewModeButton(
                        2,
                        'Tuần',
                        Icons.calendar_view_week_outlined,
                        compact: true,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildViewModeButton(
                        3,
                        'Tháng',
                        Icons.calendar_month_outlined,
                        compact: true,
                      ),
                    ),
                  ],
                ),
              ],
            )
          : Row(
              children: [
                _buildViewModeButton(0, 'Ngày', Icons.today_outlined),
                const SizedBox(width: 8),
                _buildViewModeButton(
                  1,
                  'Danh sách',
                  Icons.view_agenda_outlined,
                ),
                const SizedBox(width: 8),
                _buildViewModeButton(
                  2,
                  'Tuần',
                  Icons.calendar_view_week_outlined,
                ),
                const SizedBox(width: 8),
                _buildViewModeButton(
                  3,
                  'Tháng',
                  Icons.calendar_month_outlined,
                ),
              ],
            ),
    );
  }

  Widget _buildViewModeButton(
    int mode,
    String label,
    IconData icon, {
    bool compact = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final isSelected = _viewMode == mode;

    return InkWell(
      onTap: () => setState(() => _viewMode = mode),
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 16,
          vertical: compact ? 11 : 12,
        ),
        decoration: BoxDecoration(
          color: isSelected ? scheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: compact
              ? Border.all(
                  color: isSelected
                      ? scheme.primary
                      : scheme.outlineVariant.withValues(alpha: 0.24),
                )
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: compact ? 17 : 18,
              color: isSelected ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: compact ? 13 : 14,
                  color: isSelected ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineContent(TimelineState state, {bool embedded = false}) {
    if (state is TimelineLoading || state is TimelineInitial) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is TimelineLoaded) {
      switch (_viewMode) {
        case 1:
          return ListViewTimeline(
            schedules: state.currentSchedules,
            categories: state.categories,
            selectedDate: state.selectedDate,
            embedded: embedded,
          );
        case 2:
          return WeekViewTimeline(
            schedules: state.currentSchedules,
            categories: state.categories,
            selectedDate: state.selectedDate,
            weeklyCache: state.weeklyCache,
            embedded: embedded,
          );
        case 3:
          return MonthViewTimeline(
            schedules: state.currentSchedules,
            categories: state.categories,
            selectedDate: state.selectedDate,
            weeklyCache: state.weeklyCache,
            embedded: embedded,
            onDateSelected: (date) {
              context.read<TimelineBloc>().add(ChangeSelectedDate(date));
            },
          );
        default:
          return VerticalTimeline(
            schedules: state.currentSchedules,
            categories: state.categories,
            selectedDate: state.selectedDate,
            embedded: embedded,
          );
      }
    }
    if (state is TimelineError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'Không thể tải lịch: ${state.message}',
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      );
    }
    return const Center(child: Text('Không có dữ liệu'));
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<TimelineBloc>(),
          child: const SearchPage(),
        ),
      ),
    );
  }

  void _openCompletionStats() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<TimelineBloc>(),
          child: const CompletionStatsPage(),
        ),
      ),
    );
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ProfilePage()),
    );
  }

  Future<void> _logout() async {
    await sl<AuthService>().logout();
    if (!mounted) return;
    context.go('/login');
  }

  void _openQuickAdd() {
    final timelineBloc = context.read<TimelineBloc>();
    if (kIsWeb) {
      Navigator.of(context).push(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => BlocProvider.value(
            value: timelineBloc,
            child: const QuickAddPage(),
          ),
        ),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => BlocProvider.value(
        value: timelineBloc,
        child: const QuickAddBottomSheet(),
      ),
    );
  }

  void _jumpToToday() {
    final today = DateTime.now();
    context.read<TimelineBloc>().add(
      ChangeSelectedDate(DateTime(today.year, today.month, today.day)),
    );
  }

  void _shiftSelectedDate(int delta) {
    final state = context.read<TimelineBloc>().state;
    if (state is! TimelineLoaded) return;

    final selectedDate = state.selectedDate;
    final shiftedDate = switch (_viewMode) {
      2 => DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day + (delta * 7),
        ),
      3 => DateTime(
          selectedDate.year,
          selectedDate.month + delta,
          selectedDate.day,
        ),
      _ => DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day + delta,
        ),
    };

    context.read<TimelineBloc>().add(ChangeSelectedDate(shiftedDate));
  }

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _HomeTabBar extends StatelessWidget {
  const _HomeTabBar({required this.controller});

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.36),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: TabBar(
          controller: controller,
          dividerColor: Colors.transparent,
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: scheme.primary.withValues(alpha: 0.24),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          labelColor: scheme.onPrimary,
          unselectedLabelColor: scheme.onSurfaceVariant,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800),
          tabs: const [
            Tab(
              icon: Icon(Icons.calendar_today_outlined),
              text: 'Lịch',
            ),
            Tab(
              icon: Icon(Icons.space_dashboard_outlined),
              text: 'Tổng quan',
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationBanner extends StatelessWidget {
  const _NotificationBanner({
    required this.onPressed,
    required this.compact,
  });

  final VoidCallback onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 16,
        vertical: compact ? 10 : 12,
      ),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(Icons.notifications_off_outlined, color: scheme.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              compact
                  ? 'Bạn đang tắt thông báo'
                  : 'Bạn đang tắt thông báo. Bật lại để nhận nhắc lịch đúng lúc.',
              maxLines: compact ? 1 : 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: scheme.onErrorContainer),
            ),
          ),
          TextButton(
            onPressed: onPressed,
            child: const Text('Bật lại'),
          ),
        ],
      ),
    );
  }
}

class _CompactStatPill extends StatelessWidget {
  const _CompactStatPill({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
        ],
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.24),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DateNavigatorCard extends StatelessWidget {
  const _DateNavigatorCard({
    required this.viewMode,
    required this.selectedDate,
    required this.onPrevious,
    required this.onToday,
    required this.onNext,
  });

  final int viewMode;
  final DateTime selectedDate;
  final VoidCallback onPrevious;
  final VoidCallback onToday;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final compact = MediaQuery.of(context).size.width < 640;
    final title = switch (viewMode) {
      1 => 'Danh sách lịch',
      2 => 'Lịch theo tuần',
      3 => 'Lịch theo tháng',
      _ => 'Lịch trong ngày',
    };
    final subtitle = switch (viewMode) {
      2 => _formatWeekRange(selectedDate),
      3 => ScheduleDisplayUtils.formatMonthYear(selectedDate),
      _ => ScheduleDisplayUtils.formatDate(selectedDate),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: compact
          ? Column(
              children: [
                Row(
                  children: [
                    _NavButton(icon: Icons.chevron_left, onTap: onPrevious),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    _NavButton(icon: Icons.chevron_right, onTap: onNext),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonal(
                    onPressed: onToday,
                    child: const Text('Hôm nay'),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                _NavButton(icon: Icons.chevron_left, onTap: onPrevious),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton.tonal(
                  onPressed: onToday,
                  child: const Text('Hôm nay'),
                ),
                const SizedBox(width: 10),
                _NavButton(icon: Icons.chevron_right, onTap: onNext),
              ],
            ),
    );
  }

  static String _formatWeekRange(DateTime selectedDate) {
    final weekStart = selectedDate.subtract(
      Duration(days: selectedDate.weekday - 1),
    );
    final weekEnd = weekStart.add(const Duration(days: 6));
    return '${ScheduleDisplayUtils.formatDate(weekStart)} - ${ScheduleDisplayUtils.formatDate(weekEnd)}';
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        child: Icon(icon),
      ),
    );
  }
}
