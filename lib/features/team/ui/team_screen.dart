import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../core/supabase_client.dart';
import '../../../data/db/app_db.dart';
import '../../../data/sync/providers.dart';
import '../../../data/sync/sync_service.dart';
import '../../auth/auth_provider.dart';

class TeamScreen extends ConsumerWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final profiles = ref.watch(allProfilesProvider);
    final isLeader = ref.watch(isLeaderProvider);
    final me = supabase.auth.currentUser?.id;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 20),
          tooltip: 'Back',
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: const Text('Team'),
      ),
      body: profiles.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text('Failed to load team.\n$e',
              style: TextStyle(color: cs.onSurfaceVariant)),
        ),
        data: (list) => RefreshIndicator(
          color: Sanctuary.tone(context, Sanctuary.accent),
          onRefresh: () async {
            await ref.read(syncServiceProvider).syncAll();
            ref.invalidate(allProfilesProvider);
          },
          child: list.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 120),
                    Center(
                      child: EmptyState(
                        icon: Icons.groups_outlined,
                        title: 'No members yet',
                        subtitle: 'Pull down to refresh.',
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _MemberCard(
                    p: list[i],
                    isLeader: isLeader,
                    isMe: list[i].id == me,
                  ),
                ),
        ),
      ),
    );
  }
}

class _MemberCard extends ConsumerWidget {
  const _MemberCard({
    required this.p,
    required this.isLeader,
    required this.isMe,
  });

  final ProfileRow p;
  final bool isLeader;
  final bool isMe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final isLeaderRole = p.role == 'leader';
    final plays = p.instrumentsCsv.split(',').where((i) => i.isNotEmpty).join(', ');
    final next = (ref.watch(upcomingScheduleStreamProvider).value ?? const <UpcomingAssignment>[])
        .where((a) => a.assignment.userId == p.id && a.assignment.status != 'declined')
        .firstOrNull;
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Avatar(name: p.displayName),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        p.displayName,
                        style: Sanctuary.display(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainer,
                          border: Border.all(color: cs.outlineVariant),
                          borderRadius:
                              BorderRadius.circular(Sanctuary.radiusSm),
                        ),
                        child: Text('You',
                            style: Sanctuary.label(color: cs.onSurfaceVariant)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  // The DB stores leader/member; people see Editor/Member, like the website.
                  [
                    if (isLeaderRole) 'Editor',
                    if (plays.isNotEmpty) plays else if (!isLeaderRole) 'Member',
                  ].join(' · '),
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
                ),
                if (next != null)
                  Text(
                    'Serving ${DateFormat('MMM d').format(next.assignment.serviceDate)} · ${next.assignment.role}',
                    style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
                  ),
              ],
            ),
          ),
          if (isLeader && !isMe)
            PopupMenuButton<String>(
              icon: Icon(Icons.more_horiz,
                  size: 18, color: cs.onSurfaceVariant),
              color: cs.surfaceContainer,
              onSelected: (v) async {
                final newRole = isLeaderRole ? 'member' : 'leader';
                final ok = await ref
                    .read(syncServiceProvider)
                    .setMemberRole(p.id, newRole);
                if (!context.mounted) return;
                ref.invalidate(allProfilesProvider);
                if (!ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Role change failed.')),
                  );
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'toggle',
                  child: Row(children: [
                    Icon(isLeaderRole
                        ? Icons.person_outline
                        : Icons.shield_outlined),
                    const SizedBox(width: 8),
                    Text(isLeaderRole ? 'Make member' : 'Make editor'),
                  ]),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
