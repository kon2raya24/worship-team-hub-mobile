import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/theme.dart';
import '../../../data/sync/providers.dart';
import '../../songs/chordpro/chordpro.dart';
import '../../songs/ui/chord_viewer.dart';

/// Full-screen "on stage" view: swipe through a setlist's charts in order,
/// each already in its played-in key, with the screen kept awake.
class SetlistPerformScreen extends ConsumerStatefulWidget {
  const SetlistPerformScreen({super.key, required this.setlistId});

  final String setlistId;

  @override
  ConsumerState<SetlistPerformScreen> createState() =>
      _SetlistPerformScreenState();
}

class _SetlistPerformScreenState extends ConsumerState<SetlistPerformScreen> {
  final _pages = PageController();
  int _index = 0;
  double _fontSize = 16;

  @override
  void initState() {
    super.initState();
    // ignore: discarded_futures
    WakelockPlus.enable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    // ignore: discarded_futures
    WakelockPlus.disable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _pages.dispose();
    super.dispose();
  }

  void _turn(int by) => _pages.animateToPage((_pages.page ?? 0).round() + by,
      duration: const Duration(milliseconds: 220), curve: Curves.easeOut);

  void _close() =>
      context.canPop() ? context.pop() : context.go('/setlists/${widget.setlistId}');

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = ref.watch(setlistSongsProvider(widget.setlistId)).value ?? [];
    // The list can shrink while performing, when a teammate removes a song.
    final index = items.isEmpty ? 0 : _index.clamp(0, items.length - 1);
    final current = items.isEmpty ? null : items[index];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: 'Close',
                    onPressed: _close,
                  ),
                  Expanded(
                    child: Text(
                      current == null
                          ? ''
                          : '${index + 1} / ${items.length} · ${current.song.title}',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.text_decrease),
                    tooltip: 'Smaller text',
                    onPressed: () =>
                        setState(() => _fontSize = (_fontSize - 2).clamp(12, 30)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.text_increase),
                    tooltip: 'Larger text',
                    onPressed: () =>
                        setState(() => _fontSize = (_fontSize + 2).clamp(12, 30)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text('No songs in this setlist yet.',
                          style: TextStyle(color: cs.onSurfaceVariant)),
                    )
                  : PageView.builder(
                      controller: _pages,
                      itemCount: items.length,
                      onPageChanged: (i) => setState(() => _index = i),
                      itemBuilder: (_, i) => _Chart(item: items[i], fontSize: _fontSize),
                    ),
            ),
            if (items.length > 1)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
                child: Row(children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    tooltip: 'Previous song',
                    onPressed: index == 0 ? null : () => _turn(-1),
                  ),
                  Expanded(
                    child: index == items.length - 1
                        ? Text('Last song',
                            textAlign: TextAlign.end, style: TextStyle(color: cs.onSurfaceVariant))
                        : TextButton.icon(
                            style: TextButton.styleFrom(alignment: Alignment.centerRight),
                            iconAlignment: IconAlignment.end,
                            onPressed: () => _turn(1),
                            icon: const Icon(Icons.chevron_right),
                            label: Text('Next: ${items[index + 1].song.title}',
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                  ),
                ]),
              ),
          ],
        ),
      ),
    );
  }
}

class _Chart extends StatelessWidget {
  const _Chart({required this.item, required this.fontSize});

  final SetlistSongWithSong item;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final song = item.song;
    final shift = ChordPro.semitonesBetween(
        ChordPro.chartKey(song.originalKey, song.chordproBody),
        item.join.playedInKey);
    final parsed = ChordPro.transpose(ChordPro.parse(song.chordproBody), shift,
        fallbackKey: song.originalKey);
    final key = parsed.key ?? song.originalKey;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(song.title,
              style: Sanctuary.display(fontSize: fontSize + 8, fontWeight: FontWeight.w600)),
          if (key != null || song.bpm != null)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 16),
              child: Text(
                [if (key != null) 'Key $key', if (song.bpm != null) '${song.bpm} BPM']
                    .join(' · '),
                style: Sanctuary.mono(fontSize: 12, color: cs.secondary),
              ),
            ),
          if (song.chordproBody.trim().isEmpty)
            Text('No chart for this song.', style: TextStyle(color: cs.onSurfaceVariant))
          else
            ChordViewer(song: parsed, fontSize: fontSize),
        ],
      ),
    );
  }
}
