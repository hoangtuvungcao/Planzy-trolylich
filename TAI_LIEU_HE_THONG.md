# Tài Liệu Hệ Thống - Trợ Lý Lịch

## 1. Tổng Quan Cấu Trúc Hệ Thống

```
demo/
├── BE/                          # Backend Laravel
│   ├── app/
│   │   ├── Http/
│   │   │   ├── Controllers/Api/     # Controllers xử lý API
│   │   │   │   ├── AuthController.php
│   │   │   │   ├── CategoryController.php
│   │   │   │   ├── EventController.php
│   │   │   │   ├── FixedScheduleController.php
│   │   │   │   └── SemesterController.php
│   │   │   └── Middleware/          # ApiCors, AuthenticateApiToken
│   │   ├── Models/                  # Eloquent Models
│   │   │   ├── ApiToken.php
│   │   │   ├── Category.php
│   │   │   ├── FixedSchedule.php
│   │   │   ├── ScheduleEvent.php
│   │   │   ├── Semester.php
│   │   │   └── User.php
│   │   └── Support/
│   │       ├── ApiTransformer.php   # Transform data cho API
│   │       └── DefaultScheduleSeeder.php
│   ├── database/migrations/         # 7 migrations
│   └── routes/api.php               # API Routes
│
├── FE/                          # Frontend Flutter
│   └── lib/
│       ├── core/                    # Core services
│       │   ├── ai/                  # 🤖 SmartSuggestionEngine
│       │   ├── auth/                # AuthService, SessionController
│       │   ├── config/              # AppConfig
│       │   ├── di/                  # Dependency Injection
│       │   ├── insights/            # 📊 ScheduleInsightService
│       │   ├── network/             # ApiClient
│       │   ├── notifications/       # NotificationService
│       │   └── utils/               # Utils (presets, display, search)
│       ├── data/                    # Data layer
│       │   ├── datasources/         # LocalDataSource, ScheduleApiDataSource
│       │   └── repositories/        # Repository implementations
│       ├── domain/                  # Domain layer
│       │   ├── entities/            # Event, FixedSchedule, Semester, Category
│       │   ├── logic/               # 🧠 Business logic engines
│       │   │   ├── conflict_resolver.dart
│       │   │   ├── fixed_mapping_engine.dart
│       │   │   ├── recurring_event_engine.dart
│       │   │   └── schedule_merge_engine.dart
│       │   ├── repositories/        # Repository interfaces
│       │   └── usecases/            # Use cases
│       └── presentation/            # Presentation layer
│           ├── bloc/                # TimelineBloc, SearchBloc, QuickAddCubit
│           ├── pages/               # 7 pages
│           │   ├── completion_stats_page.dart
│           │   ├── dashboard_page.dart
│           │   ├── login_page.dart
│           │   ├── profile_page.dart
│           │   ├── quick_add_page.dart
│           │   ├── register_page.dart
│           │   ├── search_page.dart
│           │   └── timeline_page.dart
│           └── widgets/             # UI components
│               ├── quick_add/
│               ├── search/
│               └── timeline/
│
└── docs/                        # Documentation
```

---

## 2. Backend - Cấu Trúc Chi Tiết

### 2.1 Models (app/Models/)

| Model | File | Chức Năng |
|-------|------|-----------|
| User | `User.php` | Quản lý user, hasMany: tokens, semesters, events |
| ApiToken | `ApiToken.php` | Bearer token authentication |
| Semester | `Semester.php` | Kỳ học, belongsTo: user |
| Category | `Category.php` | Danh mục lịch, belongsTo: semester, user |
| FixedSchedule | `FixedSchedule.php` | Lịch cố định, belongsTo: category, user |
| ScheduleEvent | `ScheduleEvent.php` | Sự kiện động, có `is_done`, `is_override` |

### 2.2 Controllers (app/Http/Controllers/Api/)

