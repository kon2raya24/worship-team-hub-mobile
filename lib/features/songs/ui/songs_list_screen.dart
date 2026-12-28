import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/db/app_db.dart';
import '../../../data/sync/providers.dart';
import '../../../data/sync/sync_service.dart';
import '../chordpro/chordpro.dart';
import '../../auth/auth_provider.dart';

/// Each song's key. Reading it can mean parsing the chart, and every sync sends
/// the whole library again, so only songs that changed are read again.
final _songKeysProvider = Provider<Map<String, String?>>((ref) {
  final rows = ref.watch(songsStreamProvider).value ?? const <SongRow>[];
  final live = rows.toSet();
  _keys.removeWhere((s, _) => !live.contains(s));
  return {
    for (final s in rows)
      s.id: _keys.putIfAbsent(s, () => ChordPro.chartKey(s.originalKey, s.chordproBody)),
  };
});
final _keys = <SongRow, String?>{};

class SongsListScreen extends ConsumerStatefulWidget {
  const SongsListScreen({super.key});

  @override
  ConsumerState<SongsListScreen> createState() => _SongsListScreenState();
}

class _SongsListScreenState extends ConsumerState<SongsListScreen> {
  final _search = TextEditingController();
  String _query = '';
  String? _key;
  bool _newestFirst = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(SongRow s, String q) {
    if (q.isEmpty) return true;
    final lower = q.toLowerCase();
    return s.title.toLowerCase().contains(lower) ||
        (s.artist ?? '').toLowerCase().contains(lower) ||
        s.chordproBody.toLowerCase().contains(lower) ||
        (s.tagsCsv).toLowerCase().contains(lower);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final songs = ref.watch(songsStreamProvider);
    final keyOf = ref.watch(_songKeysProvider);
    final isLeader = ref.watch(isLeaderProvider);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Songs'),
        actions: [
          if (isLeader)
            IconButton(
              icon: const Icon(Icons.upload_file, size: 20),
              tooltip: 'Import songs',
              onPressed: () => context.push('/songs/import'),
            ),
        ],
      ),
      floatingActionButton: isLeader
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/songs/new'),
              icon: const Icon(Icons.add),
              label: const Text('New'),
            )
          : null,
      body: songs.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Failed to load songs.\n$e',
              style: TextStyle(color: cs.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (list) {
          final keys = {for (final s in list) ?keyOf[s.id]}.toList()..sort();
          // The last song in the chosen key may have changed since.
          final key = keys.contains(_key) ? _key : null;
          final filtered = [
            for (final s in list)
              if (_matches(s, _query) && (key == null || keyOf[s.id] == key)) s,
          ];
          if (_newestFirst) filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: _SearchBar(
                  controller: _search,
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              if (keys.isNotEmpty)
                SizedBox(
                  height: 52,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final k in keys)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(k),
                            tooltip: 'Songs in $k',
                            showCheckmark: false,
                            selected: key == k,
                            onSelected: (on) => setState(() => _key = on ? k : null),
                          ),
                        ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
                child: Row(children: [
                  Expanded(
                    child: Text(
                      filtered.length == list.length
                          ? '${list.length} songs'
                          : '${filtered.length} of ${list.length} songs',
                      style: TextStyle(color: cs.onSurfaceVariant, fontSize: 14),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => setState(() => _newestFirst = !_newestFirst),
                    icon: const Icon(Icons.swap_vert, size: 18),
                    label: Text(_newestFirst ? 'Last changed' : 'A to Z'),
                  ),
                ]),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: cs.primary,
                  onRefresh: () => ref.read(syncServiceProvider).syncAll(),
                  child: filtered.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            const SizedBox(height: 120),
                            Center(
                              child: list.isEmpty
                                  ? const EmptyState(
                                      icon: Icons.library_music_outlined,
                                      title: 'No songs yet',
                                      subtitle: 'Pull down to refresh.',
                                    )
                                  : EmptyState(
                                      icon: Icons.search_off_outlined,
                                      title: 'No matches',
                                      subtitle: 'Try fewer words, or another key.',
                                    ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, i) => _SongRow(song: filtered[i], songKey: keyOf[filtered[i].id]),
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        border: Border.all(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(Sanctuary.radiusLg),
      ),
      child: Row(
        children: [
          Icon(Icons.search, size: 18, color: cs.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: TextStyle(
                color: cs.onSurface,
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'Search title, artist, lyrics or tag',
                hintStyle: TextStyle(color: cs.onSurfaceVariant, fontSize: 14),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            IconButton(
              icon: Icon(Icons.clear, size: 18, color: cs.onSurfaceVariant),
              tooltip: 'Clear',
              onPressed: () {
                controller.clear();
                onChanged('');
              },
            ),
        ],
      ),
    );
  }
}

class _SongRow extends StatelessWidget {
  const _SongRow({required this.song, required this.songKey});

  final SongRow song;
  final String? songKey;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final artist = song.artist;
    final key = songKey;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(Sanctuary.radiusLg),
        onTap: () => context.push('/songs/${song.id}'),
        child: GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.title,
                      style: Sanctuary.display(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (artist != null && artist.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        artist,
                        style: TextStyle(
                          color: cs.onSurfaceVariant,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              if (key != null) ...[
                const SizedBox(width: 12),
                KeyBadge(key),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
