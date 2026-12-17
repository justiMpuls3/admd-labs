import 'dart:io';

Future<void> main() async {
  final server = await HttpServer.bind(InternetAddress.anyIPv4, 8080);
  print('Echo server listening on :8080');

  await for (final request in server) {
    if (request.uri.path == '/echo' &&
        WebSocketTransformer.isUpgradeRequest(request)) {
      final socket = await WebSocketTransformer.upgrade(request);
      print('Client connected');
      socket.listen(
        (data) {
          print('Received: $data');
          socket.add(data);
        },
        onDone: () => print('Client disconnected'),
      );
    } else {
      request.response
        ..statusCode = HttpStatus.notFound
        ..close();
    }
  }
}