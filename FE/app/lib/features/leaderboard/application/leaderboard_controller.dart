import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/leaderboard_repository.dart';
import '../domain/leaderboard_entry.dart';
import '../../../core/network/api_client.dart';

sealed class LeaderboardState {
  const LeaderboardState();
}

class LeaderboardLoading extends LeaderboardState {
  const LeaderboardLoading();
}

class LeaderboardLoaded extends LeaderboardState {
  const LeaderboardLoaded(this.items);
  final List<LeaderboardEntry> items;
}

class LeaderboardError extends LeaderboardState {
  const LeaderboardError(this.message);
  final String message;
}

class LeaderboardController extends StateNotifier<LeaderboardState> {
  LeaderboardController(this._repo) : super(const LeaderboardLoading());

  final LeaderboardRepository _repo;

  Future<void> load() async {
    state = const LeaderboardLoading();
    try {
      final data = await _repo.fetchTop();
      state = LeaderboardLoaded(data);
    } catch (e) {
      state = LeaderboardError(e.toString());
    }
  }
}

final _apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final leaderboardRepositoryProvider = Provider<LeaderboardRepository>(
  (ref) => LeaderboardRepositoryImpl(ref.watch(_apiClientProvider)),
);

final leaderboardControllerProvider =
    StateNotifierProvider<LeaderboardController, LeaderboardState>(
      (ref) =>
          LeaderboardController(ref.watch(leaderboardRepositoryProvider))
            ..load(),
    );
