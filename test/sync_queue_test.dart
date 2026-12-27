import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:worship_team_hub/data/db/app_db.dart';
import 'package:worship_team_hub/data/sync/sync_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDb db;
  late SyncService sync;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'http://localhost:1',
      publishableKey: 'k',
      debug: false,
      authOptions: const FlutterAuthClientOptions(
        localStorage: EmptyLocalStorage(),
        autoRefreshToken: false,
        detectSessionInUri: false,
      ),
    );
    db = AppDb.forTesting(NativeDatabase.memory());
    sync = SyncService(db, offlineUserId: () async => 'u');
  });
  tearDownAll(() => db.close());

  test('an offline edit is what the next edit starts from', () async {
    await db.replaceAll(db.songs, [
      SongsCompanion.insert(id: 's', title: 'Old', updatedAt: DateTime(2026)),
    ]);
    expect(await sync.updateSong(id: 's', title: 'New', chordproBody: '[G]la'), isTrue);
    final song = (await db.watchSong('s').first)!;
    expect((song.title, song.chordproBody), ('New', '[G]la'));

    await db.replaceAll(db.setlists, [
      SetlistsCompanion.insert(id: 'l', serviceDate: DateTime(2026, 12, 27)),
    ]);
    await sync.updateSetlist(id: 'l', serviceDate: DateTime(2027, 1, 3), theme: 'Hope');
    final setlist = (await db.watchSetlist('l').first)!;
    expect((setlist.theme, setlist.serviceDate), ('Hope', DateTime(2027, 1, 3)));

    await db.replaceSetlistSongs('l', [
      for (final (i, id) in ['a', 'b', 'c'].indexed)
        SetlistSongsCompanion.insert(setlistId: 'l', songId: id, position: i),
    ]);
    await sync.reorderSetlistSongs('l', ['c', 'a', 'b']);
    expect([for (final r in await db.getSetlistSongs('l')) r.songId], ['c', 'a', 'b']);
    expect(sync.pendingCount.value, 5);
  });

  test('temporary failures are retried, rejections are not', () {
    PostgrestException e(String code) => PostgrestException(message: '', code: code);
    for (final code in ['429', '500', '503', '521', 'PGRST000', 'PGRST303', '57P03', '53300']) {
      expect(isRetryable(e(code)), isTrue, reason: code);
    }
    // RLS, unique violation, missing row, bad input.
    for (final code in ['42501', '23505', 'PGRST116', '22P02', '403', '404']) {
      expect(isRetryable(e(code)), isFalse, reason: code);
    }
  });
}
