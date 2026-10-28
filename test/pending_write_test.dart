import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:worship_team_hub/data/sync/sync_service.dart';

void main() {
  test('queued writes survive a JSON round trip', () {
    final writes = [
      PendingWrite.insert('prayer_requests', {'author_id': 'u1', 'body': 'hi'}),
      PendingWrite.update('setlist_songs', {'position': 2},
          {'setlist_id': 's1', 'song_id': 'g1'}),
      PendingWrite.delete('song_notes', {'id': 'n1'}),
      PendingWrite.update('songs', {'tags': ['a b', 'c'], 'bpm': null}, {'id': 'x'}),
    ];
    final back = [
      for (final j in jsonDecode(jsonEncode([for (final w in writes) w.toJson()])) as List)
        PendingWrite.fromJson(j as Map<String, dynamic>),
    ];
    expect([for (final w in back) w.toJson()], [for (final w in writes) w.toJson()]);
    expect(back[1].match, {'setlist_id': 's1', 'song_id': 'g1'});
    expect(back[2].values, isNull);
  });
}
