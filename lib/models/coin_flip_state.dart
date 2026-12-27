// lib/models/coin_flip_state.dart

enum CoinSide {
  heads,
  tails;

  String get label => this == CoinSide.heads ? 'Heads' : 'Tails';
  String get shortLabel => this == CoinSide.heads ? 'H' : 'T';
}

class CoinFlipState {
  final CoinSide currentSide;
  final int headsCount;
  final int tailsCount;
  final CoinSide? streakSide;
  final int streakCount;
  final List<CoinSide> history;

  static const int maxHistoryLength = 10;

  const CoinFlipState({
    this.currentSide = CoinSide.heads,
    this.headsCount = 0,
    this.tailsCount = 0,
    this.streakSide,
    this.streakCount = 0,
    this.history = const [],
  });

  int get totalFlips => headsCount + tailsCount;

  CoinFlipState recordFlip(CoinSide result) {
    final nextStreakCount = streakSide == result ? streakCount + 1 : 1;
    final nextHistory = <CoinSide>[result, ...history];
    if (nextHistory.length > maxHistoryLength) {
      nextHistory.removeLast();
    }

    return CoinFlipState(
      currentSide: result,
      headsCount: headsCount + (result == CoinSide.heads ? 1 : 0),
      tailsCount: tailsCount + (result == CoinSide.tails ? 1 : 0),
      streakSide: result,
      streakCount: nextStreakCount,
      history: List.unmodifiable(nextHistory),
    );
  }

  CoinFlipState reset() => const CoinFlipState();
}
