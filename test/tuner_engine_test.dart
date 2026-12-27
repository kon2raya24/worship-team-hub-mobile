import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:worship_team_hub/features/games/tuner_engine.dart';

Float64List _tone(double hz, double amp) => Float64List.fromList([
      for (var i = 0; i < 4096; i++)
        [
          for (final (k, a) in [1.0, 0.8, 0.5, 0.35].indexed)
            amp * a * math.sin(2 * math.pi * hz * (k + 1) * i / 44100 + k),
        ].reduce((a, b) => a + b),
    ]);

void main() {
  test('open strings read in tune at any volume, bass included', () {
    for (final hz in [41.2, 82.41, 110.0, 146.83, 196.0, 246.94, 329.63]) {
      for (final amp in [0.03, 0.15, 0.5]) {
        final cents =
            1200 * math.log(detectPitch(_tone(hz, amp), 44100) / hz) / math.ln2;
        expect(cents.abs(), lessThan(1), reason: '$hz Hz at $amp');
      }
    }
  });

  test('silence has no pitch', () {
    expect(detectPitch(Float64List(4096), 44100), -1);
  });
}
