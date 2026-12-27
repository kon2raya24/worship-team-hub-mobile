import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:worship_team_hub/features/songs/chordpro/chordpro.dart';
import 'package:worship_team_hub/features/songs/ui/chord_viewer.dart';

void main() {
  testWidgets('chords are never clipped, however large the phone sets text',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    for (final scale in [1.0, 1.3, 2.0]) {
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Material(
            child: ChordViewer(song: ChordPro.parse('[G]Amazing grace, [C]how')),
          ),
        ),
      ));
      tester.takeException();
      final chord = tester.getRect(find.text('G '));
      final lyric = tester.getRect(find.text('Amazing grace, '));
      expect(chord.height, greaterThanOrEqualTo(14 * scale), reason: 'x$scale');
      expect(chord.bottom, lessThanOrEqualTo(lyric.top), reason: 'x$scale');
    }
  });
}
