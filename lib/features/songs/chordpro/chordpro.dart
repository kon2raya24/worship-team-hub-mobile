/// ChordPro parser, transposer, and view model — mirrors the behavior
/// of chordsheetjs used in the web app, but only the subset the web has
/// ever produced: title / subtitle / key / comment / start_of_X / end_of_X
/// directives, plus inline [Chord] tokens.
library;

const sharpNotes = [
  'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B',
];
const flatNotes = [
  'C', 'Db', 'D', 'Eb', 'E', 'F', 'Gb', 'G', 'Ab', 'A', 'Bb', 'B',
];

const _enharmonics = {'Cb': 11, 'Fb': 4, 'E#': 5, 'B#': 0};

/// Pitch class (0-11) for a note name; null if unrecognized.
int? pitchClass(String note) {
  final s = sharpNotes.indexOf(note);
  if (s != -1) return s;
  final f = flatNotes.indexOf(note);
  return f == -1 ? _enharmonics[note] : f;
}

class ParsedSong {
  ParsedSong({required this.directives, required this.sections});

  final Map<String, String> directives;
  final List<Section> sections;

  String? get title => directives['title'] ?? directives['t'];
  String? get subtitle => directives['subtitle'] ?? directives['st'];
  String? get key => directives['key'];
}

class Section {
  Section({this.label, required this.lines});

  /// e.g. "Verse 1", "Chorus" — derived from {comment} or {start_of_X}.
  final String? label;
  final List<ChordLine> lines;
}

class ChordLine {
  ChordLine(this.segments);

  /// Each segment carries an optional chord and the lyric text that follows
  /// the chord (until the next chord or end of line). For a chord-only line,
  /// segments will have non-null chord and empty text.
  final List<ChordLyric> segments;

  /// Returns true if the line has no chords and no lyric text.
  bool get isBlank =>
      segments.isEmpty ||
      segments.every((s) => (s.chord ?? '').isEmpty && s.text.isEmpty);

  /// Returns true if every segment is chord-only (no lyric text).
  bool get isChordsOnly =>
      segments.isNotEmpty && segments.every((s) => s.text.isEmpty);
}

class ChordLyric {
  ChordLyric({this.chord, this.text = ''});
  String? chord;
  String text;
}

class ChordPro {
  static final _directiveRe = RegExp(r'^\{([^:}]+)(?::\s*(.*?))?\}\s*$');
  static final _inlineChordRe = RegExp(r'\[([^\]]+)\]');

  static final _loneBracket = RegExp(r'^\s*\[([^\]]+)\]\s*$');

  /// Words in brackets, like [Verse 1] or [Bridge], name a section. Shorter marks
  /// such as N.C. or 4 stay with the chords. Same rule as the website.
  static bool isLabel(String text) {
    final root = _parseRoot(text.split('/').first);
    if (root != null && _chordSuffix.hasMatch(root.$2)) return false;
    return !text.startsWith('*') && RegExp(r'^[A-G]|[A-Za-z]{3}').hasMatch(text);
  }

  static ParsedSong parse(String input) {
    final directives = <String, String>{};
    final sections = <Section>[];
    String? currentLabel;
    var currentLines = <ChordLine>[];
    final key = _keyDirective.firstMatch(input)?.group(1);
    var moved = 0; // by the last {transpose: N}, for the lines after it
    int? movedAtStart; // the same, at the first chord

    void flush() {
      // Blank lines at a section's edges only pad the gap between sections.
      while (currentLines.isNotEmpty && currentLines.first.isBlank) {
        currentLines.removeAt(0);
      }
      while (currentLines.isNotEmpty && currentLines.last.isBlank) {
        currentLines.removeLast();
      }
      if (currentLines.isNotEmpty || currentLabel != null) {
        sections.add(Section(label: currentLabel, lines: currentLines));
        currentLabel = null;
        currentLines = [];
      }
    }

    for (final raw in input.split('\n')) {
      final line = raw.replaceAll('\r', '');
      final m = _directiveRe.firstMatch(line.trim());
      if (m != null) {
        final name = m.group(1)!.trim().toLowerCase();
        final value = (m.group(2) ?? '').trim();
        if (name == 'comment' || name == 'c') {
          flush();
          currentLabel = value;
          continue;
        }
        if (name.startsWith('start_of_') || _shortStarts.containsKey(name)) {
          flush();
          currentLabel = value.isNotEmpty
              ? value
              : _shortStarts[name] ??
                  _humanizeSection(name.substring('start_of_'.length));
          continue;
        }
        if (name.startsWith('end_of_') || _shortEnds.contains(name)) {
          flush();
          continue;
        }
        if (name == 'transpose') {
          moved = int.tryParse(value) ?? 0;
          continue;
        }
        // Metadata directive — record and don't render as a line.
        directives[name] = value;
        continue;
      }

      final alone = _loneBracket.firstMatch(line)?.group(1);
      if (alone != null && isLabel(alone)) {
        flush();
        currentLabel = alone.trim();
        continue;
      }

      final parsed = _parseLine(line);
      if (parsed.segments.any((s) => s.chord != null)) movedAtStart ??= moved;
      if (moved != 0) {
        final flats = keyPrefersFlats(transposeChord(key ?? '', moved, false)) ?? false;
        for (final s in parsed.segments) {
          s.chord = s.chord == null ? null : transposeChord(s.chord!, moved, flats);
        }
      }
      currentLines.add(parsed);
    }
    flush();
    // The key the song starts in, whatever it changes to later.
    if (key != null) {
      final n = movedAtStart ?? 0;
      final to = transposeChord(key, n, false);
      directives['key'] =
          n == 0 ? key : transposeChord(key, n, keyPrefersFlats(to) ?? false);
    }

    if (sections.isEmpty) {
      sections.add(Section(lines: const []));
    }
    return ParsedSong(directives: directives, sections: sections);
  }

