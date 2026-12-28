import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme.dart';
import '../../../data/db/app_db.dart';
import '../../../data/sync/providers.dart';
import '../../schedule/ui/roster_widgets.dart';
import '../../schedule/ui/schedule_screen.dart' show relativeDay;
import '../../songs/chordpro/chordpro.dart';

const _night = Color(0xFF1F1548);
final _darkTheme = Sanctuary.buildTheme(Brightness.dark);

/// The next service, always dark like the room before it starts. Its first
/// setlist is shown as stage lights.
class ServiceHero extends ConsumerWidget {
  const ServiceHero({
    super.key,
    required this.greeting,
    required this.title,
    required this.day,
    required this.services,
    required this.mine,
    required this.isLeader,
  });

  final String greeting;
  final String title;
  final DateTime day;
  final List<SetlistRow> services;
  final List<UpcomingAssignment> mine;
  final bool isLeader;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    List<LitSong> songsOf(SetlistRow? s) => [
          if (s != null)
            for (final r in ref.watch(setlistSongsProvider(s.id)).value ?? const <SetlistSongWithSong>[])
              (
                key: r.join.playedInKey ?? ChordPro.chartKey(r.song.originalKey, r.song.chordproBody),
                bpm: r.song.bpm,
              ),
        ];
    final service = services.firstOrNull;
    final planned = songsOf(service);
    // Still being read counts too, so the empty look doesn't flash by.
    final lit = planned.isNotEmpty ||
        (service != null && !ref.watch(setlistSongsProvider(service.id)).hasValue);
    // Nothing to play yet: show the last service instead of an empty panel.
    final last = lit ? null : ref.watch(pastSetlistsStreamProvider).value?.firstOrNull;
    final songs = lit ? planned : songsOf(last);
    final soft = Colors.white.withValues(alpha: 0.8);
    final (icon, label, path) = lit
        ? (Icons.play_circle_outline, 'Open on stage', '/perform/${service!.id}')
        : service != null
            ? (Icons.queue_music, 'Add songs', '/setlists/${service.id}')
            : (Icons.queue_music, 'Plan the setlist', '/setlists/new?date=${ymd(day)}');
    return Theme(
      data: _darkTheme,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: _night, borderRadius: BorderRadius.circular(24)),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: soft, fontSize: 15),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(greeting),
            Text(title, style: Sanctuary.display(fontSize: 38, color: Colors.white)),
            Text('${DateFormat('MMMM d').format(day)}, ${relativeDay(day).toLowerCase()}'),
            if (!lit) ...[
              const SizedBox(height: 14),
              const Text('“Let everything that has breath praise the Lord.” Psalm 150:6',
                  style: TextStyle(color: Colors.white, fontSize: 16, height: 1.45)),
            ],
            if (songs.isNotEmpty) ...[
              const SizedBox(height: 18),
              ServiceLights(songs),
              const SizedBox(height: 10),
              Text(
                [
                  if (last != null) 'Last service, ${DateFormat('MMM d').format(last.serviceDate)}.',
                  if (lit && services.length > 1) '${(service!.theme ?? '').isEmpty ? 'Setlist' : service.theme}.',
                  if (songs.any((s) => s.bpm != null)) 'Taller is faster.',
                  'Close colors, close keys.',
                ].join(' '),
                style: const TextStyle(fontSize: 13),
              ),
            ],
            if (lit || isLeader) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: _night),
                onPressed: () => context.push(path),
                icon: Icon(icon, size: 20),
                label: Text(label),
              ),
            ],
            if (mine.isNotEmpty) ...[const SizedBox(height: 16), AnswerCard(mine: mine)],
          ]),
        ),
      ),
    );
  }
}

typedef LitSong = ({String? key, int? bpm});

/// One light per song in order: taller is faster, close colors are close keys.
/// The songs are listed as text below, so screen readers skip it.
class ServiceLights extends StatelessWidget {
  const ServiceLights(this.songs, {super.key});

  final List<LitSong> songs;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Column(children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (_, t, _) => CustomPaint(
              size: const Size(double.infinity, 150),
              painter: _Lights(songs, t),
            ),
          ),
          const SizedBox(height: 6),
          Row(children: [
            for (final s in songs)
              Expanded(
                child: Text(s.key ?? '–',
                    textAlign: TextAlign.center,
                    textScaler: TextScaler.noScaling,
                    maxLines: 1,
                    softWrap: false,
                    style: Sanctuary.mono(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
              ),
          ]),
        ]),
      );
}

class _Lights extends CustomPainter {
  _Lights(this.songs, this.t);

  final List<LitSong> songs;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / songs.length;
    final floor = size.height - 6;
    for (final (i, s) in songs.indexed) {
      final color = Color(ChordPro.keyColor(s.key));
      // 50 to 140 BPM fills the height; a song without a tempo stands in the middle.
      final share = 0.35 + ((s.bpm ?? 90).clamp(50, 140) - 50) / 90 * 0.65;
      final top = floor - floor * share * t;
      final x = i * w;
      final beam = Rect.fromLTRB(x, top, x + w, floor);
      canvas.drawPath(
        Path()
          ..moveTo(x, top)
          ..lineTo(x + w, top)
          ..lineTo(x + w * 0.72, floor)
          ..lineTo(x + w * 0.28, floor)
          ..close(),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [color, color.withValues(alpha: 0.55), color.withValues(alpha: 0.09)],
            stops: const [0, 0.35, 1],
          ).createShader(beam),
      );
      canvas.drawRRect(
        RRect.fromLTRBAndCorners(x + w * 0.28, floor - 0.5, x + w * 0.72, size.height,
            bottomLeft: const Radius.circular(4), bottomRight: const Radius.circular(4)),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_Lights old) => old.t != t || old.songs != songs;
}
