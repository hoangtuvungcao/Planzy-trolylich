import 'dart:async';
import 'dart:collection';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../../core/network/api_client.dart';
import '../../core/auth/session_controller.dart';

/// Trạng thái kết nối
enum ConnectionState { online, offline, syncing }

/// Loại operation cần sync
enum SyncOperationType {
  toggleComplete,
  addEvent,
  updateEvent,
  deleteEvent,
  addSchedule,
  updateSchedule,
  deleteSchedule,
}

/// Operation chờ sync
class PendingOperation {
  final String id;
  final SyncOperationType type;
  final Map<String, dynamic> data;
  final DateTime timestamp;
  int retryCount;

  PendingOperation({
    required this.id,
    required this.type,
    required this.data,
    required this.timestamp,
    this.retryCount = 0,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'data': data,
    'timestamp': timestamp.toIso8601String(),
    'retryCount': retryCount,
  };

  factory PendingOperation.fromJson(Map<String, dynamic> json) {
    return PendingOperation(
      id: json['id'],
      type: SyncOperationType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => SyncOperationType.toggleComplete,
      ),
      data: Map<String, dynamic>.from(json['data']),
      timestamp: DateTime.parse(json['timestamp']),
      retryCount: json['retryCount'] ?? 0,
    );
  }
}

/// Callback khi sync thành công/thất bại
typedef SyncSuccessCallback = void Function(PendingOperation operation, dynamic result);
typedef SyncFailureCallback = void Function(PendingOperation operation, dynamic error);

/// Manager xử lý real-time sync với optimistic updates và offline queue
class RealTimeSyncManager {
  final ApiClient apiClient;
  final SessionController sessionController;
  final Connectivity _connectivity = Connectivity();
  
  // Queue cho offline operations
  final Queue<PendingOperation> _pendingQueue = Queue<PendingOperation>();
  
  // Trạng thái kết nối
  ConnectionState _connectionState = ConnectionState.online;
  ConnectionState get connectionState => _connectionState;
  
  // Debounce timers
  final Map<String, Timer> _debounceTimers = {};
  
  // Subscriptions
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _backgroundSyncTimer;
  
  // Callbacks
  final List<SyncSuccessCallback> _successCallbacks = [];
  final List<SyncFailureCallback> _failureCallbacks = [];
  
  // Background sync settings
  static const Duration _backgroundSyncInterval = Duration(minutes: 2);
  static const int _maxRetries = 3;
  static const Duration _debounceDelay = Duration(milliseconds: 300);
  
  // Optimistic cache cho pending operations
  final Map<String, dynamic> _optimisticCache = {};
  
  bool _isSyncing = false;
  bool get isSyncing => _isSyncing;

  RealTimeSyncManager({
    required this.apiClient,
    required this.sessionController,
  });

  /// Khởi tạo manager
  Future<void> initialize() async {
    // Kiểm tra kết nối ban đầu
    await _checkConnection();
    
    // Lắng nghe thay đổi kết nối
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _onConnectivityChanged,
    );
    
