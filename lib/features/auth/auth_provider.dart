import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateProvider;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase_client.dart';
import '../../data/db/app_db.dart';
import '../../data/sync/sync_service.dart';
import 'biometric_service.dart';

/// Stream of auth state changes — emits whenever the user signs in / out.
final authStateProvider = StreamProvider<AuthState>((ref) {
  return supabase.auth.onAuthStateChange;
});

/// Current session (null when signed out). Reactive to auth state changes.
final sessionProvider = Provider<Session?>((ref) {
  ref.watch(authStateProvider);
  return supabase.auth.currentSession;
});

/// True when a real Supabase session is active.
final isSignedInProvider = Provider<bool>((ref) {
  return ref.watch(sessionProvider) != null;
});

/// Offline mode: set true when biometric sign-in succeeded but the network
/// call to Supabase failed. The router treats this as "signed in" so the
/// user can browse cached Drift data. Writes that hit Supabase will still
/// fail naturally — code paths that need a real user check
/// supabase.auth.currentUser independently.
final offlineModeProvider = StateProvider<bool>((ref) => false);

/// Combined "user can see the home screen" check.
final effectiveSignedInProvider = Provider<bool>((ref) {
  if (ref.watch(isSignedInProvider)) return true;
  return ref.watch(offlineModeProvider);
});

/// True when the live session still owes its second factor: the account has a
/// verified TOTP factor but the session is only AAL1. Read from the session
/// JWT itself (no network), so it also holds for a password-only session
/// restored from disk on relaunch. The router keeps the user on /mfa while
/// this is true. Offline mode has no session, so it never owes a code.
bool sessionOwesMfa() {
  final aal = supabase.auth.mfa.getAuthenticatorAssuranceLevel();
  return aal.nextLevel == AuthenticatorAssuranceLevels.aal2 &&
      aal.currentLevel != AuthenticatorAssuranceLevels.aal2;
}

/// The email used for the active session, falling back to the offline
/// credentials when in offline mode.
final activeEmailProvider = FutureProvider<String?>((ref) async {
  final session = ref.watch(sessionProvider);
  if (session?.user.email != null) return session!.user.email;
  // Offline: read the email we cached on the last successful sign-in.
  ref.watch(offlineModeProvider);
  final svc = ref.watch(biometricServiceProvider);
  if (svc == null) return null;
  final creds = await svc.readCredentials();
  return creds?.email;
});

/// Looks up the signed-in user's profile (display name + role) from the
/// local Drift cache. Used to gate leader-only UI (compose buttons, edit
/// actions). Returns null if no session or no profile row yet synced.
///
/// Offline path: when there's no live Supabase session, we fall back to the
/// user id stashed in secure storage on the last successful sign-in so the
/// leader UI keeps working and the home screen can greet the user by name.
///
/// A live Drift watch, so the role shows up as soon as the first sync writes
/// the profiles table (a one-shot read before that sync would stay null).
final currentProfileProvider = StreamProvider<ProfileRow?>((ref) async* {
  ref.watch(authStateProvider); // re-fire on sign-out
  ref.watch(offlineModeProvider); // re-fire on offline-mode toggle
  // Watch everything before the first await (Riverpod 3 rejects ref.watch
  // after an async gap).
  final svc = ref.watch(biometricServiceProvider);
  final db = ref.watch(appDbProvider);
  final id = supabase.auth.currentUser?.id ?? await svc?.readUserId();
  if (id == null) {
    yield null;
    return;
  }
  yield* db.watchProfile(id);
});

/// Leader gate for add/edit UI. Derived from [currentProfileProvider] but
/// deliberately "sticky": it only changes when the profile *resolves* to a
/// value. While the profile is momentarily reloading — Supabase fires
/// onAuthStateChange on every token refresh / app resume, which re-runs
/// currentProfileProvider — we keep the last known answer. Without this the
/// leader-only buttons (add/edit) blink out during those transient reloads.
final isLeaderProvider = NotifierProvider<IsLeaderNotifier, bool>(
  IsLeaderNotifier.new,
);

class IsLeaderNotifier extends Notifier<bool> {
  bool _last = false;

  @override
  bool build() {
    final async = ref.watch(currentProfileProvider);
    // hasValue is true for resolved data *and* for a reload that preserved
    // the previous value; false for a first/empty load or a bare error — in
    // which case we fall through and keep [_last].
    if (async.hasValue) {
      _last = async.value?.role == 'leader';
    }
    return _last;
  }
}

/// Best-effort exit from offline mode once the network is back. [offlineMode]
/// is a one-way latch set by the login flow when a biometric unlock can't
/// reach Supabase; nothing else clears it, so a brief network blip at unlock
/// would leave the "Offline" banner stuck on even after the connection
/// returns. Called from the connectivity listener and the shell's poll, this
/// restores a real session from the stored credentials and drops the flag.
///
/// No-op unless we're actually latched in offline mode, so it's cheap to call
/// often. Mirrors the biometric sign-in's online path; if the account has 2FA
/// the router then asks for the code (see [sessionOwesMfa]).
Future<void> recoverFromOfflineMode(WidgetRef ref) async {
  if (!ref.read(offlineModeProvider)) return;
  // A real session may already exist (e.g. restored from storage on launch);
  // if so, the latch is simply stale — drop it.
  if (supabase.auth.currentSession != null) {
    ref.read(offlineModeProvider.notifier).state = false;
    return;
  }
  final svc = ref.read(biometricServiceProvider);
  final creds = await svc?.readCredentials();
  if (creds == null) return;
  try {
    await supabase.auth
        .signInWithPassword(email: creds.email, password: creds.password)
        .timeout(const Duration(seconds: 8));
    // The user signed out while we were signing in — don't resurrect them.
    if (!ref.read(offlineModeProvider)) {
      await supabase.auth.signOut();
      return;
    }
    ref.read(offlineModeProvider.notifier).state = false;
  } catch (_) {
    // Still unreachable, or the password changed online — stay offline and
    // try again on the next online tick.
  }
}
