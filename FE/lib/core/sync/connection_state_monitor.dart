import 'dart:async';

import 'package:flutter/material.dart';

import 'real_time_sync_manager.dart' as sync;

/// Widget hiển thị trạng thái kết nối và pending operations
class ConnectionStateMonitor extends StatefulWidget {
  final sync.RealTimeSyncManager syncManager;
  final Widget child;

  const ConnectionStateMonitor({
    super.key,
    required this.syncManager,
    required this.child,
  });

  @override
  State<ConnectionStateMonitor> createState() => _ConnectionStateMonitorState();
}

class _ConnectionStateMonitorState extends State<ConnectionStateMonitor>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  bool _showBanner = false;
  String _bannerMessage = '';
  Color _bannerColor = Colors.green;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Listen to connection state changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkConnectionState();
    });
  }

  Future<void> _checkConnectionState() async {
    final state = widget.syncManager.connectionState;
    _updateBanner(state);
  }

  void _updateBanner(sync.ConnectionState state) {
    switch (state) {
      case sync.ConnectionState.online:
        if (widget.syncManager.hasPendingOperations) {
          _show(
            message: 'Đang đồng bộ ${widget.syncManager.pendingCount} thay đổi...',
            color: Colors.orange,
          );
        } else {
          _hide();
        }
        break;
      case sync.ConnectionState.offline:
        _show(
          message: 'Không có kết nối - ${widget.syncManager.pendingCount} thay đổi đang chờ',
          color: Colors.red,
        );
        break;
      case sync.ConnectionState.syncing:
        _show(
          message: 'Đang đồng bộ...',
          color: Colors.blue,
        );
        break;
    }
  }

  void _show({required String message, required Color color}) {
    if (_bannerMessage == message && _showBanner && _bannerColor == color) {
      return;
    }

    _hideTimer?.cancel();
    setState(() {
      _bannerMessage = message;
      _bannerColor = color;
      _showBanner = true;
    });
    _animationController.forward();
  }

  void _hide() {
    if (!_showBanner) return;
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      _animationController.reverse().then((_) {
        if (mounted) {
          setState(() {
            _showBanner = false;
          });
        }
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_showBanner)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SizeTransition(
              sizeFactor: _animation,
              axisAlignment: -1.0,
              child: Material(
                elevation: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  color: _bannerColor,
                  child: SafeArea(
                    bottom: false,
                    child: Row(
                      children: [
                        Icon(
                          _bannerColor == Colors.red
                              ? Icons.wifi_off
                              : _bannerColor == Colors.orange
                                  ? Icons.sync
                                  : Icons.wifi,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _bannerMessage,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (widget.syncManager.hasPendingOperations)
                          TextButton(
                            onPressed: () {
                              widget.syncManager.forceSync();
                            },
                            child: const Text(
                              'SYNC NGAY',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Floating indicator cho trạng thái pending operations
class PendingOperationsIndicator extends StatelessWidget {
  final sync.RealTimeSyncManager syncManager;
  final VoidCallback? onTap;

  const PendingOperationsIndicator({
    super.key,
    required this.syncManager,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: Stream.periodic(
        const Duration(seconds: 1),
        (_) => syncManager.pendingCount,
      ),
      builder: (context, snapshot) {
        final count = syncManager.pendingCount;
        if (count == 0) return const SizedBox.shrink();

        return GestureDetector(
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: syncManager.connectionState == sync.ConnectionState.offline
                  ? Colors.red
                  : Colors.orange,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (syncManager.isSyncing)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                else
                  Icon(
                    syncManager.connectionState == sync.ConnectionState.offline
                        ? Icons.wifi_off
                        : Icons.sync,
                    color: Colors.white,
                    size: 16,
                  ),
                const SizedBox(width: 6),
                Text(
                  '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Dialog hiển thị chi tiết pending operations
class PendingOperationsDialog extends StatelessWidget {
  final sync.RealTimeSyncManager syncManager;

  const PendingOperationsDialog({
    super.key,
    required this.syncManager,
  });

  @override
  Widget build(BuildContext context) {
    final operations = syncManager.pendingOperations;

    return AlertDialog(
      title: const Text('Thay đổi đang chờ đồng bộ'),
      content: SizedBox(
        width: double.maxFinite,
        child: operations.isEmpty
            ? const Text('Không có thay đổi nào đang chờ.')
            : ListView.builder(
                shrinkWrap: true,
                itemCount: operations.length,
                itemBuilder: (context, index) {
                  final op = operations[index];
                  return ListTile(
                    leading: Icon(
                      _getIconForType(op.type),
                      color: _getColorForType(op.type),
                    ),
                    title: Text(_getTitleForType(op.type)),
                    subtitle: Text(
                      'Tạo lúc: ${_formatTime(op.timestamp)}\n'
                      'Thử lại: ${op.retryCount}/${3}',
                    ),
                    isThreeLine: true,
                  );
                },
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('ĐÓNG'),
        ),
        if (operations.isNotEmpty)
          ElevatedButton(
            onPressed: () {
              syncManager.forceSync();
              Navigator.of(context).pop();
            },
            child: const Text('SYNC NGAY'),
          ),
      ],
    );
  }

  IconData _getIconForType(sync.SyncOperationType type) {
    switch (type) {
      case sync.SyncOperationType.toggleComplete:
        return Icons.check_circle;
      case sync.SyncOperationType.addEvent:
        return Icons.add_circle;
      case sync.SyncOperationType.updateEvent:
        return Icons.edit;
      case sync.SyncOperationType.deleteEvent:
        return Icons.delete;
      case sync.SyncOperationType.addSchedule:
        return Icons.schedule;
      case sync.SyncOperationType.updateSchedule:
        return Icons.edit_calendar;
      case sync.SyncOperationType.deleteSchedule:
        return Icons.delete_forever;
    }
  }

  Color _getColorForType(sync.SyncOperationType type) {
    switch (type) {
      case sync.SyncOperationType.toggleComplete:
        return Colors.green;
      case sync.SyncOperationType.addEvent:
      case sync.SyncOperationType.addSchedule:
        return Colors.blue;
      case sync.SyncOperationType.updateEvent:
      case sync.SyncOperationType.updateSchedule:
        return Colors.orange;
      case sync.SyncOperationType.deleteEvent:
      case sync.SyncOperationType.deleteSchedule:
        return Colors.red;
    }
  }

  String _getTitleForType(sync.SyncOperationType type) {
    switch (type) {
      case sync.SyncOperationType.toggleComplete:
        return 'Đánh dấu hoàn thành';
      case sync.SyncOperationType.addEvent:
        return 'Thêm sự kiện';
      case sync.SyncOperationType.updateEvent:
        return 'Cập nhật sự kiện';
      case sync.SyncOperationType.deleteEvent:
        return 'Xóa sự kiện';
      case sync.SyncOperationType.addSchedule:
        return 'Thêm lịch cố định';
      case sync.SyncOperationType.updateSchedule:
        return 'Cập nhật lịch cố định';
      case sync.SyncOperationType.deleteSchedule:
        return 'Xóa lịch cố định';
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    
    if (diff.inSeconds < 60) return 'Vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return '${diff.inHours} giờ trước';
    return '${diff.inDays} ngày trước';
  }
}

/// Utility để show pending operations dialog
void showPendingOperationsDialog(
  BuildContext context,
  sync.RealTimeSyncManager syncManager,
) {
  showDialog(
    context: context,
    builder: (context) => PendingOperationsDialog(
      syncManager: syncManager,
    ),
  );
}
