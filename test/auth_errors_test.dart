import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:worship_team_hub/features/auth/auth_errors.dart';

void main() {
  test('network-shaped failures are detected', () {
    expect(isNetworkError(TimeoutException('x')), isTrue);
    expect(isNetworkError(const AuthException('SocketException: failed host lookup')), isTrue);
    expect(isNetworkError(Exception('Connection refused')), isTrue);
    expect(isNetworkError(const AuthException('Invalid login credentials')), isFalse);
  });

  test('friendly messages', () {
    expect(friendlyAuthError(const AuthException('Invalid login credentials')),
        'Wrong email or password.');
    expect(friendlyAuthError(const AuthException('Email rate limit exceeded')),
        'Too many attempts. Wait a minute and try again.');
    expect(friendlyAuthError(TimeoutException('x')),
        'Server took too long to respond. Try again.');
    expect(friendlyAuthError(Exception('SocketException: network is unreachable')),
        "Can't reach the server. Check your connection.");
    expect(friendlyAuthError(const AuthException('something odd')), 'Something odd.');
    expect(friendlyAuthError(StateError('?')), 'Something went wrong. Try again.');
  });
}
