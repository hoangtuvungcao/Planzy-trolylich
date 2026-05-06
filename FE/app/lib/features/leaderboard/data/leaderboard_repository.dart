import 'dart:async';

import '../domain/leaderboard_entry.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';

abstract class LeaderboardRepository {
  Future<List<LeaderboardEntry>> fetchTop();
}

class LeaderboardRepositoryImpl implements LeaderboardRepository {
  LeaderboardRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<LeaderboardEntry>> fetchTop() async {
    if (AppConfig.useMock) {
      return Future.delayed(const Duration(milliseconds: 250), () {
        return const [
          LeaderboardEntry(name: 'Linh', score: 1240, isHot: true),
          LeaderboardEntry(name: 'Nam', score: 1105),
          LeaderboardEntry(name: 'Hoa', score: 980),
          LeaderboardEntry(name: 'Minh', score: 820),
          LeaderboardEntry(name: 'An', score: 780),
        ];
      });
    }

    final res = await _client.dio.get('/leaderboard');
    final data = res.data as List<dynamic>;
    return data
        .map((e) => LeaderboardEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
