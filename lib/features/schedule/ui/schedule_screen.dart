import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/db/app_db.dart';
import '../../../data/sync/providers.dart';
import '../../../data/sync/sync_service.dart';
import '../../auth/auth_provider.dart';
import '../roster.dart';
import 'roster_widgets.dart';

class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final assignments = ref.watch(upcomingScheduleStreamProvider);
    final isLeader = ref.watch(isLeaderProvider);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Schedule'),
        actions: [
          if (isLeader)
            TextButton.icon(
              onPressed: () => _anotherDate(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Another date'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: assignments.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text('Failed to load schedule.\n$e', style: TextStyle(color: cs.onSurfaceVariant)),
        ),
        data: (rows) {
          final dates = scheduleDates(
              nextFourSundays(DateTime.now()), {for (final r in rows) r.assignment.serviceDate});
          return RefreshIndicator(
            onRefresh: () => ref.read(syncServiceProvider).syncAll(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              itemCount: dates.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => i == dates.length
                  ? const _DatesAway()
                  : _DayCard(
                      date: dates[i],
                      team: sortRoster(rows.where((r) => r.assignment.serviceDate == dates[i])),
                      isLeader: isLeader,
                    ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _anotherDate(BuildContext context) async {
    final day = await _pickDay(context);
    if (day != null && context.mounted) showPlanner(context, day);
  }
}

Future<DateTime?> _pickDay(BuildContext context) => showDatePicker(
      context: context,
      initialDate: nextFourSundays(DateTime.now()).first,
      firstDate: startOfToday(),
      lastDate: DateTime(DateTime.now().year + 2),
    );

List<DateTime> nextFourSundays(DateTime now) {
  final dow = now.weekday;
  final daysToSunday = dow == 7 ? 0 : 7 - dow;
  // Calendar-day arithmetic, not Duration adds, so a DST change can't shift
  // a Sunday to 23:00 Saturday.
  return [
    for (var i = 0; i < 4; i++)
      DateTime(now.year, now.month, now.day + daysToSunday + 7 * i),
  ];
}

/// The dates to show: the coming Sundays plus any other day someone is
/// assigned to (midweek or far-out services).
List<DateTime> scheduleDates(
  List<DateTime> sundays,
  Iterable<DateTime> assigned,
) =>
    {...sundays, ...assigned}.toList()..sort();

/// "Today", "Tomorrow", "In 6 days".
String relativeDay(DateTime day) {
  // In UTC, so a clock change can't make a day 23 hours long.
  final now = DateTime.now();
  final days = DateTime.utc(day.year, day.month, day.day)
      .difference(DateTime.utc(now.year, now.month, now.day))
      .inDays;
  return switch (days) { 0 => 'Today', 1 => 'Tomorrow', _ => 'In $days days' };
}

class _DayCard extends ConsumerWidget {
  const _DayCard({required this.date, required this.team, required this.isLeader});

  final DateTime date;
  final List<UpcomingAssignment> team;
  final bool isLeader;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final uid = ref.watch(currentProfileProvider).value?.id;
    final mine = [for (final a in team) if (a.assignment.userId == uid) a];
    final away = {
      for (final r in ref.watch(awayStreamProvider).value ?? const <AwayRow>[])
        if (r.day == ymd(date)) r.userId,
    };
    final services = [
      for (final s in ref.watch(upcomingSetlistsStreamProvider).value ?? const <SetlistRow>[])
        if (s.serviceDate == date) s,
    ];
    final confirmed = team.where((a) => a.assignment.status == 'accepted').length;
    final open = openRoles(team);
    return GlassCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(DateFormat('EEEE, MMM d').format(date), style: Sanctuary.display(fontSize: 19)),
              Text(
                team.isEmpty
                    ? relativeDay(date)
                    : '${relativeDay(date)} · $confirmed of ${team.length} confirmed',
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 14),
              ),
            ]),
          ),
          if (isLeader)
            IconButton.outlined(
              onPressed: () => showPlanner(context, date),
              icon: const Icon(Icons.add, size: 20),
              tooltip: 'Add someone',
            ),
        ]),
        if (services.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final s in services)
              ActionChip(
                avatar: Icon(Icons.queue_music, size: 18, color: cs.onSurfaceVariant),
                label: Text((s.theme ?? '').isEmpty ? 'Setlist' : s.theme!),
                onPressed: () => context.push('/setlists/${s.id}'),
              ),
          ]),
        ],
        if (mine.isNotEmpty) ...[const SizedBox(height: 12), AnswerCard(mine: mine)],
        const SizedBox(height: 8),
        if (team.isEmpty)
          Text('Nobody is down for this day yet.', style: TextStyle(color: cs.onSurfaceVariant)),
        for (final a in team)
          RosterRow(
            a: a,
            isMe: a.assignment.userId == uid,
            away: away.contains(a.assignment.userId),
            trailing: isLeader
                ? IconButton(
                    onPressed: () => _remove(context, ref, a),
                    icon: Icon(Icons.close, size: 18, color: cs.onSurfaceVariant),
                    tooltip: 'Remove ${a.memberName} from ${a.assignment.role}',
                  )
                : null,
          ),
        if (isLeader && team.isNotEmpty && open.isNotEmpty) ...[
          const Divider(height: 24),
          Text('Still open', style: Sanctuary.label(color: cs.onSurfaceVariant)),
          const SizedBox(height: 4),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final role in open)
              ActionChip(
                avatar: Icon(Icons.add, size: 16, color: cs.onSurfaceVariant),
                label: Text(role),
                tooltip: 'Find someone for $role',
                onPressed: () => showPlanner(context, date, role: role),
              ),
          ]),
        ],
      ]),
    );
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, UpcomingAssignment a) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await ref.read(syncServiceProvider).unassignSchedule(a.assignment.id)) {
      messenger.showSnackBar(const SnackBar(content: Text('That wasn’t removed. Please try again.')));
    }
  }
}

