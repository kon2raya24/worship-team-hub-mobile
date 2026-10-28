import 'package:flutter_test/flutter_test.dart';
import 'package:worship_team_hub/features/games/fretboard_data.dart';
import 'package:worship_team_hub/features/games/music_data.dart';

ScaleDef _scale(String id) => kScales.firstWhere((s) => s.id == id);

void main() {
  test('spellAbove spells by interval letter, not key preference', () {
    expect(spellAbove('C', letterStepsOf('m3'), 3), 'Eb');
    expect(spellAbove('G', letterStepsOf('m6'), 8), 'Eb');
    expect(spellAbove('C', letterStepsOf('m7'), 10), 'Bb');
    expect(spellAbove('D', letterStepsOf('M7'), 11), 'C#');
    expect(spellAbove('Eb', letterStepsOf('m6'), 8), 'Cb');
    expect(spellAbove('Bb', letterStepsOf('P5'), 7), 'F');
    expect(spellAbove('E', letterStepsOf('P8'), 12), 'E');
  });

  test('minor scales take the relative major signature', () {
    expect(scaleNotes('C', _scale('natural-minor')),
        ['C', 'D', 'Eb', 'F', 'G', 'Ab', 'Bb']);
    expect(scaleNotes('G', _scale('natural-minor')).contains('Bb'), isTrue);
    expect(scaleNotes('E', _scale('natural-minor')).contains('F#'), isTrue);
    expect(scaleNotes('A', _scale('natural-minor')),
        ['A', 'B', 'C', 'D', 'E', 'F', 'G']);
    expect(scaleNotes('G', _scale('major')).contains('F#'), isTrue);
  });
}