  static ChordLine _parseLine(String line) {
    if (line.isEmpty) return ChordLine([ChordLyric()]);
    final segments = <ChordLyric>[];
    var cursor = 0;
    for (final m in _inlineChordRe.allMatches(line)) {
      if (m.start > cursor) {
        // Text before this chord — attach to the previous chord (or as a
        // leading bare-text segment).
        final lead = line.substring(cursor, m.start);
        if (segments.isEmpty) {
          segments.add(ChordLyric(text: lead));
        } else {
          segments.last.text += lead;
        }
      }
      segments.add(ChordLyric(chord: m.group(1)));
      cursor = m.end;
    }
    if (cursor < line.length) {
      final tail = line.substring(cursor);
      if (segments.isEmpty) {
        segments.add(ChordLyric(text: tail));
      } else {
        segments.last.text += tail;
      }
    }
    return ChordLine(segments);
  }

  static const _shortStarts = {
    'soc': 'Chorus',
    'sov': 'Verse',
    'sob': 'Bridge',
    'sot': 'Tab',
  };
  static const _shortEnds = {'eoc', 'eov', 'eob', 'eot'};

  static String _humanizeSection(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1).replaceAll('_', ' ');
  }

  /// Returns a new ParsedSong with every chord transposed by [semitones].
  /// Positive = up, negative = down. Sharps vs flats follow the key being
  /// moved *to* (G +3 → Bb, not A#). [fallbackKey] (the song's stored key)
  /// stands in when the chart has no {key} directive, and is written into
  /// the result's key so the displayed key moves with the chords.
  static ParsedSong transpose(
    ParsedSong song,
    int semitones, {
    String? fallbackKey,
  }) {
    if (semitones == 0) return song;
    final key = song.directives['key'] ?? fallbackKey;
    final target =
        key == null || key.isEmpty ? null : transposeChord(key, semitones, false);
    final useFlats =
        (target == null ? null : keyPrefersFlats(target)) ?? _shouldPreferFlats(song);
    final newSections = song.sections.map((sec) {
      final newLines = sec.lines.map((line) {
        final newSegs = line.segments.map((seg) {
          final c = seg.chord;
          return ChordLyric(
            chord: c == null ? null : transposeChord(c, semitones, useFlats),
            text: seg.text,
          );
        }).toList();
        return ChordLine(newSegs);
      }).toList();
      return Section(label: sec.label, lines: newLines);
    }).toList();

    final newDirectives = Map<String, String>.from(song.directives);
    if (key != null && key.isNotEmpty) {
      newDirectives['key'] = transposeChord(key, semitones, useFlats);
    }
    return ParsedSong(directives: newDirectives, sections: newSections);
  }

  /// Whether chords in [key] read with flats: Db/Eb/F/Ab/Bb majors and
  /// Cm/Dm/Ebm/Fm/Gm/Bbm minors. Null if [key] isn't a recognizable key.
  static bool? keyPrefersFlats(String key) {
    final parsed = _parseRoot(key);
    if (parsed == null) return null;
    final (pc, suffix) = parsed;
    final minor = suffix.startsWith('m') && !suffix.startsWith('maj');
    return (minor ? const {0, 2, 3, 5, 7, 10} : const {1, 3, 5, 8, 10})
        .contains(pc);
  }

  // The root or the bass note, not the b in m7b5.
  static final _flatNote = RegExp(r'(^|/)[A-G][b♭]');
  static final _sharpNote = RegExp(r'(^|/)[A-G][#♯]');

  static bool _shouldPreferFlats(ParsedSong song) {
    final key = song.directives['key'] ?? '';
    if (_flatKeys.contains(key)) return true;
    if (_sharpKeys.contains(key)) return false;
    // Scan chord tokens — if more flats than sharps, prefer flats.
    var flats = 0, sharps = 0;
    for (final sec in song.sections) {
      for (final line in sec.lines) {
        for (final seg in line.segments) {
          final c = seg.chord ?? '';
          if (_flatNote.hasMatch(c)) flats++;
          if (_sharpNote.hasMatch(c)) sharps++;
        }
      }
    }
    return flats > sharps;
  }

  // ── Transposition primitives ───────────────────────────────────────────
  static const _flatKeys = {
    'F', 'Bb', 'Eb', 'Ab', 'Db', 'Gb', 'Cb',
    'Dm', 'Gm', 'Cm', 'Fm', 'Bbm', 'Ebm', 'Abm',
  };
  static const _sharpKeys = {
    'G', 'D', 'A', 'E', 'B', 'F#', 'C#',
    'Em', 'Bm', 'F#m', 'C#m', 'G#m', 'D#m', 'A#m',
  };

  /// What may follow a chord's root. Rules out section headers written in
  /// brackets, like [Chorus] or [Bridge], which also start with A–G.
  static final _chordSuffix = RegExp(
    r'^(?:major|minor|maj|min|ma|mi|dim|aug|sus|add|omit|no|alt|dom|[m°øΔ+\-#b♭♯()\d\s,.*|~])*$',
    caseSensitive: false,
  );

  /// Transpose a single chord token (e.g. "G", "Am", "F#m7", "G/B").
  /// Returns the original string unchanged if the token isn't a recognizable
  /// chord (e.g. "N.C.", "Repeat", lowercase notes, etc.).
  static String transposeChord(String chord, int semitones, bool useFlats) {
    if (chord.isEmpty) return chord;
    final slash = chord.indexOf('/');
    if (slash != -1) {
      final root = transposeChord(chord.substring(0, slash), semitones, useFlats);
      final bass = transposeChord(chord.substring(slash + 1), semitones, useFlats);
      return '$root/$bass';
    }
    final parsed = _parseRoot(chord);
    if (parsed == null) return chord;
    final (rootIdx, suffix) = parsed;
    if (!_chordSuffix.hasMatch(suffix)) return chord;
    final newIdx = ((rootIdx + semitones) % 12 + 12) % 12;
    final newRoot = useFlats ? flatNotes[newIdx] : sharpNotes[newIdx];
    return '$newRoot$suffix';
  }

  static (int, String)? _parseRoot(String chord) {
    if (chord.isEmpty) return null;
    final first = chord[0];
    if (first.codeUnitAt(0) < 'A'.codeUnitAt(0) ||
        first.codeUnitAt(0) > 'G'.codeUnitAt(0)) {
      return null;
    }
    var rootStr = first;
    var i = 1;
    if (i < chord.length) {
      final accidental = chord[i];
      if (accidental == '#' || accidental == '♯') {
        rootStr += '#';
        i++;
      } else if (accidental == 'b' || accidental == '♭') {
        rootStr += 'b';
        i++;
      }
    }
    final idx = pitchClass(rootStr);
    if (idx == null) return null;
    return (idx, chord.substring(i));
  }

  static final _keyDirective = RegExp(r'\{\s*key\s*:\s*([^}]+?)\s*\}', caseSensitive: false);

  /// The key a chart is heard in: the song's own field, or the chart's {key}.
  /// A {transpose} at the top moves {key}, and a field that repeats it.
  static String? chartKey(String? originalKey, String body) {
    final written = _keyDirective.firstMatch(body)?.group(1);
    return (originalKey ?? '').isNotEmpty && originalKey != written
        ? originalKey
        : parse(body).key;
  }

  // One color per key, in circle-of-fifths order from C, so keys that share
  // most chords sit side by side. Mirrors `keyColor` on the website.
  static const _fifths = [
    0xFFC4A5FB, 0xFFE499DD, 0xFFF894B4, 0xFFFD9887, 0xFFF2A360, 0xFFD6B34F,
    0xFFADC363, 0xFF79CE8C, 0xFF41D1BA, 0xFF32CDE3, 0xFF64C1FF, 0xFF98B3FF,
  ];

  /// A key's color, as ARGB. A minor key takes its relative major's; no key is gray.
  static int keyColor(String? key) {
    final p = _parseRoot(key ?? '');
    if (p == null) return 0xFFA19DB1;
    final minor = p.$2.startsWith('m') && !p.$2.startsWith('maj');
    return _fifths[((p.$1 + (minor ? 3 : 0)) * 7) % 12];
  }

  /// Semitone delta from [fromKey] to [toKey] (e.g. G → A = +2).
  /// Picks the closest direction (wraps -5..+6). Returns 0 if either key
  /// is null/empty/unrecognized.
  static int semitonesBetween(String? fromKey, String? toKey) {
    if (fromKey == null || toKey == null) return 0;
    final fromRoot = _parseRoot(fromKey);
    final toRoot = _parseRoot(toKey);
    if (fromRoot == null || toRoot == null) return 0;
    var diff = (toRoot.$1 - fromRoot.$1) % 12;
    if (diff > 6) diff -= 12;
    if (diff < -5) diff += 12;
    return diff;
  }
}
