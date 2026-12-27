import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:worship_team_hub/core/quiet_limit.dart';

void main() {
  test('a slow reply finishes; silence gives up', () async {
    final server = await HttpServer.bind('127.0.0.1', 0);
    addTearDown(() => server.close(force: true));
    server.listen((r) async {
      if (r.uri.path == '/silent') return;
      r.response.bufferOutput = false;
      for (var i = 0; i < 5; i++) {
        r.response.write('x');
        await r.response.flush();
        if (r.uri.path == '/half') return;
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
      await r.response.close();
    });
    final client = QuietLimitClient(limit: const Duration(seconds: 1));
    addTearDown(client.close);
    Future<String> get(String path) =>
        client.read(Uri.parse('http://127.0.0.1:${server.port}$path'));

    expect(await get('/slow'), 'xxxxx', reason: 'took 1.5 s in all');
    await expectLater(get('/silent'), throwsA(isA<TimeoutException>()));
    await expectLater(get('/half'), throwsA(isA<TimeoutException>()));
  });

  test('a connection that never opens is dropped, not left to send later', () async {
    final server = await ServerSocket.bind('127.0.0.1', 0);
    addTearDown(server.close);
    server.listen((_) {}); // never answers the secure handshake
    final client = QuietLimitClient(limit: const Duration(seconds: 1));
    addTearDown(client.close);
    await expectLater(client.read(Uri.parse('https://127.0.0.1:${server.port}')),
        throwsA(isA<http.ClientException>()));
  });
}
