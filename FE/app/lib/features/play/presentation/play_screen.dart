import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/game_controller.dart';
import '../../shared/widgets/primary_button.dart';

class PlayScreen extends ConsumerWidget {
  const PlayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choi ngay'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Reset',
            onPressed: controller.reset,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _StatCard(
                  label: 'Diem',
                  value: game.score.toString(),
                  icon: Icons.local_fire_department,
                ),
                _StatCard(
                  label: 'Thoi gian',
                  value: '${game.timeLeft}s',
                  icon: Icons.timer_outlined,
                ),
                _StatCard(
                  label: 'Trang thai',
                  value: game.isRunning ? 'Dang choi' : 'Tam dung',
                  icon: Icons.podcasts_outlined,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onTap: () => controller.addScore(),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF1B4332),
                        Color(0xFF2D6A4F),
                        Color(0xFF52B788),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 18,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: 30,
                        right: 24,
                        child: _FloatingBadge(
                          label: '+2 combo',
                          delay: 0.4.seconds,
                        ),
                      ),
                      Positioned(
                        bottom: 28,
                        left: 32,
                        child: _FloatingBadge(label: '+1', delay: 0.2.seconds),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            game.isRunning
                                ? 'Cham de thu thap nang luong'
                                : 'Bam Bat dau de choi',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 18),
                          Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.14),
                                  border: Border.all(
                                    color: Colors.white24,
                                    width: 1.5,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.flutter_dash,
                                  color: Colors.white,
                                  size: 42,
                                ),
                              )
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .scale(
                                begin: const Offset(0.96, 0.96),
                                end: const Offset(1.04, 1.04),
                                duration: 900.ms,
                              ),
                          const SizedBox(height: 12),
                          Text(
                            'Tap lien tuc de tang diem nhanh hon',
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(color: Colors.white70),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: game.isRunning ? 'Dang choi...' : 'Bat dau',
                    icon: Icons.play_arrow_rounded,
                    onPressed: game.isRunning ? null : controller.start,
                    expand: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: controller.reset,
                    icon: const Icon(Icons.replay),
                    label: const Text('Choi lai'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
              radius: 16,
              child: Icon(icon, size: 18),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelMedium),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FloatingBadge extends StatelessWidget {
  const _FloatingBadge({required this.label, required this.delay});
  final String label;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return Chip(
          backgroundColor: Colors.white.withValues(alpha: 0.16),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
          label: Text(label, style: const TextStyle(color: Colors.white)),
        )
        .animate()
        .fadeIn(delay: delay, duration: 600.ms)
        .move(begin: const Offset(0, 10), end: Offset.zero)
        .then(delay: 1.seconds)
        .fadeOut(duration: 400.ms);
  }
}
