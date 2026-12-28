import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/supabase_client.dart';
import '../../../core/theme.dart';
import '../../../core/update_checker.dart';
import '../../../core/widgets.dart';
import '../../../data/db/app_db.dart';
import '../../../data/sync/connectivity.dart';
import '../../../data/sync/providers.dart';
import '../../../data/sync/sync_service.dart';
import '../../auth/auth_provider.dart';
import '../../schedule/roster.dart';
import '../../schedule/ui/roster_widgets.dart';
import '../../schedule/ui/schedule_screen.dart' show nextFourSundays, relativeDay;

/// Fires once per app session — keeps the OTA update check from running on
/// every HomeScreen rebuild while still letting it run as soon as the user
/// lands on the home tab.
bool _updateCheckFired = false;

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!_updateCheckFired) {
      _updateCheckFired = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        UpdateChecker.checkOnLaunch(context);
      });
    }
    final profile = ref.watch(currentProfileProvider).value;
    final name = (profile?.displayName ?? '').trim();
    // Offline mode has no live Supabase session, so currentUser.email is
    // null. The activeEmailProvider falls back to the email we stashed on
    // the last successful sign-in.
    final email = currentUser?.email ?? ref.watch(activeEmailProvider).value ?? '';
    final greetTarget = name.isNotEmpty
        ? name
        : email.isNotEmpty
            ? email.split('@').first
            : 'team';
    final offlineMode = ref.watch(offlineModeProvider);
    final connectivity = ref.watch(connectivityProvider);
    final connectivityKnown = connectivity.value != null;
    final online = connectivityKnown && isOnline(connectivity.value!);
    // Surface the amber "offline" banner whenever the device is actually
    // offline OR we entered offline mode via the login screen. Without the
    // connectivity check, a user who cold-starts with a still-valid cached
    // Supabase session never saw the banner even though writes would fail.
    final offline = offlineMode || (connectivityKnown && !online);
    // Fire-and-forget initial sync. Errors are surfaced via the badge below.
    final sync = offline
        ? const AsyncValue<SyncResult>.data(SyncResult.skipped)
        : ref.watch(startupSyncProvider);
    wireAutoSync(ref);
    final cs = Theme.of(context).colorScheme;
    final uid = profile?.id;
    final schedule = ref.watch(upcomingScheduleStreamProvider).value ?? const <UpcomingAssignment>[];
    final setlists = ref.watch(upcomingSetlistsStreamProvider).value ?? const <SetlistRow>[];
    // The next day anything is planned for; with nothing planned, this Sunday.
    final sunday = nextFourSundays(DateTime.now()).first;
    final planned = [
      for (final s in setlists) s.serviceDate,
      for (final a in schedule) a.assignment.serviceDate,
    ]..sort();
    final day = planned.firstOrNull ?? sunday;
    final team = sortRoster(schedule.where((a) => a.assignment.serviceDate == day));
    final services = [for (final s in setlists) if (s.serviceDate == day) s];
    final mine = [for (final a in team) if (a.assignment.userId == uid) a];
    final later = <DateTime, List<UpcomingAssignment>>{};
    for (final a in schedule) {
      if (a.assignment.userId == uid && a.assignment.serviceDate != day) {
        later.putIfAbsent(a.assignment.serviceDate, () => []).add(a);
      }
    }
    final pinned = [
      for (final a in ref.watch(announcementsStreamProvider).value ?? const <AnnouncementRow>[])
        if (a.pinned) a,
    ];
    final hour = DateTime.now().hour;
    final greeting = hour >= 5 && hour < 12
        ? 'Good morning'
        : hour >= 12 && hour < 18
            ? 'Good afternoon'
            : 'Good evening';
    const gap = SizedBox(height: 14);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Worship Hub'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(syncServiceProvider).syncAll(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            if (offline) ...[
              _OfflineBanner(pending: ref.read(syncServiceProvider).pendingCount),
              gap,
            ],
            Text('$greeting, ${greetTarget.split(' ').first}',
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 15)),
            Text(
              day == startOfToday()
                  ? 'Today'
                  : day == sunday
                      ? 'This Sunday'
                      : DateFormat('EEEE').format(day),
              style: Sanctuary.display(fontSize: 30),
            ),
            Text('${DateFormat('MMMM d').format(day)} · ${relativeDay(day)}',
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 15)),
            const SizedBox(height: 16),
            if (mine.isNotEmpty) ...[AnswerCard(mine: mine), gap],
            for (final s in services) ...[_ServiceCard(setlist: s), gap],
            if (ref.watch(isLeaderProvider)) _NeedsAttention(day: day, team: team, services: services),
            SectionCard(
              title: 'Serving together',
              action: TextButton(onPressed: () => context.go('/schedule'), child: const Text('Schedule')),
              children: [
                if (team.isEmpty)
                  Text('Nobody is down for this day yet.', style: TextStyle(color: cs.onSurfaceVariant)),
                for (final a in team) RosterRow(a: a, isMe: a.assignment.userId == uid),
              ],
            ),
            if (later.isNotEmpty) ...[
              gap,
              SectionCard(title: 'You also serve', children: [
                for (final MapEntry(key: date, value: roles) in later.entries)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(DateFormat('EEEE, MMM d').format(date)),
                    subtitle: Text(roles.map((a) => a.assignment.role).join(', ')),
                    trailing: StatusMark(dayStatus(roles), compact: true),
                    onTap: () => context.go('/schedule'),
                  ),
              ]),
            ],
            if (pinned.isNotEmpty) ...[
              gap,
              SectionCard(
                title: 'Pinned news',
                action: TextButton(onPressed: () => context.push('/announcements'), child: const Text('All news')),
                children: [
                  for (final a in pinned.take(3))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(a.title),
                      subtitle: Text(a.body, maxLines: 3, overflow: TextOverflow.ellipsis),
                      onTap: () => context.push('/announcements'),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            if (!offline)
              ValueListenableBuilder(
                valueListenable: ref.read(syncServiceProvider).lastSync,
                builder: (_, last, _) =>
                    _SyncBadge(syncing: sync.isLoading, last: last, online: online),
              ),
          ],
        ),
      ),
    );
  }
}

