import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Signs [id] in without a server.
Future<void> signIn(String id) async {
  final exp = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600;
  String part(Object o) => base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  await Supabase.instance.client.auth.recoverSession(jsonEncode({
    'access_token': '${part({'alg': 'none'})}.${part({'exp': exp, 'sub': id})}.${part('x')}',
    'refresh_token': 'r',
    'token_type': 'bearer',
    'expires_in': 3600,
    'expires_at': exp,
    'user': {
      'id': id, 'aud': 'authenticated', 'created_at': '2026-01-01T00:00:00Z',
      'app_metadata': <String, Object>{}, 'user_metadata': <String, Object>{},
    },
  }));
}