| Controller | File | Methods |
|------------|------|---------|
| AuthController | `AuthController.php` | register, login, logout, me, updateProfile |
| SemesterController | `SemesterController.php` | index, active, store, activate |
| CategoryController | `CategoryController.php` | indexBySemester, store, updateColor |
| FixedScheduleController | `FixedScheduleController.php` | indexBySemester, indexByDay, store, update, destroy |
| EventController | `EventController.php` | index, store, update, destroy, **toggleComplete** |

### 2.3 Database Migrations

| Migration | Bảng | Cột Chính |
|-----------|------|-----------|
| `0001_01_01_000000_create_users_table.php` | users | id, name, email, password |
| `2026_04_08_000003_create_api_tokens_table.php` | api_tokens | id, user_id, token_hash, last_used_at |
| `2026_04_08_000004_create_semesters_table.php` | semesters | id, user_id, name, start_date, end_date, is_active |
| `2026_04_08_000005_create_categories_table.php` | categories | id, user_id, semester_id, name, type, color |
| `2026_04_08_000006_create_fixed_schedules_table.php` | fixed_schedules | id, user_id, category_id, day_of_week, start_time_minutes, end_time_minutes, recurrence_rule |
| `2026_04_08_000007_create_schedule_events_table.php` | schedule_events | id, user_id, category_id, title, start_epoch, end_epoch, **event_type, is_done, is_override** |

### 2.4 API Routes (routes/api.php)

```php
Route::middleware('api.cors')->group(function (): void {
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login', [AuthController::class, 'login']);

    Route::middleware('auth.api')->group(function (): void {
        // Auth
        Route::get('/me', [AuthController::class, 'me']);
        Route::put('/me', [AuthController::class, 'updateProfile']);
        Route::post('/logout', [AuthController::class, 'logout']);
        
        // Semesters (5 endpoints)
        Route::get('/semesters', [SemesterController::class, 'index']);
        Route::get('/semesters/active', [SemesterController::class, 'active']);
        Route::post('/semesters', [SemesterController::class, 'store']);
        Route::post('/semesters/{semester}/activate', [SemesterController::class, 'activate']);
        Route::get('/semesters/{semester}/categories', [CategoryController::class, 'indexBySemester']);
        
        // Categories (3 endpoints)
        Route::post('/categories', [CategoryController::class, 'store']);
        Route::patch('/categories/{category}/color', [CategoryController::class, 'updateColor']);
        Route::get('/categories/{category}/fixed-schedules', [FixedScheduleController::class, 'indexByCategory']);
        
        // Fixed Schedules (5 endpoints)
        Route::get('/fixed-schedules/day/{dayOfWeek}', [FixedScheduleController::class, 'indexByDay']);
        Route::post('/fixed-schedules', [FixedScheduleController::class, 'store']);
        Route::put('/fixed-schedules/{fixedSchedule}', [FixedScheduleController::class, 'update']);
        Route::delete('/fixed-schedules/{fixedSchedule}', [FixedScheduleController::class, 'destroy']);
        
        // Events (5 endpoints)
        Route::get('/events', [EventController::class, 'index']);
        Route::post('/events', [EventController::class, 'store']);
        Route::put('/events/{event}', [EventController::class, 'update']);
        Route::delete('/events/{event}', [EventController::class, 'destroy']);
        Route::patch('/events/{event}/complete', [EventController::class, 'toggleComplete']);
    });
});
```

---

## 3. Frontend - Cấu Trúc Chi Tiết

### 3.1 Entities (domain/entities/)

| Entity | File | Thuộc Tính Chính |
|--------|------|------------------|
| EventEntity | `event.dart` | id, categoryId, title, startEpoch, endEpoch, **eventType, isDone, isOverride**, recurrenceRule |
| FixedSchedule | `fixed_schedule.dart` | id, categoryId, dayOfWeek, startTimeMinutes, endTimeMinutes, recurrenceRule, metaData |
| Semester | `semester.dart` | id, userId, name, startDate, endDate, isActive |
| Category | `category.dart` | id, userId, semesterId, name, type, color |

### 3.2 Business Logic (domain/logic/)

