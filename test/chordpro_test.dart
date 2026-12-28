import 'package:flutter_test/flutter_test.dart';
import 'package:worship_team_hub/features/songs/chordpro/chord_line_parse.dart';
import 'package:worship_team_hub/features/songs/chordpro/chordpro.dart';

void main() {
  group('ChordPro.parse', () {
    test('reads {title} and {key} directives', () {
      final song = ChordPro.parse('{title: Amazing Grace}\n{key: G}\n');
      expect(song.title, 'Amazing Grace');
      expect(song.key, 'G');
    });

    test('splits sections on {comment}', () {
      final song = ChordPro.parse(
        '{comment: Verse 1}\n[G]Line one\n{comment: Chorus}\n[C]Line two\n',
      );
      expect(song.sections.length, 2);
      expect(song.sections[0].label, 'Verse 1');
      expect(song.sections[1].label, 'Chorus');
    });

    test('pairs inline chord with following lyric text', () {
      final song = ChordPro.parse('A[G]mazing [C]grace\n');
      final segs = song.sections.first.lines.first.segments;
      // Leading "A" before first chord, then [G]mazing space, then [C]grace
      expect(segs.length, 3);
      expect(segs[0].chord, isNull);
      expect(segs[0].text, 'A');
      expect(segs[1].chord, 'G');
      expect(segs[1].text, 'mazing ');
      expect(segs[2].chord, 'C');
      expect(segs[2].text, 'grace');
    });
  });

  group('ChordPro.transposeChord', () {
    test('shifts simple major chords up', () {
      expect(ChordPro.transposeChord('C', 2, false), 'D');
      expect(ChordPro.transposeChord('G', 2, false), 'A');
      expect(ChordPro.transposeChord('A', 3, false), 'C');
    });

    test('shifts down through zero', () {
      expect(ChordPro.transposeChord('C', -1, false), 'B');
      expect(ChordPro.transposeChord('D', -2, false), 'C');
    });

    test('preserves minor / 7 / sus suffixes', () {
      expect(ChordPro.transposeChord('Am', 2, false), 'Bm');
      expect(ChordPro.transposeChord('Gmaj7', 2, false), 'Amaj7');
      expect(ChordPro.transposeChord('Dsus4', 2, false), 'Esus4');
    });

    test('handles slash chords', () {
      expect(ChordPro.transposeChord('G/B', 2, false), 'A/C#');
      expect(ChordPro.transposeChord('C/E', 5, false), 'F/A');
    });

    test('prefers flats when requested', () {
      expect(ChordPro.transposeChord('C', 1, true), 'Db');
      expect(ChordPro.transposeChord('F', -1, true), 'E');
      expect(ChordPro.transposeChord('Bb', 2, true), 'C');
    });

    test('leaves unrecognized tokens alone', () {
      expect(ChordPro.transposeChord('N.C.', 5, false), 'N.C.');
      expect(ChordPro.transposeChord('', 5, false), '');
    });
  });

  group('ChordPro.semitonesBetween', () {
    test('common up shifts', () {
      expect(ChordPro.semitonesBetween('G', 'A'), 2);
      expect(ChordPro.semitonesBetween('C', 'E'), 4);
      expect(ChordPro.semitonesBetween('G', 'C'), 5);
    });
    test('common down shifts', () {
      expect(ChordPro.semitonesBetween('A', 'G'), -2);
      expect(ChordPro.semitonesBetween('E', 'D'), -2);
    });
    test('wraps to closest direction', () {
      // G → F# could be -1 or +11; should pick -1.
      expect(ChordPro.semitonesBetween('G', 'F#'), -1);
      // G → A# is +3, not -9.
      expect(ChordPro.semitonesBetween('G', 'A#'), 3);
    });
    test('returns 0 for nulls/empties/garbage', () {
      expect(ChordPro.semitonesBetween(null, 'A'), 0);
      expect(ChordPro.semitonesBetween('G', null), 0);
      expect(ChordPro.semitonesBetween('', 'A'), 0);
      expect(ChordPro.semitonesBetween('G', 'N.C.'), 0);
    });
  });

  group('ChordPro.transpose (whole song)', () {
    test('transposes every chord and the key directive', () {
      final song = ChordPro.parse('{key: G}\n[G]hi [Am]there [D]friend\n');
      final transposed = ChordPro.transpose(song, 2);
      expect(transposed.key, 'A');
      final chords = transposed.sections.first.lines.first.segments
          .map((s) => s.chord)
          .whereType<String>()
          .toList();
      expect(chords, ['A', 'Bm', 'E']);
    });

    test('roundtrips identity when semitones = 0', () {
      final input = '{key: D}\n[D]Hello [G]world\n';
      final song = ChordPro.parse(input);
      final back = ChordPro.transpose(song, 0);
      expect(back.key, 'D');
      expect(
        back.sections.first.lines.first.segments.map((s) => s.chord).toList(),
        ['D', 'G'],
      );
    });
  });

  group('fixes', () {
    List<String> chords(ParsedSong s) => [
          for (final sec in s.sections)
            for (final l in sec.lines)
              for (final seg in l.segments)
                if (seg.chord != null) seg.chord!,
        ];

    test('spelling follows the target key (G +3 is Bb, not A#)', () {
      final t = ChordPro.transpose(ChordPro.parse('{key: G}\n[G]a [D]b [Em]c'), 3);
      expect(t.key, 'Bb');
      expect(chords(t), ['Bb', 'F', 'Gm']);
    });

    test('stored key stands in when the chart has no {key}', () {
      final t = ChordPro.transpose(ChordPro.parse('[G]a'), 2, fallbackKey: 'G');
      expect(t.key, 'A');
    });

    test('{soc}/{eoc} label the chorus', () {
      final s = ChordPro.parse('{soc}\n[G]la\n{eoc}');
      expect(s.sections.first.label, 'Chorus');
    });

    test('Cb / E# transpose', () {
      expect(ChordPro.transposeChord('E#', 1, false), 'F#');
      expect(ChordPro.transposeChord('Cb', 1, false), 'C');
    });

    test('converter leaves inline ChordPro alone', () {
      expect(convertChordOverLyrics('[G]Amazing grace'), '[G]Amazing grace');
      expect(convertChordOverLyrics('[Verse 1]'), '{comment: Verse 1}');
    });

    test('chord line + blank + lyric is not merged', () {
      expect(convertChordOverLyrics('G   D\n\nAmazing'), '[G] [D]\n\nAmazing');
    });
  });

  test('section headers in brackets are not transposed', () {
    for (final h in ['Chorus', 'Bridge', 'Ending', 'Break', 'Double Chorus']) {
      expect(ChordPro.transposeChord(h, 2, false), h);
    }
    expect([
      for (final c in ['A7(b9)', 'Bm7b5', 'Cmaj7#11', 'Gsus4', 'C2', 'Dm7/G', 'G major'])
        ChordPro.transposeChord(c, 2, false),
    ], ['B7(b9)', 'C#m7b5', 'Dmaj7#11', 'Asus4', 'D2', 'Em7/A', 'A major']);
  });

  test("a key's color: spellings and relative minors match, a fifth away is the next color", () {
    expect(ChordPro.keyColor('Db'), ChordPro.keyColor('C#'));
    expect(ChordPro.keyColor('Am'), ChordPro.keyColor('C'));
    expect([for (final k in ['C', 'G', 'F', null]) ChordPro.keyColor(k)],
        [0xFFC4A5FB, 0xFFE499DD, 0xFF98B3FF, 0xFFA19DB1]);
  });

  test('chartKey falls back to the key written in the chart', () {
    expect(ChordPro.chartKey('', '{key: G}\n[G]la'), 'G');
    expect(ChordPro.chartKey(null, '{key: G}\n[G]la'), 'G');
    expect(ChordPro.chartKey('D', '{key: G}\n[G]la'), 'D');
  });

  test('{transpose} moves only what follows it, and the setlist key counts it once', () {
    String drawn(ParsedSong s) => [
          for (final sec in s.sections)
            for (final l in sec.lines)
              for (final seg in l.segments) ?seg.chord,
        ].join(' ');
    expect(drawn(ChordPro.parse('{key: G}\n[G]a [C]b\n{transpose: 2}\n[G]c [C]d')), 'G C A D');
    expect(
      drawn(ChordPro.parse(
          '{key: G}\n[G]a\n{transpose: 2}\n[G]b\n{transpose: 3}\n[G]c\n{transpose}\n[G]d')),
      'G A Bb G',
    );
    const top = '{key: G}\n{transpose: 2}\n[G]a [C]b';
    expect(ChordPro.chartKey('G', top), 'A');
    expect(ChordPro.chartKey(null, top), 'A');
    expect(ChordPro.chartKey('D', top), 'D'); // stored by hand: taken as is
    // A key change later on doesn't move where the song starts.
    const change = '{key: G}\n[G]a [C]b\n{key: A}\n[A]c [D]d';
    expect(ChordPro.chartKey('G', change), 'G');
    expect(ChordPro.chartKey(null, change), 'G');
    expect(ChordPro.parse(change).key, 'G');
    expect(ChordPro.chartKey('G', '{transpose: 2}\n{key: G}\n[G]a'), 'A');
    expect(ChordPro.chartKey('G', '{key: G}\n# slow\n{transpose: +2}\n[G]a'), 'A');
    expect(ChordPro.chartKey('G', '{key: G}\n{transpose: 2}\n{transpose: 3}\n[G]a'), 'Bb');
    final up = ChordPro.transpose(ChordPro.parse(top), 1, fallbackKey: 'G');
    expect((drawn(up), up.key), ('Bb Eb', 'Bb'));
  });

  test('sections keep their own label and drop blank lines at the edges', () {
    final song = ChordPro.parse(
      '{title: T}\n\n{start_of_verse: Verse 2}\n\n[G]one\n\ntwo\n\n{end_of_verse}\n\n{soc}\nla\n{eoc}\n',
    );
    expect(song.sections.map((s) => s.label), ['Verse 2', 'Chorus']);
    expect(song.sections.map((s) => s.lines.length), [3, 1]);
  });

  test('words in brackets name a section, chords and short marks stay', () {
    final song = ChordPro.parse('[Verse 1]\n[G]la [N.C.]x\n\n[Chorus]\n[Bm7/F#]la [Bridge] x');
    expect([for (final s in song.sections) s.label], ['Verse 1', 'Chorus']);
    expect([for (final s in song.sections.first.lines.single.segments) s.chord], ['G', 'N.C.']);
    expect([for (final t in ['Bridge', 'Intro', 'Am7', 'D/F#', 'Gsus4', 'N.C.', '4', '*soft']) ChordPro.isLabel(t)],
        [true, true, false, false, false, false, false, false]);
  });
}
