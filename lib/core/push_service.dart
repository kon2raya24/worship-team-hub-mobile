import 'package:firebase_messaging/firebase_messaging.dart';

import 'supabase_client.dart';

/// Registers this device's FCM token against the signed-in user so the
/// `send-push` Edge Function can reach them. Idempotent — safe to call on
/// every app launch; the device_tokens row is upserted by token.
///
/// Uses the deprecated getToken/onTokenRefresh on purpose: their replacement
/// (register/onRegistered) yields a Firebase Installation ID, which the
/// `send-push` Edge Function can't target yet. Migrate both together.
// ignore_for_file: deprecated_member_use
class PushService {
  static bool _refreshWired = false;

  static Future<void> registerForUser(String userId) async {
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      final token = await messaging.getToken();
      if (token != null) await _store(userId, token);

      // Tokens rotate; keep the row current for whoever is signed in *now*
      // (the listener outlives this call, and users can switch).
      if (!_refreshWired) {
        _refreshWired = true;
        messaging.onTokenRefresh.listen((t) {
          final uid = supabase.auth.currentUser?.id;
          if (uid != null) _store(uid, t);
        });
      }
    } catch (_) {
      // Firebase/messaging unavailable (e.g. no Google Play services) — skip.
    }
  }

  /// Drop this device's token row before signing out, so the signed-out user
  /// stops getting pushes here and the next user's upsert of the same token
  /// isn't blocked by RLS on the old owner's row. Must run while the session
  /// is still live.
  static Future<void> unregister() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await supabase.from('device_tokens').delete().eq('token', token);
      }
    } catch (_) {
      // Offline / no Firebase — the server-side row just goes stale.
    }
  }

  static Future<void> _store(String userId, String token) async {
    try {
      await supabase.from('device_tokens').upsert(
        {
          'user_id': userId,
          'token': token,
          'platform': 'android',
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        },
        onConflict: 'token',
      );
    } catch (_) {
      // Offline or transient — it'll re-register on the next launch.
    }
  }
}
