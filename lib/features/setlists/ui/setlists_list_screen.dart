import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme.dart';
import '../../../data/db/app_db.dart';
import '../../../data/sync/providers.dart';
import '../../../data/sync/sync_service.dart';
import '../../auth/auth_provider.dart';
import '../../schedule/ui/schedule_screen.dart' show relativeDay;

class SetlistsListScreen extends ConsumerWidget {
  const SetlistsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final setlists = ref.watch(upcomingSetlistsStreamProvider);
    final past = ref.watch(pastSetlistsStreamProvider).value ??
        const <SetlistRow>[];
    final isLeader = ref.watch(isLeaderProvider);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Setlists'),
      ),
      floatingActionButton: isLeader
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/setlists/new'),
              icon: const Icon(Icons.add),
              label: const Text('New'),
            )
          : null,
      body: setlists.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text(
            'Failed to load setlists.\n$e',
            style: TextStyle(color: cs.onSurfaceVariant),
          ),
        ),
        data: (list) {
          final hasAny = list.isNotEmpty || past.isNotEmpty;
          return RefreshIndicator(
            color: cs.primary,
            onRefresh: () => ref.read(syncServiceProvider).syncAll(),
            child: !hasAny
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 120),
                      Center(
                        child: EmptyState(
                          icon: Icons.queue_music_outlined,
                          title: 'No setlists yet',
                          subtitle: 'Pull down to refresh.',
                        ),
                      ),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                    children: [
                      for (final s in list) ...[
                        _SetlistCard(setlist: s),
                        const SizedBox(height: 10),
                      ],
                      if (past.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 10),
                          child: Text(
                            'Past',
                            style: Sanctuary.display(fontSize: 18),
                          ),
                        ),
                        for (final s in past) ...[
                          _SetlistCard(setlist: s),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ],
                  ),
          );
        },
      ),
    );
  }
}

class _SetlistCard extends StatelessWidget {
  const _SetlistCard({required this.setlist});

  final SetlistRow setlist;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final date = setlist.serviceDate;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(Sanctuary.radiusLg),
        onTap: () => context.push('/setlists/${setlist.id}'),
        child: GlassCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('EEEE, MMM d').format(date),
                style: Sanctuary.display(fontSize: 20),
              ),
              const SizedBox(height: 2),
              Text(
                [
                  if (!date.isBefore(startOfToday())) relativeDay(date),
                  if ((setlist.theme ?? '').isNotEmpty) setlist.theme!,
                ].join(' · '),
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
