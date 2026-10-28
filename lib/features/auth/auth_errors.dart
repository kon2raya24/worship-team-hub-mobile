import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// True for errors that look like the device just can't reach Supabase
/// (vs. a real auth rejection). Used to decide whether to fall back to the
/// stored-credentials offline path.
bool isNetworkError(Object e) {
  // supabase_flutter v2 throws this for any network-layer failure. Catch
  // it by type so we don't depend on the message text.
  if (e is AuthRetryableFetchException) return true;
  if (e is TimeoutException) return true;
  bool looksNetwork(String s) =>
      s.contains('failed host lookup') ||
      s.contains('network is unreachable') ||
      s.contains('socketexception') ||
      s.contains('connection refused') ||
      s.contains('connection closed') ||
      s.contains('connection reset') ||
      s.contains('timeoutexception') ||
      s.contains('clientexception') ||
      s.contains('handshakeexception');
  if (e is AuthException && looksNetwork(e.message.toLowerCase())) return true;
  return looksNetwork(e.toString().toLowerCase());
}

/// Translate raw Supabase / network errors into messages a non-engineer
/// can actually act on. Falls back to the raw message only when we don't
/// have a known case.
String friendlyAuthError(Object error) {
  if (error is AuthException) {
    final msg = error.message.toLowerCase();
    if (msg.contains('invalid login credentials') ||
        msg.contains('invalid email or password')) {
      return 'Wrong email or password.';
    }
    if (msg.contains('email not confirmed')) {
      return 'Confirm your email — we sent you a link.';
    }
    if (msg.contains('user already registered') ||
        msg.contains('already registered')) {
      return 'That email is already in use. Sign in instead.';
    }
    if (msg.contains('password should be at least') ||
        msg.contains('weak password')) {
      return 'Pick a stronger password (8+ characters).';
    }
    if (msg.contains('unable to validate email') ||
        msg.contains('invalid email')) {
      return 'That doesn\'t look like a valid email address.';
    }
    if (msg.contains('rate limit') || msg.contains('over_email_send')) {
      return 'Too many attempts. Wait a minute and try again.';
    }
    if (msg.contains('user not found')) {
      return 'No account with that email.';
    }
    if (msg.contains('signup is disabled') ||
        msg.contains('signups not allowed')) {
      return 'New sign-ups are currently closed. Ask your worship leader.';
    }
    // Network-ish failures wrapped in AuthException
    if (isNetworkError(error)) {
      return 'Can\'t reach the server. Check your connection.';
    }
    // Generic fall-through — show the original (already user-readable).
    return _toSentence(error.message);
  }
  if (error is TimeoutException ||
      error.toString().toLowerCase().contains('timeoutexception')) {
    return 'Server took too long to respond. Try again.';
  }
  if (isNetworkError(error)) {
    return 'Can\'t reach the server. Check your connection.';
  }
  return 'Something went wrong. Try again.';
}

String _toSentence(String s) {
  if (s.isEmpty) return s;
  final trimmed = s.trim();
  final firstUpper = trimmed[0].toUpperCase() + trimmed.substring(1);
  return firstUpper.endsWith('.') ? firstUpper : '$firstUpper.';
}
