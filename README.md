# Trợ Lý Lịch

Ứng dụng quản lý thời gian thông minh cho sinh viên và người đi làm Việt Nam.

## Cấu Trúc Hệ Thống

```
demo/
├── BE/                 # Backend Laravel + SQLite
│   ├── app/
│   │   ├── Http/Controllers/Api/     # 5 Controllers
│   │   │   ├── AuthController.php
│   │   │   ├── CategoryController.php
│   │   │   ├── EventController.php          # Có toggleComplete
│   │   │   ├── FixedScheduleController.php
│   │   │   └── SemesterController.php
│   │   ├── Models/                     # 6 Models
│   │   │   ├── ApiToken.php
│   │   │   ├── Category.php
│   │   │   ├── FixedSchedule.php
│   │   │   ├── ScheduleEvent.php            # Có is_done
│   │   │   ├── Semester.php
│   │   │   └── User.php
│   │   └── Support/
│   │       ├── ApiTransformer.php
│   │       └── DefaultScheduleSeeder.php
│   ├── database/migrations/            # 7 Migrations
│   └── routes/api.php                  # 20+ API endpoints
│
├── FE/                 # Frontend Flutter
│   └── lib/
│       ├── core/
│       │   ├── ai/
│       │   │   └── smart_suggestion_engine.dart     # 🤖 AI Engine
│       │   ├── auth/
│       │   │   ├── auth_service.dart
│       │   │   └── session_controller.dart
│       │   ├── config/
│       │   │   └── app_config.dart
│       │   ├── di/
│       │   │   └── injection_container.dart
│       │   ├── insights/
│       │   │   └── schedule_insight_service.dart    # 📊 Insights
│       │   ├── network/
│       │   │   └── api_client.dart
│       │   ├── notifications/
│       │   │   ├── notification_bootstrap.dart
│       │   │   └── notification_service.dart
│       │   ├── sync/                                # ⚡ Real-Time Sync (MỚI)
│       │   │   ├── real_time_sync_manager.dart      # Offline queue + optimistic
│       │   │   ├── optimized_notification_sync.dart # Incremental sync
│       │   │   └── connection_state_monitor.dart    # UI connection state
│       │   └── utils/
│       │       ├── conflict_resolver.dart
│       │       ├── schedule_display_utils.dart
│       │       ├── search_service.dart
│       │       └── vn_schedule_presets.dart         # 🇻🇳 Presets
│       ├── data/
│       │   ├── datasources/
│       │   │   ├── local_data_source.dart
│       │   │   └── schedule_api_data_source.dart    # API calls
│       │   └── repositories/
│       │       ├── category_repository_impl.dart
│       │       ├── event_repository_impl.dart
│       │       ├── fixed_schedule_repository_impl.dart
│       │       └── semester_repository_impl.dart
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── category.dart
│       │   │   ├── event.dart                       # EventEntity có isDone
│       │   │   ├── fixed_schedule.dart
│       │   │   └── semester.dart
│       │   ├── logic/
│       │   │   ├── conflict_resolver.dart           # 🧠 Logic engines
│       │   │   ├── fixed_mapping_engine.dart
│       │   │   ├── recurring_event_engine.dart
│       │   │   └── schedule_merge_engine.dart
│       │   ├── repositories/
│       │   │   ├── category_repository.dart
│       │   │   ├── event_repository.dart
│       │   │   ├── fixed_schedule_repository.dart
│       │   │   └── semester_repository.dart
│       │   └── usecases/
│       │       ├── category_usecases.dart
│       │       ├── event_usecases.dart              # ToggleEventCompletion
│       │       ├── fixed_schedule_usecases.dart
│       │       ├── reminder_usecases.dart
│       │       └── semester_usecases.dart
│       ├── presentation/
│       │   ├── bloc/
│       │   │   ├── quick_add_cubit.dart
│       │   │   ├── search_bloc.dart
│       │   │   └── timeline_bloc.dart               # Có ToggleEventComplete
│       │   ├── pages/
│       │   │   ├── completion_stats_page.dart       # ✅ Thống kê
│       │   │   ├── dashboard_page.dart
│       │   │   ├── login_page.dart
│       │   │   ├── profile_page.dart
│       │   │   ├── quick_add_page.dart
│       │   │   ├── register_page.dart
│       │   │   ├── search_page.dart
│       │   │   └── timeline_page.dart
│       │   └── widgets/
│       │       ├── quick_add/
│       │       ├── search/
│       │       └── timeline/
│       │           ├── event_block.dart             # Checkbox hoàn thành
│       │           ├── horizontal_week_strip.dart
│       │           ├── list_view_timeline.dart
│       │           ├── month_view_timeline.dart
│       │           ├── vertical_timeline.dart
│       │           └── week_view_timeline.dart
│       └── main.dart
│
├── docs/               # Tài liệu thiết kế gốc
└── test/               # Test files (14 tests)
```

## Chạy Hệ Thống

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
```

### Kiểm Tra

```bash
flutter analyze    # No issues found
flutter test       # 14 tests passed
```

## Tài Liệu

- `TAI_LIEU_HE_THONG.md` - Chi tiết cấu trúc hệ thống
- `SLIDE_THUYET_TRINH.md` - Slide thuyết trình (14 slides)

## Tính Năng Chính

- ✅ **Completion Management** - Checkbox hoàn thành, thống kê real-time
- 🤖 **AI Suggestions** - Pattern analysis, optimal slot finding
- 🔍 **Conflict Detection** - BLOCK/WARN/SUGGEST/NONE levels
- 📊 **Insights** - Free slots, day load, lightest day
- ⭐ **Golden Free Slot** - Khe trống vàng với quality indicators (Vàng/Bạc/Đồng), score-based ranking, time context
- ⚡ **Real-Time Sync** - Optimistic updates, offline queue, debounced sync, incremental notification sync
- 🔔 **Notifications** - Local notifications
- 🔍 **Search** - Text + filter

## License

MIT