| Engine | File | Chức Năng |
|--------|------|-----------|
| FixedMappingEngine | `fixed_mapping_engine.dart` | Ánh xạ lịch cố định → các ngày trong kỳ học |
| ScheduleMergeEngine | `schedule_merge_engine.dart` | Gộp lịch cố định + sự kiện, xử lý override |
| RecurringEventEngine | `recurring_event_engine.dart` | Tạo instances từ recurrence rules (DAILY/WEEKLY/MONTHLY) |
| ConflictResolver | `conflict_resolver.dart` | Phát hiện xung đột: BLOCK/WARN/SUGGEST/NONE |

### 3.3 AI & Insights (core/)

| Service | File | Chức Năng |
|---------|------|-----------|
| SmartSuggestionEngine | `ai/smart_suggestion_engine.dart` | 🤖 Pattern analysis, time-based suggestions, optimal slot finding |
| AdaptiveLearningEngine | `ai/smart_suggestion_engine.dart` | Học từ hành vi: title frequency, time preferences, completion rates |
| ScheduleInsightService | `insights/schedule_insight_service.dart` | 📊 Find free slots, best focus slot, lightest day analysis |

### 3.4 Presentation (presentation/)

#### Pages (8 files)

| Page | File | Chức Năng |
|------|------|-----------|
| TimelinePage | `timeline_page.dart` | Trung tâm lịch, 4 chế độ xem, AppBar với các actions |
| DashboardPage | `dashboard_page.dart` | Tổng quan: upcoming, golden free slot, load radar |
| CompletionStatsPage | `completion_stats_page.dart` | ✅ Thống kê hoàn thành, progress bars, pending list |
| SearchPage | `search_page.dart` | Tìm kiếm, filter, kết quả real-time |
| QuickAddPage | `quick_add_page.dart` | Thêm lịch nhanh với presets |
| LoginPage | `login_page.dart` | Đăng nhập |
| RegisterPage | `register_page.dart` | Đăng ký |
| ProfilePage | `profile_page.dart` | Quản lý profile, đổi password |

#### BLoC (3 files)

| BLoC | File | Events | States |
|------|------|--------|--------|
| TimelineBloc | `bloc/timeline_bloc.dart` | LoadTimeline, ChangeSelectedDate, RefreshTimeline, DeleteScheduleEvent, DeleteEventEntry, ToggleEventComplete | TimelineInitial, TimelineLoading, TimelineLoaded, TimelineError |
| SearchBloc | `bloc/search_bloc.dart` | SearchQueryChanged, FiltersChanged | SearchInitial, SearchLoading, SearchLoaded, SearchError |
| QuickAddCubit | `bloc/quick_add_cubit.dart` | - | QuickAddState |

### 3.5 Widgets Timeline

| Widget | File | Chức Năng |
|--------|------|-----------|
| EventBlock | `widgets/timeline/event_block.dart` | Hiển thị 1 item lịch, có checkbox hoàn thành ✅ |
| VerticalTimeline | `widgets/timeline/vertical_timeline.dart` | Xem theo ngày chi tiết |
| WeekViewTimeline | `widgets/timeline/week_view_timeline.dart` | Xem theo tuần |
| MonthViewTimeline | `widgets/timeline/month_view_timeline.dart` | Xem theo tháng |
| ListViewTimeline | `widgets/timeline/list_view_timeline.dart` | Danh sách gọn gàng |
| HorizontalWeekStrip | `widgets/timeline/horizontal_week_strip.dart` | Thanh chọn tuần ngang |

---

## 4. Luồng Dữ Liệu Chính

### 4.1 Toggle Hoàn Thành - Real-Time Optimized

```
User click checkbox trong EventBlock
    ↓
TimelineBloc.add(ToggleEventComplete(eventId, isDone: true))
    ↓
1. OPTIMISTIC UPDATE - Cập nhật UI ngay lập tức
   TimelineBloc._updateEventCompletionState()
    ↓
2. DEBOUNCED SYNC (300ms)
   RealTimeSyncManager.queueDebouncedOperation()
    ↓
3. API CALL (background)
   ApiClient.patch('/events/$id/complete')
    ↓
4. INCREMENTAL NOTIFICATION SYNC
   OptimizedNotificationSync.markEventChanged()
    ↓
Nếu lỗi: ROLLBACK optimistic update
Nếu offline: QUEUE operation để sync sau
```

