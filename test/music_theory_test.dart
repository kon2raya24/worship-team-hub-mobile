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

  test('relative keys, diatonic chords, capo', () {
    expect(relativeMinor('C'), 'Am');
    expect(relativeMinor('F'), 'Dm');
    expect(relativeMinor('Eb'), 'Cm');
    expect(relativeMajor('Gm'), 'Bb');
    expect(relativeMajor('Em'), 'G');
    expect([for (var d = 0; d < 7; d++) diatonicChord('G', d)],
        ['G', 'Am', 'Bm', 'C', 'D', 'Em', 'F#dim']);
    expect(diatonicChord('Bb', 4), 'F');
    expect(shapeWithCapo('G', 3), 'Bb');
    expect(shapeWithCapo('C', 2), 'D');
  });

  test('chordsEqual accepts enharmonics, rejects different chords', () {
    expect(chordsEqual('A#m', 'Bbm'), isTrue);
    expect(chordsEqual('G', 'G'), isTrue);
    expect(chordsEqual('G', 'Gm'), isFalse);
  });

  test('diatonic chords of C major and A harmonic minor', () {
    expect(buildDiatonicChords('C', _scale('major')).map((c) => c.name),
        ['C', 'Dm', 'Em', 'F', 'G', 'Am', 'Bdim']);
    final hm = buildDiatonicChords('A', _scale('harmonic-minor'));
    expect(hm.map((c) => c.quality), contains('aug'));
    expect(buildDiatonicChords('C', _scale('major-pentatonic')), isEmpty);
  });

  test('add9 only where the 9th is a whole step above the root', () {
    final major = buildDiatonicChords('C', _scale('major'));
    expect([for (final c in major) addNinth(c, 'C', _scale('major'))],
        [2, 4, null, 7, 9, 11, null]);
  });

  test('quiz answers agree with the major scale', () {
    const steps = [0, 2, 4, 5, 7, 9, 11];
    const quality = ['', 'm', 'm', '', '', 'm', 'dim'];
    keySignatures.forEach((key, sig) {
      final scale = [for (var i = 0; i < 7; i++) spellAbove(key, i, steps[i])];
      expect({...sig.sharps, ...sig.flats}, scale.where((n) => n.length > 1).toSet(),
          reason: key);
      expect([for (var i = 0; i < 7; i++) diatonicChord(key, i)],
          [for (var i = 0; i < 7; i++) '${scale[i]}${quality[i]}']);
      expect(relativeMinor(key), '${scale[5]}m');
      expect(relativeMajor(relativeMinor(key)), key);
    });
    for (final p in progressions) {
      expect(p.chords, [
        for (final n in p.name.split(' ').first.split('-'))
          diatonicChord('C', romanNumerals.indexOf(n))
      ]);
    }
    for (final i in intervals) {
      expect(
          i.semitones,
          i.short == 'P8'
              ? 12
              : steps[letterStepsOf(i.short)] - (i.short[0] == 'm' ? 1 : 0));
    }
  });
}
