import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/landing/presentation/landing_screen.dart';
import '../../features/play/presentation/play_screen.dart';
import '../../features/leaderboard/presentation/leaderboard_screen.dart';
import '../../features/tutorial/presentation/tutorial_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'landing',
        builder: (context, state) => const LandingScreen(),
        routes: [
          GoRoute(
            path: 'play',
            name: 'play',
            builder: (context, state) => const PlayScreen(),
          ),
          GoRoute(
            path: 'leaderboard',
            name: 'leaderboard',
            builder: (context, state) => const LeaderboardScreen(),
          ),
          GoRoute(
            path: 'tutorial',
            name: 'tutorial',
            builder: (context, state) => const TutorialScreen(),
          ),
        ],
      ),
    ],
    observers: [HeroController()],
    debugLogDiagnostics: false,
  );
});
