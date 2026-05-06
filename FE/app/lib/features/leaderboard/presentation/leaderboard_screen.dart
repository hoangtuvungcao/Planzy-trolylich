import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/leaderboard_controller.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(leaderboardControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Bang xep hang')),
      body: switch (state) {
        LeaderboardLoading() => const Center(
          child: CircularProgressIndicator(),
        ),
        LeaderboardError(:final message) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(message, textAlign: TextAlign.center),
          ),
        ),
        LeaderboardLoaded(:final items) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final entry = items[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('${index + 1}')),
                title: Text(entry.name),
                subtitle: Text('${entry.score} diem'),
                trailing: entry.isHot
                    ? const Icon(
                        Icons.local_fire_department,
                        color: Colors.deepOrange,
                      )
                    : null,
              ),
            );
          },
        ),
      },
    );
  }
}