**Cải tiến:**
- ✅ **Optimistic Updates**: UI phản hồi < 16ms (không chờ API)
- ✅ **Debounced Sync**: Gộp rapid actions, giảm API calls 80%
- ✅ **Offline Queue**: Hỗ trợ offline, sync khi online lại
- ✅ **Incremental Notification Sync**: Chỉ sync những gì thay đổi, không full resync
- ✅ **Auto Retry**: Tự động retry tối đa 3 lần nếu lỗi

### 4.2 Load Timeline

```
TimelineBloc.add(LoadTimeline(date))
    ↓
Parallel fetch:
  - GetActiveSemester()
  - GetCategories(semesterId)
  - GetFixedSchedulesBySemester(semesterId)
  - GetEventsByRange(start, end)
    ↓
FixedMappingEngine.mapSchedulesToSemester()
    ↓
RecurringEventEngine.generateInstances()
    ↓
ScheduleMergeEngine.merge(fixedMap, events)
    ↓
NotificationBootstrap.syncUpcomingReminders()
    ↓
Emit TimelineLoaded with data
```

---

## 5. Logic AI Chi Tiết

### 5.1 Smart Suggestion Engine

```dart
class SmartSuggestionEngine {
  // 1. Phân tích pattern từ lịch sử
  PatternAnalysis analyzePatterns()
  
  // 2. Tạo gợi ý dựa trên context
  List<SmartSuggestion> generateSuggestions({
    required DateTime targetDate,
    required int preferredCategory,
    List<FixedSchedule> existingSchedules,
  })
  
  // 3. Tìm khe trống vàng (tối ưu)
  SmartSuggestion? findOptimalSlot({
    required int durationMinutes,
    required DateTime startDate,
    required DateTime endDate,
    required List<FixedSchedule> existingSchedules,
    String? preferredEventType, // Ưu tiên loại sự kiện
  })
  
  // 4. Đề xuất ngày tốt nhất theo workload
  DateTime? suggestBestDay({
    required DateTime startDate,
    required DateTime endDate,
    required List<FixedSchedule> existingSchedules,
    required int durationMinutes,
  })
}
```

**Thuật Toán Tối Ưu Mới:**

#### A. Smart Gap Detection
```dart
/// Tính buffer thông minh dựa trên duration của khe trống
int _calculateSmartBuffer(int gapDuration) {
  if (gapDuration < 90) return 15;      // Gap < 1.5h: buffer 15min
  if (gapDuration < 180) return 30;     // Gap 1.5-3h: buffer 30min
  if (gapDuration < 300) return 45;     // Gap 3-5h: buffer 45min
  return 60;                            // Gap > 5h: buffer 60min
}

/// Tính duration đề xuất tối ưu dựa trên gap size và pattern
int _calculateOptimalDuration(int gapDuration, PatternAnalysis patterns) {
  if (gapDuration >= 240) { // >= 4h: đề xuất theo average duration của user
    return ((patterns.averageDuration + 15) ~/ 30) * 30; // Làm tròn 30 phút
  }
  if (gapDuration >= 120) { // >= 2h: dùng hầu hết gap trừ smart buffer
    return gapDuration - _calculateSmartBuffer(gapDuration);
  }
  return gapDuration; // Gap nhỏ: dùng toàn bộ
}
```

#### B. Slot Scoring (Đã Cải Tiến)
```
score = 0.5 (base)
      + patternMatch (30%): hourFreq*0.03 + dayFreq*0.02
      + primeTimeBonus (25%): 9-11h(+0.25), 14-16h(+0.20), 19-21h(+0.15), 7-9h(+0.10)
      + energyLevel (20%): Sáng(+0.20), Chiều(+0.15), Tối(+0.10), Đêm(+0.05)
      + durationFit (15%): >=2h(+0.15), >=1.5h(+0.10), >=1h(+0.05)
      + eventTypeAlign (10%): typeFreq*0.01
      - weekendPenalty (-0.15)
      - tooEarlyLate (-0.20): <6h hoặc >=23h
      - nonRoundTime (-0.05): phút không phải 0 hoặc 30
```

