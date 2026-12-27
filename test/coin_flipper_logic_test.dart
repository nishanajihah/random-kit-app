// test/coin_flipper_logic_test.dart

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:random_kit_app/logics/coin_flipper_logic.dart';
import 'package:random_kit_app/models/coin_flip_state.dart';

void main() {
  group('CoinFlipperLogic', () {
    test('flip always returns "Heads" or "Tails"', () {
      const validOutcomes = ['Heads', 'Tails'];

      for (int i = 0; i < 100; i++) {
        final result = CoinFlipperLogic.flip();
        expect(validOutcomes, contains(result));
      }
    });

    test('flipSide always returns CoinSide.heads or CoinSide.tails', () {
      final rng = Random(42);
      final results = <CoinSide>{};

      for (int i = 0; i < 100; i++) {
        results.add(CoinFlipperLogic.flipSide(rng));
      }

      expect(results, containsAll(CoinSide.values));
    });

    test('targetRotationRadians lands on the exact requested side', () {
      final rng = Random(7);

      for (final from in CoinSide.values) {
        for (final to in CoinSide.values) {
          final startAngle = from == CoinSide.heads ? 0.0 : pi;
          final delta = CoinFlipperLogic.targetRotationRadians(
            fromSide: from,
            toSide: to,
            random: rng,
          );

          expect(delta, greaterThanOrEqualTo(5 * 2 * pi));
          expect(
            CoinFlipperLogic.visibleSideForAngle(startAngle + delta),
            equals(to),
          );
        }
      }
    });

    test('headsPercentage handles zero and non-zero totals', () {
      expect(CoinFlipperLogic.headsPercentage(0, 0), equals(0));
      expect(CoinFlipperLogic.headsPercentage(3, 1), equals(75));
      expect(CoinFlipperLogic.headsPercentage(0, 4), equals(0));
    });
  });

  group('CoinFlipState', () {
    test('recordFlip updates counts, streak, and history cap', () {
      var state = const CoinFlipState();

      for (int i = 0; i < 12; i++) {
        state = state.recordFlip(i.isEven ? CoinSide.heads : CoinSide.tails);
      }

      expect(state.totalFlips, equals(12));
      expect(state.headsCount, equals(6));
      expect(state.tailsCount, equals(6));
      expect(state.streakCount, equals(1));
      expect(state.history.length, equals(CoinFlipState.maxHistoryLength));
      expect(state.history.first, equals(CoinSide.tails));

      final reset = state.reset();
      expect(reset.totalFlips, equals(0));
      expect(reset.history, isEmpty);
      expect(reset.currentSide, equals(CoinSide.heads));
    });
  });
}
