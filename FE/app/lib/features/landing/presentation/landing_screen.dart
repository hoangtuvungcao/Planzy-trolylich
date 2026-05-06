import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../shared/widgets/primary_button.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: Stack(
        children: [
          const _HeroBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.forest, size: 28),
                      const SizedBox(width: 8),
                      Text(
                        'Ba chu khu rung',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => context.go('/leaderboard'),
                        child: const Text('Bang xep hang'),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => context.go('/tutorial'),
                        child: const Text('Huong dan'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Text(
                        'Thong tri khu rung\nvoi ky nang sinh ton',
                        style: textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 450.ms, delay: 100.ms)
                      .move(begin: const Offset(0, 10), end: Offset.zero),
                  const SizedBox(height: 16),
                  Text(
                    'Phien ban app tai hien day du hieu ung va gameplay tu website. San sang chinh phuc leaderboard ngay tren di dong.',
                    style: textTheme.bodyLarge?.copyWith(height: 1.4),
                  ).animate().fadeIn(duration: 500.ms, delay: 200.ms),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      PrimaryButton(
                        label: 'Choi ngay',
                        icon: Icons.play_arrow_rounded,
                        onPressed: () => context.go('/play'),
                      ).animate().fadeIn(duration: 400.ms, delay: 280.ms),
                      const SizedBox(width: 14),
                      OutlinedButton.icon(
                        onPressed: () => context.go('/leaderboard'),
                        icon: const Icon(Icons.emoji_events_outlined),
                        label: const Text('Xem bang hang'),
                      ).animate().fadeIn(duration: 400.ms, delay: 320.ms),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const _FeatureChips(),
                  const Spacer(),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_forward_rounded),
                      onPressed: () => context.go('/play'),
                      tooltip: 'Bat dau choi',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBackground extends StatelessWidget {
  const _HeroBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
      child: Stack(
        children: [
          Positioned(
            right: -60,
            top: 120,
            child: _Bubble(
              radius: 120,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          Positioned(
            left: -40,
            bottom: 140,
            child: _Bubble(
              radius: 80,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          Positioned(
            left: 40,
            top: 80,
            child: _Bubble(
              radius: 30,
              color: Colors.white.withValues(alpha: 0.2),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.radius, required this.color});
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
          width: radius,
          height: radius,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.4),
                blurRadius: 24,
                spreadRadius: 12,
              ),
            ],
          ),
        )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scale(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1.05, 1.05),
          duration: 5.seconds,
        );
  }
}

class _FeatureChips extends StatelessWidget {
  const _FeatureChips();

  @override
  Widget build(BuildContext context) {
    final features = const [
      ('Hieu ung muot', Icons.auto_awesome),
      ('Gameplay goc', Icons.videogame_asset),
      ('Leaderboard realtime', Icons.leaderboard_outlined),
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        for (final (title, icon) in features)
          Chip(
            avatar: Icon(icon, size: 18),
            label: Text(title),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          ).animate().fadeIn(
            duration: 400.ms,
            delay: (features.indexOf((title, icon)) * 80).ms,
          ),
      ],
    );
  }
}