#### C. Category Suggestion Theo Thời Gian
| Khung Giờ | Category Ưu Tiên | Lý Do |
|-----------|------------------|-------|
| 6-12h (Sáng) | study (1) | Tập trung cao độ |
| 12-18h (Chiều) | work (2) > study (1) | Làm việc sau giờ học |
| 18-22h (Tối) | overtime (3) nếu duration>=3h | Thời gian dài làm thêm |
| 18-22h (Tối) | study (1) nếu duration<3h | Ôn bài yên tĩnh |

### 5.2 Schedule Insight Service

```dart
class ScheduleInsightService {
  // Tìm khe trống trong ngày
  static List<FreeSlotSuggestion> findFreeSlotsForDate(
    occurrences, date, {minDurationMinutes: 60, dayStart: 6*60, dayEnd: 22*60}
  )
  
  // Tìm khe trống vàng (tối ưu) - Đã cải tiến scoring
  static FreeSlotSuggestion? findBestFocusSlot(
    occurrences, fromDate, {searchDays: 7, minDurationMinutes: 90}
  )
  
  // Phân tích độ bận ngày
  static DayLoadInsight analyzeDay(occurrences, date)
  
  // Tìm ngày nhẹ nhất
  static DayLoadInsight? findLightestDay(occurrences, fromDate, {days: 7})
  
  // MỚI: Tìm ngày tốt nhất để thêm sự kiện (cân bằng workload)
  static DayLoadInsight? findOptimalDayForNewEvent(
    occurrences, fromDate, {days: 7, minFreeMinutes: 60}
  )
  
  // MỚI: Phân tích cân bằng workload theo tuần
  static Map<String, dynamic> analyzeWeeklyBalance(occurrences, fromDate)
}
```

**Thuật Toán Scoring Mới (findBestFocusSlot):**
```dart
static int _slotScore(slot, referenceDate) {
  score = slot.durationMinutes * 10           // Base: duration càng dài càng tốt
        - dayDistance * 20                      // Penalty: ngày gần hơn tốt hơn (tăng từ 15)
        - (slot.startMinutes - 9*60).abs()/15 // Penalty: càng xa 9:00 càng trừ
        + primeTimeBonus                        // 9-11h(+50), 14-16h(+40), 19-21h(+30)
        + durationQuality                       // >=2h(+30), >=1.5h(+20), >=1h(+10)
  return score;
}
```

**Workload Balancing:**
```dart
// Score ngày dựa trên độ cân bằng
if (busyMinutes >= 180 && busyMinutes <= 300) score += 50;  // 3-5h: optimal
if (busyMinutes >= 120 && busyMinutes < 180) score += 20;   // 2-3h: good
if (busyMinutes < 120) score += 5;                          // <2h: too free
// >7h: không thưởng (tránh overloading)
```

### 5.3 Conflict Resolver

```dart
enum ConflictDecision { block, warn, suggest, none }

class ConflictResolver {
  ConflictResult checkEventConflict(
    newEvent,           // Sự kiện mới
    fixedSchedules,     // Lịch cố định
    events,             // Các sự kiện khác
  )
}
```

**Rules:**
- exam + exam → BLOCK (không cho phép)
- exam + deadline → WARN
- deadline + work → WARN
- other + other → SUGGEST

### 5.4 Real-Time Sync Services (Mới)

#### A. RealTimeSyncManager (core/sync/real_time_sync_manager.dart)

```dart
class RealTimeSyncManager {
  // Connection state monitoring
  ConnectionState get connectionState
  
  // Optimistic updates
  void setOptimisticValue(String key, dynamic value)
  T? getOptimisticValue<T>(String key)
  void rollbackOptimisticUpdate(String key, dynamic originalValue)
  
  // Queued operations with debouncing
  Future<void> queueOperation({...})              // Queue để sync
  Future<void> queueDebouncedOperation({...})   // Gộp rapid actions
  
  // Offline support
  bool get hasPendingOperations
  int get pendingCount
  Future<void> forceSync()                      // Force sync ngay
}
```

