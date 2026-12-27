import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// Gives up on a connection that has gone silent. One reply that never comes
/// (even to the login renewal) would hold up every later save until a restart.
/// Limits the silence, not the total: slow downloads that keep moving finish.
class QuietLimitClient extends http.BaseClient {
  QuietLimitClient({this.limit = const Duration(seconds: 20)});

  final Duration limit;
  // Stops connecting before [limit] is up: otherwise a request the app gave up
  // on is still sent once the signal returns, over whatever was saved since.
  late final _inner =
      IOClient(HttpClient()..connectionTimeout = limit * .75);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    // Sending gives no sign of progress, so allow for a 10 KB/s upload.
    final upload = Duration(seconds: (request.contentLength ?? 0) ~/ 10000);
    final r = await _inner.send(request).timeout(limit + upload);
    return http.StreamedResponse(
      r.stream.timeout(limit),
      r.statusCode,
      contentLength: r.contentLength,
      request: r.request,
      headers: r.headers,
      isRedirect: r.isRedirect,
      persistentConnection: r.persistentConnection,
      reasonPhrase: r.reasonPhrase,
    );
  }

  @override
  void close() => _inner.close();
}
