import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/auth/session_controller.dart';
import 'core/di/injection_container.dart' as di;
import 'core/theme/app_theme.dart';
import 'presentation/bloc/timeline_bloc.dart';
import 'presentation/pages/login_page.dart';
import 'presentation/pages/register_page.dart';
import 'presentation/pages/timeline_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installFlutterWebInsetsGuard();
  await di.init();
  runApp(const MyApp());
}

void _installFlutterWebInsetsGuard() {
  if (!kIsWeb) return;

  final previousFlutterError = FlutterError.onError;
  FlutterError.onError = (details) {
    if (_isKnownWebInsetsError(details.exception)) {
      debugPrint(
        'Ignored Flutter web keyboard inset assertion: ${details.exception}',
      );
      return;
    }
    previousFlutterError?.call(details);
  };

  final previousPlatformError = ui.PlatformDispatcher.instance.onError;
  ui.PlatformDispatcher.instance.onError = (error, stack) {
    if (_isKnownWebInsetsError(error)) {
      debugPrint('Ignored PlatformDispatcher error: $error');
      return true;
    }
    return previousPlatformError?.call(error, stack) ?? false;
  };
}

bool _isKnownWebInsetsError(Object error) {
  final message = error.toString();
  return message.contains('ViewInsets cannot be negative') ||
      message.contains('_viewInsets.isNonNegative');
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final session = di.sl<SessionController>();
    _router = GoRouter(
      initialLocation: '/',
      refreshListenable: session,
      redirect: (context, state) {
        final authenticated = session.isAuthenticated;
        final inAuthRoute =
            state.matchedLocation == '/login' ||
            state.matchedLocation == '/register';

        if (!authenticated && !inAuthRoute) {
          return '/login';
        }

        if (authenticated && inAuthRoute) {
          return '/';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterPage(),
        ),
        GoRoute(
          path: '/',
          builder: (context, state) => BlocProvider(
            create: (_) =>
                di.sl<TimelineBloc>()..add(LoadTimeline(DateTime.now())),
            child: const TimelinePage(),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Lịch học & công việc',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