/// "Who can do Keys?": the team for one day, best people to ask first.
Future<void> showPlanner(BuildContext context, DateTime day, {String? role}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (_) => _Planner(day: day, role: role),
    );

class _Planner extends ConsumerStatefulWidget {
  const _Planner({required this.day, this.role});

  final DateTime day;
  final String? role;

  @override
  ConsumerState<_Planner> createState() => _PlannerState();
}

class _PlannerState extends ConsumerState<_Planner> {
  late String _role = widget.role ?? roles.first;
  String? _saving;

  Future<void> _pick(ProfileRow m) async {
    setState(() => _saving = m.id);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref
        .read(syncServiceProvider)
        .assignToSchedule(serviceDate: widget.day, userId: m.id, role: _role);
    if (!mounted) return;
    if (ok) Navigator.of(context).pop();
    setState(() => _saving = null);
    messenger.showSnackBar(SnackBar(
      content: Text(ok
          ? '${m.displayName} is down for $_role.'
          : 'That wasn’t saved. Check your connection and try again.'),
    ));
  }

  String _about(Candidate c) {
    if (c.away) return 'Away that day';
    if (c.also.isNotEmpty) return 'Also on ${c.also.join(', ')}';
    return c.member.instrumentsCsv.split(',').where((i) => i.isNotEmpty).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final people = candidates(
      _role,
      widget.day,
      ref.watch(allProfilesProvider).value ?? const [],
      ref.watch(upcomingScheduleStreamProvider).value ?? const [],
      ref.watch(awayStreamProvider).value ?? const [],
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.role == null ? 'Add someone' : 'Who can do ${widget.role}?',
                style: Sanctuary.display(fontSize: 20)),
            Text(DateFormat('EEEE, MMM d').format(widget.day), style: TextStyle(color: cs.onSurfaceVariant)),
            if (widget.role == null) ...[
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _role,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Role'),
                items: [for (final r in roles) DropdownMenuItem(value: r, child: Text(r))],
                onChanged: (r) => setState(() => _role = r!),
              ),
            ],
          ]),
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.fromLTRB(8, 0, 8, 16 + MediaQuery.paddingOf(context).bottom),
            children: [
              if (people.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Everyone is already down for this.', textAlign: TextAlign.center),
                ),
              for (final c in people)
                ListTile(
                  enabled: _saving == null,
                  leading: Avatar(name: c.member.displayName),
                  title: Text(c.member.displayName),
                  subtitle: _about(c).isEmpty
                      ? null
                      : Text(_about(c), style: TextStyle(color: c.away ? cs.error : cs.onSurfaceVariant)),
                  trailing: Text(_saving == c.member.id ? 'Adding…' : 'Add',
                      style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600, fontSize: 14)),
                  onTap: () => _pick(c.member),
                ),
            ],
          ),
        ),
      ]),
    );
  }
}

/// The days you can't serve, so nobody plans on you.
class _DatesAway extends ConsumerWidget {
  const _DatesAway();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final uid = ref.watch(currentProfileProvider).value?.id;
    final days = [
      for (final r in ref.watch(awayStreamProvider).value ?? const <AwayRow>[])
        if (r.userId == uid) r.day,
    ];
    final messenger = ScaffoldMessenger.of(context);
    Future<void> save(Future<bool> Function(SyncService) op) async {
      if (!await op(ref.read(syncServiceProvider))) {
        messenger.showSnackBar(const SnackBar(content: Text('That wasn’t saved. Please try again.')));
      }
    }

    return SectionCard(
      title: 'Dates you’re away',
      children: [
        Text('Leaders see this when they plan the team.', style: TextStyle(color: cs.onSurfaceVariant)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 4, children: [
          for (final day in days)
            InputChip(
              label: Text(DateFormat('EEE, MMM d').format(DateTime.parse(day))),
              deleteButtonTooltipMessage: 'Remove',
              onDeleted: () => save((s) => s.removeAway(day)),
            ),
        ]),
        const SizedBox(height: 4),
        OutlinedButton.icon(
          onPressed: () async {
            final day = await _pickDay(context);
            if (day != null && !days.contains(ymd(day))) await save((s) => s.addAway(day));
          },
          icon: const Icon(Icons.event_busy_outlined, size: 18),
          label: const Text('Add a date'),
        ),
      ],
    );
  }
}
