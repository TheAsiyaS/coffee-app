import 'dart:convert';
import 'dart:typed_data';

import 'package:coffeeapp/core/network/json_client.dart';
import 'package:dio/dio.dart';

/// Answers requests with [respond] instead of using the network.
class FakeHttp implements HttpClientAdapter {
  FakeHttp(this.respond);

  FakeHttp.offline() : respond = _fail;

  /// Returns the status code and the body.
  (int, Object) Function(RequestOptions request) respond;
  final List<RequestOptions> requests = [];

  static (int, Object) _fail(RequestOptions request) =>
      throw DioException.connectionError(
        requestOptions: request,
        reason: 'offline',
      );

  JsonClient client(String baseUrl) =>
      JsonClient(baseUrl: baseUrl, adapter: this);

  void goOffline() => respond = _fail;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = respond(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
