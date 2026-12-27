// lib/logics/coin_flipper_logic.dart

import 'dart:math';

import '../models/coin_flip_state.dart';

class CoinFlipperLogic {
  static final Random _defaultRandom = Random();

  /// Simulates a coin flip and returns `'Heads'` or `'Tails'`.
  static String flip([Random? random]) {
    return flipSide(random).label;
  }

  /// Simulates a fair coin flip and returns a typed [CoinSide].
  static CoinSide flipSide([Random? random]) {
    final rng = random ?? _defaultRandom;
    return rng.nextBool() ? CoinSide.heads : CoinSide.tails;
  }

  /// Calculates the total rotation angle (in radians) around the X-axis
  /// so the coin spins through multiple full turns and lands on [toSide].
  ///
  /// Convention:
  /// - `0` (mod `2π`) shows **Heads**
  /// - `π` (mod `2π`) shows **Tails**
  static double targetRotationRadians({
    required CoinSide fromSide,
    required CoinSide toSide,
    int minFullTurns = 5,
    int maxExtraTurns = 2,
    Random? random,
  }) {
    final rng = random ?? _defaultRandom;
    final extraTurns = maxExtraTurns > 0 ? rng.nextInt(maxExtraTurns + 1) : 0;
    final fullTurns = minFullTurns + extraTurns;

    final startPhase = fromSide == CoinSide.heads ? 0.0 : pi;
    final endPhase = toSide == CoinSide.heads ? 0.0 : pi;

    // Ensure the delta always advances forward by `fullTurns` full rotations
    // plus the exact half-turn needed when switching sides.
    double phaseDelta = endPhase - startPhase;
    if (phaseDelta < 0) {
      phaseDelta += 2 * pi;
    }

    return (fullTurns * 2 * pi) + phaseDelta;
  }

  /// Returns the normalized face visible at a given X-axis [angleRadians].
  static CoinSide visibleSideForAngle(double angleRadians) {
    final normalized = angleRadians % (2 * pi);
    final positive = normalized < 0 ? normalized + 2 * pi : normalized;
    return (positive > pi / 2 && positive < 3 * pi / 2)
        ? CoinSide.tails
        : CoinSide.heads;
  }

  /// Returns the percentage of flips that landed on Heads (0–100).
  static double headsPercentage(int headsCount, int tailsCount) {
    final total = headsCount + tailsCount;
    if (total == 0) return 0;
    return (headsCount / total) * 100;
  }
}