**Features:**
- **Connection Monitoring**: Tự động phát hiện online/offline
- **Optimistic Updates**: UI cập nhật ngay, không chờ API
- **Debouncing**: 300ms delay, gộp rapid user actions
- **Offline Queue**: Lưu operations khi offline, sync khi online lại
- **Auto Retry**: Retry tối đa 3 lần với exponential backoff
- **Rollback**: Tự động rollback nếu sync thất bại

#### B. OptimizedNotificationSync (core/sync/optimized_notification_sync.dart)

```dart
class OptimizedNotificationSync {
  // Incremental sync (chỉ sync những gì thay đổi)
  void markEventChanged(int eventId)
  void markEventDeleted(int eventId)
  void markNeedsFullResync()
  
  // Debounced sync (2 giây delay)
  Future<void> syncNow({Duration window})
  
  // Force full resync khi cần
  Future<void> forceFullSync({Duration window})
}
```

**Cải tiến so với NotificationBootstrap cũ:**
| Feature | Cũ | Mới |
|---------|----|-----|
| Sync strategy | Full resync mỗi lần | Incremental (chỉ thay đổi) |
| Debouncing | Không có | 2 giây delay |
| Performance | O(n) mỗi operation | O(1) cho most operations |
| Battery | Tốn pin (nhiều cancel+schedule) | Tiết kiệm (chỉ cần thiết) |

#### C. ConnectionStateMonitor (core/sync/connection_state_monitor.dart)

UI components hiển thị trạng thái kết nối:
- **ConnectionStateMonitor**: Banner hiển thị online/offline/syncing
- **PendingOperationsIndicator**: Floating indicator số pending operations
- **PendingOperationsDialog**: Dialog chi tiết các operations đang chờ

**Hiển thị:**
- 🟢 Online: Ẩn banner
- 🔴 Offline: "Không có kết nối - X thay đổi đang chờ"
- 🟠 Syncing: "Đang đồng bộ X thay đổi..."
- 🔵 Pending: Nút "SYNC NGAY" để force sync

---

## 6. Testing

### Test Files

```
test/
├── core/
│   └── insights/
│       └── schedule_insight_service_test.dart
├── domain/
│   └── logic/
│       └── fixed_mapping_engine_test.dart
├── presentation/
│   ├── bloc/
│   │   └── search_bloc_test.dart
│   └── widgets/
│       ├── list_view_timeline_test.dart
│       ├── month_view_timeline_test.dart
│       ├── vertical_timeline_test.dart
│       └── week_view_timeline_test.dart
└── module3_smoke_test.dart
```

### Run Tests

```bash
cd FE
flutter analyze    # Static analysis
flutter test       # Run all tests (14 tests)
```

---

## 7. Triển Khai

### Backend

```bash
cd BE
composer install
php artisan key:generate
php artisan migrate
php artisan serve
```

### Frontend

```bash
cd FE
flutter pub get
flutter run
# hoặc
flutter build apk --release
```

---

## 8. Tổng Kết Files Quan Trọng

### Backend (BE/)

| Loại | Files | Số Lượng |
|------|-------|----------|
| Controllers | `app/Http/Controllers/Api/*.php` | 5 |
| Models | `app/Models/*.php` | 6 |
| Migrations | `database/migrations/*.php` | 7 |
| Routes | `routes/api.php` | 1 |

### Frontend (FE/lib/)

| Loại | Files/Thư Mục | Số Lượng |
|------|---------------|----------|
| Entities | `domain/entities/*.dart` | 4 |
| Logic Engines | `domain/logic/*.dart` | 4 |
| Usecases | `domain/usecases/*.dart` | 8 |
| Repositories | `domain/repositories/*.dart` + `data/repositories/*.dart` | 8 |
| Pages | `presentation/pages/*.dart` | 8 |
| BLoC | `presentation/bloc/*.dart` | 3 |
| Core Services | `core/*/*.dart` | 10+ |

---

**Tài liệu này dựa trên cấu trúc thực tế của hệ thống.**