/// One service's songs in the keys they'll be played in.
class _ServiceCard extends ConsumerWidget {
  const _ServiceCard({required this.setlist});

  final SetlistRow setlist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final songs = ref.watch(setlistSongsProvider(setlist.id)).value ?? const [];
    final theme = setlist.theme ?? '';
    return SectionCard(
      title: theme.isEmpty ? 'Setlist' : theme,
      action: TextButton(onPressed: () => context.push('/setlists/${setlist.id}'), child: const Text('Open')),
      children: [
        if (songs.isEmpty) Text('No songs yet.', style: TextStyle(color: cs.onSurfaceVariant)),
        for (final (i, s) in songs.indexed)
          InkWell(
            borderRadius: BorderRadius.circular(Sanctuary.radiusSm),
            onTap: () => context.push(Uri(
              path: '/songs/${s.song.id}',
              queryParameters: s.join.playedInKey == null ? null : {'key': s.join.playedInKey},
            ).toString()),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 46),
              child: Row(children: [
                SizedBox(
                    width: 26,
                    child: Text('${i + 1}', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 14))),
                Expanded(
                    child: Text(s.song.title,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500))),
                if ((s.join.playedInKey ?? s.song.originalKey) case final key?) KeyBadge(key),
              ]),
            ),
          ),
        if (songs.isNotEmpty) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => context.push('/perform/${setlist.id}'),
            icon: const Icon(Icons.play_circle_outline, size: 20),
            label: const Text('Open on stage'),
          ),
        ],
      ],
    );
  }
}

/// What a leader still has to sort out for the next service.
class _NeedsAttention extends StatelessWidget {
  const _NeedsAttention({required this.day, required this.team, required this.services});

  final DateTime day;
  final List<UpcomingAssignment> team;
  final List<SetlistRow> services;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final open = openRoles(team);
    final waiting = team.where((a) => a.assignment.status == 'pending').length;
    final todo = [
      if (services.isEmpty) ('No setlist yet', 'Plan the songs', '/setlists/new'),
      if (open.isNotEmpty)
        ('${open.length} ${open.length == 1 ? 'role' : 'roles'} still open', open.join(', '), '/schedule'),
      if (waiting > 0)
        ('$waiting ${waiting == 1 ? 'person hasn’t' : 'people haven’t'} answered', 'See who', '/schedule'),
    ];
    if (todo.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SectionCard(title: 'Needs attention', children: [
        for (final (title, detail, path) in todo)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(title),
            subtitle: Text(detail, maxLines: 2, overflow: TextOverflow.ellipsis),
            trailing: Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
            onTap: () => path == '/schedule' ? context.go(path) : context.push(path),
          ),
      ]),
    );
  }
}

class _SyncBadge extends StatelessWidget {
  const _SyncBadge(
      {required this.syncing, required this.last, required this.online});

  final bool syncing;
  final (SyncResult, DateTime)? last;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final (icon, label, color) = switch ((last, online)) {
      (_, false) => (
        Icons.cloud_off_outlined,
        'Offline',
        Sanctuary.tone(context, Sanctuary.music),
      ),
      _ when syncing => (
        Icons.sync,
        'Updating…',
        Sanctuary.tone(context, Sanctuary.accent),
      ),
      ((SyncResult.ok, final at), _) => (
        Icons.cloud_done_outlined,
        'Up to date at ${DateFormat.jm().format(at)}',
        Sanctuary.tone(context, Sanctuary.accent),
      ),
      ((SyncResult.failed, _), _) => (
        Icons.error_outline,
        'Couldn’t update. Pull down to try again.',
        Sanctuary.tone(context, Sanctuary.accent),
      ),
      _ => (
        Icons.cloud_outlined,
        'Not updated yet',
        Sanctuary.tone(context, Sanctuary.music),
      ),
    };
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(label, style: Sanctuary.label(color: color)),
        ),
      ],
    );
  }
}

/// Shown on the home screen when the user signed in via biometric while
/// offline. The Drift cache is readable; writes queue until reconnect.
class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.pending});

  final ValueListenable<int> pending;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Sanctuary.tone(context, Sanctuary.music).withValues(alpha: 0.1),
        border: Border.all(color: Sanctuary.tone(context, Sanctuary.music).withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(Sanctuary.radiusMd),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off,
              size: 14, color: Sanctuary.tone(context, Sanctuary.music)),
          const SizedBox(width: 8),
          Expanded(
            child: ValueListenableBuilder<int>(
              valueListenable: pending,
              builder: (_, n, _) => Text(
                'You’re offline. Showing what was last saved. '
                '${n == 0 ? 'Changes you make are sent when you’re back online.' : '$n change${n == 1 ? '' : 's'} waiting to send.'}',
                style: TextStyle(
                  color: Sanctuary.tone(context, Sanctuary.music),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
