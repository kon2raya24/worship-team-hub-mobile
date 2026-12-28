import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthChangeEvent;

import '../data/db/app_db.dart' show startOfToday;
import '../data/sync/connectivity.dart';
import '../data/sync/providers.dart';
import '../data/sync/sync_service.dart';
import '../features/auth/auth_provider.dart';
import '../features/schedule/roster.dart';
import 'push_service.dart';
import 'reminder_service.dart';
import 'supabase_client.dart';

/// Wraps every primary route with a persistent bottom navigation bar.
/// Each [StatefulShellBranch] keeps its own nav stack — going into a
/// song detail and tapping a different tab preserves the song detail
/// when you come back to the Songs tab.
///
/// Because the shell stays mounted for the whole signed-in session, it's
/// also where we keep the data fresh: pull from Supabase whenever the app
/// returns to the foreground, plus a light poll while it's open and online.
/// Without this the local Drift cache only refreshed on cold start, on an
/// offline→online flip, or when the user tapped Sync — so records added on
/// the web or by a teammate stayed invisible until a manual sync.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, required this.navShell});

  final StatefulNavigationShell navShell;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell>
    with WidgetsBindingObserver {
  /// How often to refresh while the app is open and online. Frequent enough
  /// that a teammate's change shows up quickly; gentle enough on data/battery.
  static const _pollInterval = Duration(seconds: 30);

  Timer? _pollTimer;
  late final _rejected = ref.read(syncServiceProvider).rejectedCount;
  DateTime _day = startOfToday();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startPolling();
    _registerPush();
    // A session can arrive after the shell is up (offline-mode recovery,
    // MFA verify) — register then too.
    ref.listenManual(authStateProvider, (_, next) {
      if (next.value?.event == AuthChangeEvent.signedIn) _registerPush();
    });
    // Re-plan "serving tomorrow" reminders whenever the synced schedule
    // changes.
    ref.listenManual(upcomingScheduleStreamProvider, (_, next) {
      final uid = supabase.auth.currentUser?.id;
      final list = next.value;
      if (uid != null && list != null) unawaited(ReminderService.sync(list, uid));
    }, fireImmediately: true);
    _rejected.addListener(_showRejected);
  }

  void _showRejected() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      duration: Duration(seconds: 8),
      content: Text("A change you made offline couldn't be saved. Someone may "
          'have changed or removed it since. If it was a song, open Edit on it '
          'to get your text back.'),
    ));
  }

  void _registerPush() {
    final user = supabase.auth.currentUser;
    if (user != null) unawaited(PushService.registerForUser(user.id));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pollTimer?.cancel();
    _rejected.removeListener(_showRejected);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Coming back to the app: pull immediately so the user sees current
      // data, then resume the steady poll.
      _syncIfOnline();
      _startPolling();
    } else if (state == AppLifecycleState.paused) {
      // No point polling in the background.
      _pollTimer?.cancel();
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(_pollInterval, (_) => _syncIfOnline());
  }

  void _syncIfOnline() {
    if (!mounted) return;
    // These queries fix "today" when they start; restart them on a new day.
    if (_day != startOfToday()) {
      _day = startOfToday();
      ref.invalidate(upcomingSetlistsStreamProvider);
      ref.invalidate(pastSetlistsStreamProvider);
      ref.invalidate(upcomingScheduleStreamProvider);
    }
    // Only skip when we positively know we're offline; if connectivity is
    // still unknown, attempt the sync and let the network call fail fast.
    final conn = ref.read(connectivityProvider).value;
    if (conn != null && !isOnline(conn)) return;
    unawaited(_recoverThenSync());
  }

  /// If a network blip left us latched in offline mode, restore the real
  /// session first (no-op otherwise) so the "Offline" banner clears, then
  /// pull fresh data.
  Future<void> _recoverThenSync() async {
    await recoverFromOfflineMode(ref);
    if (!mounted) return;
    await ref.read(syncServiceProvider).syncAll();
  }

  static const _items = [
    _NavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    _NavItem(
      icon: Icons.calendar_month_outlined,
      activeIcon: Icons.calendar_month,
      label: 'Schedule',
    ),
    _NavItem(
      icon: Icons.queue_music_outlined,
      activeIcon: Icons.queue_music,
      label: 'Setlists',
    ),
    _NavItem(
      icon: Icons.library_music_outlined,
      activeIcon: Icons.library_music,
      label: 'Songs',
    ),
    _NavItem(
      icon: Icons.more_horiz,
      activeIcon: Icons.more_horiz,
      label: 'More',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final unanswered = unansweredDays(
        ref.watch(upcomingScheduleStreamProvider).value ?? const [],
        ref.watch(currentProfileProvider).value?.id);
    // Back from another tab goes to Home first; from Home it leaves the app.
    return PopScope(
      canPop: widget.navShell.currentIndex == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) widget.navShell.goBranch(0);
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: widget.navShell,
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: cs.surfaceContainer,
            border: Border(top: BorderSide(color: cs.outlineVariant)),
          ),
          child: SafeArea(
            top: false,
            child: NavigationBarTheme(
              data: NavigationBarThemeData(
                backgroundColor: Colors.transparent,
                elevation: 0,
                indicatorColor: cs.primary.withValues(alpha: 0.18),
                iconTheme: WidgetStateProperty.resolveWith(
                  (states) => IconThemeData(
                    color: states.contains(WidgetState.selected)
                        ? cs.primary
                        : cs.onSurfaceVariant,
                    size: 22,
                  ),
                ),
                labelTextStyle: WidgetStateProperty.resolveWith(
                  (states) => TextStyle(
                    color: states.contains(WidgetState.selected)
                        ? cs.onSurface
                        : cs.onSurfaceVariant,
                    fontSize: 11,
                    fontWeight: states.contains(WidgetState.selected)
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                ),
              ),
              // The bar's height is fixed and five labels share the width, so
              // very large text would wrap "Schedule" out of the bar.
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.15,
                child: NavigationBar(
                  height: 64,
                  selectedIndex: widget.navShell.currentIndex,
                  labelBehavior:
                      NavigationDestinationLabelBehavior.alwaysShow,
                  onDestinationSelected: (i) {
                    // Always land on the tab's root (its menu/list), not the last
                    // page viewed in that branch — initialLocation: true resets it.
                    widget.navShell.goBranch(i, initialLocation: true);
                  },
                  destinations: _items
                      .map(
                        (item) => NavigationDestination(
                          icon: _badge(item, unanswered, item.icon),
                          selectedIcon: _badge(item, unanswered, item.activeIcon),
                          label: item.label,
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Schedule shows how many days are waiting for this person's answer.
Widget _badge(_NavItem item, int unanswered, IconData icon) => item.label == 'Schedule'
    ? Badge.count(count: unanswered, isLabelVisible: unanswered > 0, child: Icon(icon))
    : Icon(icon);

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
  final IconData icon;
  final IconData activeIcon;
  final String label;
}
