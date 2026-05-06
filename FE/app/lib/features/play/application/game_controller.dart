import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class GameState {
  final int score;
  final int timeLeft;
  final bool isRunning;

  const GameState({
    required this.score,
    required this.timeLeft,
    required this.isRunning,
  });

  factory GameState.initial() =>
      const GameState(score: 0, timeLeft: 30, isRunning: false);

  GameState copyWith({int? score, int? timeLeft, bool? isRunning}) {
    return GameState(
      score: score ?? this.score,
      timeLeft: timeLeft ?? this.timeLeft,
      isRunning: isRunning ?? this.isRunning,
    );
  }
}

class GameController extends StateNotifier<GameState> {
  GameController() : super(GameState.initial());

  Timer? _ticker;

  void start() {
    _ticker?.cancel();
    state = const GameState(score: 0, timeLeft: 30, isRunning: true);
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      final next = state.timeLeft - 1;
      if (next <= 0) {
        timer.cancel();
        state = state.copyWith(timeLeft: 0, isRunning: false);
      } else {
        state = state.copyWith(timeLeft: next);
      }
    });
  }

  void addScore([int delta = 1]) {
    if (!state.isRunning) return;
    state = state.copyWith(score: state.score + delta);
  }

  void reset() {
    _ticker?.cancel();
    state = GameState.initial();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}

final gameControllerProvider = StateNotifierProvider<GameController, GameState>(
  (ref) => GameController(),
);