    // Bắt đầu background sync
    _startBackgroundSync();
  }

  /// Dispose resources
  void dispose() {
    _connectivitySubscription?.cancel();
    _backgroundSyncTimer?.cancel();
    for (final timer in _debounceTimers.values) {
      timer.cancel();
    }
    _debounceTimers.clear();
  }

  /// Kiểm tra kết nối
  Future<void> _checkConnection() async {
    final results = await _connectivity.checkConnectivity();
    // Lấy kết quả đầu tiên hoặc none nếu empty
    final result = results.isNotEmpty ? results.first : ConnectivityResult.none;
    _updateConnectionState(result);
  }

  /// Xử lý thay đổi kết nối
  void _onConnectivityChanged(List<ConnectivityResult> results) {
    final result = results.isNotEmpty ? results.first : ConnectivityResult.none;
    final previousState = _connectionState;
    _updateConnectionState(result);
    
    // Nếu vừa online lại, sync pending operations
    if (previousState == ConnectionState.offline && 
        _connectionState == ConnectionState.online) {
      _syncPendingOperations();
    }
  }

  /// Cập nhật trạng thái kết nối
  void _updateConnectionState(ConnectivityResult result) {
    if (result == ConnectivityResult.none) {
      _connectionState = ConnectionState.offline;
    } else if (_isSyncing) {
      _connectionState = ConnectionState.syncing;
    } else {
      _connectionState = ConnectionState.online;
    }
  }

  /// Thêm callback khi sync thành công
  void onSyncSuccess(SyncSuccessCallback callback) {
    _successCallbacks.add(callback);
  }

  /// Thêm callback khi sync thất bại
  void onSyncFailure(SyncFailureCallback callback) {
    _failureCallbacks.add(callback);
  }

  /// Xóa callbacks
  void removeCallbacks() {
    _successCallbacks.clear();
    _failureCallbacks.clear();
  }

  /// Queue một operation để sync (hỗ trợ offline)
  Future<void> queueOperation({
    required SyncOperationType type,
    required Map<String, dynamic> data,
    String? operationId,
  }) async {
    final id = operationId ?? '${type.name}_${DateTime.now().millisecondsSinceEpoch}';
    
    final operation = PendingOperation(
      id: id,
      type: type,
      data: data,
      timestamp: DateTime.now(),
    );
    
    // Nếu offline, thêm vào queue
    if (_connectionState == ConnectionState.offline) {
      _pendingQueue.add(operation);
      return;
    }
    
    // Nếu online, sync ngay
    await _executeOperation(operation);
  }

  /// Debounced operation - gộp nhiều rapid actions
  Future<void> queueDebouncedOperation({
    required SyncOperationType type,
    required Map<String, dynamic> data,
    required String debounceKey,
    Duration? delay,
  }) async {
    // Hủy timer cũ nếu có
    _debounceTimers[debounceKey]?.cancel();
    
    // Tạo timer mới
    _debounceTimers[debounceKey] = Timer(
      delay ?? _debounceDelay,
      () async {
        _debounceTimers.remove(debounceKey);
        await queueOperation(type: type, data: data);
      },
    );
  }

  /// Optimistic update - cập nhật UI ngay lập tức
  void setOptimisticValue(String key, dynamic value) {
    _optimisticCache[key] = value;
  }

  /// Lấy optimistic value
  T? getOptimisticValue<T>(String key) {
    return _optimisticCache[key] as T?;
  }

  /// Xóa optimistic value
  void clearOptimisticValue(String key) {
    _optimisticCache.remove(key);
  }

  /// Rollback optimistic update khi lỗi
  void rollbackOptimisticUpdate(String key, dynamic originalValue) {
    _optimisticCache[key] = originalValue;
    // Trigger lại UI update với giá trị gốc
    _notifyCallbacks(
      PendingOperation(
        id: 'rollback_$key',
        type: SyncOperationType.toggleComplete,
        data: {'key': key, 'value': originalValue},
        timestamp: DateTime.now(),
      ),
      null,
      isSuccess: false,
    );
  }

  /// Thực thi một operation
  Future<void> _executeOperation(PendingOperation operation) async {
    try {
      _isSyncing = true;
      final connResults = await _connectivity.checkConnectivity();
      _updateConnectionState(connResults.isNotEmpty ? connResults.first : ConnectivityResult.none);
      
      final result = await _callApi(operation);
      
      // Notify success
      _notifyCallbacks(operation, result, isSuccess: true);
      
    } catch (e) {
      operation.retryCount++;
      
      if (operation.retryCount < _maxRetries) {
        // Retry sau 2 giây
        await Future.delayed(const Duration(seconds: 2));
        await _executeOperation(operation);
      } else {
        // Max retries reached, thêm vào queue để sync sau
        _pendingQueue.add(operation);
        _notifyCallbacks(operation, e, isSuccess: false);
      }
    } finally {
      _isSyncing = false;
      final finalResults = await _connectivity.checkConnectivity();
      _updateConnectionState(finalResults.isNotEmpty ? finalResults.first : ConnectivityResult.none);
    }
  }

  /// Gọi API tương ứng với operation type
  Future<dynamic> _callApi(PendingOperation operation) async {
    final data = operation.data;
    
    switch (operation.type) {
      case SyncOperationType.toggleComplete:
        return await apiClient.patch(
          '/events/${data['eventId']}/complete',
          body: {'isDone': data['isDone']},
        );
        
      case SyncOperationType.addEvent:
        return await apiClient.post('/events', body: data);
        
      case SyncOperationType.updateEvent:
        return await apiClient.put('/events/${data['id']}', body: data);
        
      case SyncOperationType.deleteEvent:
        return await apiClient.delete('/events/${data['id']}');
        
      case SyncOperationType.addSchedule:
        return await apiClient.post('/fixed-schedules', body: data);
        
      case SyncOperationType.updateSchedule:
        return await apiClient.put('/fixed-schedules/${data['id']}', body: data);
        
      case SyncOperationType.deleteSchedule:
        return await apiClient.delete('/fixed-schedules/${data['id']}');
    }
  }

  /// Sync tất cả pending operations
  Future<void> _syncPendingOperations() async {
    if (_pendingQueue.isEmpty || _connectionState != ConnectionState.online) {
      return;
    }
    
    _isSyncing = true;
    final checkResults = await _connectivity.checkConnectivity();
    _updateConnectionState(checkResults.isNotEmpty ? checkResults.first : ConnectivityResult.none);
    
    final operations = List<PendingOperation>.from(_pendingQueue);
    _pendingQueue.clear();
    
    for (final operation in operations) {
      await _executeOperation(operation);
    }
    
    _isSyncing = false;
    final finalCheck = await _connectivity.checkConnectivity();
    _updateConnectionState(finalCheck.isNotEmpty ? finalCheck.first : ConnectivityResult.none);
  }

  /// Bắt đầu background sync
  void _startBackgroundSync() {
    _backgroundSyncTimer?.cancel();
    _backgroundSyncTimer = Timer.periodic(
      _backgroundSyncInterval,
      (_) => _performBackgroundSync(),
    );
  }

  /// Thực hiện background sync
  Future<void> _performBackgroundSync() async {
    // 1. Sync pending operations trước
    await _syncPendingOperations();
    
    // 2. Kiểm tra updates từ server (cho cross-device sync)
    // TODO: Implement server-side timestamp checking
  }

  /// Force sync ngay lập tức
  Future<void> forceSync() async {
    await _syncPendingOperations();
  }

  /// Lấy danh sách pending operations (cho UI hiển thị)
  List<PendingOperation> get pendingOperations => 
      List.unmodifiable(_pendingQueue);

  /// Notify callbacks
  void _notifyCallbacks(PendingOperation operation, dynamic data, 
      {required bool isSuccess}) {
    if (isSuccess) {
      for (final callback in _successCallbacks) {
        callback(operation, data);
      }
    } else {
      for (final callback in _failureCallbacks) {
        callback(operation, data);
      }
    }
  }

  /// Kiểm tra có pending operations không
  bool get hasPendingOperations => _pendingQueue.isNotEmpty;

  /// Lấy số lượng pending operations
  int get pendingCount => _pendingQueue.length;
}

/// Extension để dễ sử dụng với BLoC
extension RealTimeSyncExtension on RealTimeSyncManager {
  /// Toggle event completion với optimistic update
  Future<void> toggleEventComplete({
    required int eventId,
    required bool isDone,
    required bool currentUiState,
  }) async {
    // Optimistic update
    final cacheKey = 'event_$eventId';
    setOptimisticValue(cacheKey, isDone);
    
    try {
      await queueDebouncedOperation(
        type: SyncOperationType.toggleComplete,
        data: {'eventId': eventId, 'isDone': isDone},
        debounceKey: 'toggle_$eventId',
      );
    } catch (e) {
      // Rollback nếu lỗi
      rollbackOptimisticUpdate(cacheKey, currentUiState);
      rethrow;
    }
  }
}
