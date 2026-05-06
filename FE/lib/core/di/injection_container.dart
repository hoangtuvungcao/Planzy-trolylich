import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/ai/smart_suggestion_engine.dart';
import '../../core/auth/auth_service.dart';
import '../../core/auth/session_controller.dart';
import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../core/notifications/notification_bootstrap.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/sync/real_time_sync_manager.dart';
import '../../core/sync/optimized_notification_sync.dart';
import '../../data/datasources/local_data_source.dart';
import '../../data/datasources/schedule_api_data_source.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../data/repositories/fixed_schedule_repository_impl.dart';
import '../../data/repositories/semester_repository_impl.dart';
import '../../data/repositories/event_repository_impl.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/repositories/fixed_schedule_repository.dart';
import '../../domain/repositories/semester_repository.dart';
import '../../domain/repositories/event_repository.dart';
import '../../domain/usecases/category_usecases.dart';
import '../../domain/usecases/fixed_schedule_usecases.dart';
import '../../domain/usecases/semester_usecases.dart';
import '../../domain/usecases/event_usecases.dart';
import '../../domain/logic/fixed_mapping_engine.dart';
import '../../domain/logic/schedule_merge_engine.dart';
import '../../domain/logic/conflict_resolver.dart';
import '../../domain/logic/recurring_event_engine.dart';
import '../../presentation/bloc/timeline_bloc.dart';

final sl = GetIt.instance; // sl is service locator

Future<void> init() async {
  // ── 1. External dependencies ──
  final preferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => preferences);
  sl.registerLazySingleton(() => SessionController(sl()));
  sl.registerLazySingleton<http.Client>(() => http.Client());

  // ── 2. Core: Network + Auth ──
  sl.registerLazySingleton(
    () => ApiClient(
      httpClient: sl(),
      sessionController: sl(),
      baseUrl: AppConfig.apiBaseUrl,
    ),
  );
  sl.registerLazySingleton(
    () => AuthService(
      apiClient: sl(),
      sessionController: sl(),
    ),
  );

  // ── 3. Data sources ──
  sl.registerLazySingleton<LocalDataSource>(() => ScheduleApiDataSource(sl()));

  // ── 4. Repositories ──
  sl.registerLazySingleton<SemesterRepository>(
    () => SemesterRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<FixedScheduleRepository>(
    () => FixedScheduleRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<EventRepository>(() => EventRepositoryImpl(sl()));

  // ── 5. Use cases ──
  sl.registerLazySingleton(() => GetActiveSemester(sl()));
  sl.registerLazySingleton(() => CreateSemester(sl()));
  sl.registerLazySingleton(() => GetSemesters(sl()));
  sl.registerLazySingleton(() => SetActiveSemester(sl()));

  sl.registerLazySingleton(() => GetCategories(sl()));
  sl.registerLazySingleton(() => AddCategory(sl()));

  sl.registerLazySingleton(() => GetFixedSchedulesByDay(sl()));
  sl.registerLazySingleton(() => GetFixedSchedules(sl()));
  sl.registerLazySingleton(() => GetFixedSchedulesBySemester(sl()));
  sl.registerLazySingleton(() => AddFixedSchedule(sl()));
  sl.registerLazySingleton(() => UpdateFixedSchedule(sl()));
  sl.registerLazySingleton(() => DeleteFixedSchedule(sl()));

  sl.registerLazySingleton(() => GetEventsByRange(sl()));
  sl.registerLazySingleton(() => AddEvent(sl()));
  sl.registerLazySingleton(() => UpdateEvent(sl()));
  sl.registerLazySingleton(() => DeleteEvent(sl()));
  sl.registerLazySingleton(() => ToggleEventCompletion(sl()));

  // ── 6. Core Logic engines ──
  sl.registerLazySingleton(() => FixedMappingEngine());
  sl.registerLazySingleton(() => ScheduleMergeEngine());
  sl.registerLazySingleton(() => ConflictResolver());
  sl.registerLazySingleton(() => RecurringEventEngine());
  sl.registerLazySingleton(() => NotificationService());

  // ── 7. AI Engine ──
  sl.registerLazySingleton(() => SmartSuggestionEngine());
  sl.registerLazySingleton(() => AdaptiveLearningEngine());

  // ── 8. Notification bootstrap ──
  sl.registerLazySingleton(
    () => NotificationBootstrap(
      notificationService: sl(),
      getActiveSemester: sl(),
      getFixedSchedulesBySemester: sl(),
      getEventsByRange: sl(),
      mappingEngine: sl(),
      mergeEngine: sl(),
      recurringEventEngine: sl(),
    ),
  );

  // ── 9. Real-time sync services ──
  sl.registerLazySingleton(
    () => RealTimeSyncManager(
      apiClient: sl(),
      sessionController: sl(),
    ),
  );
  sl.registerLazySingleton(
    () => OptimizedNotificationSync(
      notificationService: sl(),
      getActiveSemester: sl(),
      getFixedSchedulesBySemester: sl(),
      getEventsByRange: sl(),
      mappingEngine: sl(),
      mergeEngine: sl(),
      recurringEventEngine: sl(),
    ),
  );

  // ── 10. BLoC ──
  sl.registerFactory(
    () => TimelineBloc(
      getActiveSemester: sl(),
      getCategories: sl(),
      getFixedSchedules: sl(),
      getFixedSchedulesBySemester: sl(),
      getEventsByRange: sl(),
      mappingEngine: sl(),
      recurringEventEngine: sl(),
      mergeEngine: sl(),
      deleteFixedSchedule: sl(),
      deleteEvent: sl(),
      toggleEventCompletion: sl(),
      addFixedSchedule: sl(),
      addEvent: sl(),
      notificationBootstrap: sl(),
      syncManager: sl(),
      optimizedNotificationSync: sl(),
    ),
  );

  // ── 11. Initialize async services (SAU khi đã đăng ký hết) ──
  await sl<SessionController>().loadFromStorage();
  await sl<AuthService>().restoreSession();
  await sl<RealTimeSyncManager>().initialize();
  await sl<OptimizedNotificationSync>().initialize();
}
