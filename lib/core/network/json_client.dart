import 'package:dio/dio.dart';

import '../error/app_exception.dart';

typedef Json = Map<String, dynamic>;

/// Sends requests to a JSON API and turns every failure into an
/// [AppException].
class JsonClient {
  JsonClient({
    required String baseUrl,
    Map<String, String> headers = const {},
    HttpClientAdapter? adapter,
  }) : _dio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           connectTimeout: const Duration(seconds: 10),
           receiveTimeout: const Duration(seconds: 25),
           headers: headers,
         ),
       ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
  }

  final Dio _dio;

  Future<Json> get(String path, {Map<String, Object?> query = const {}}) =>
      _send(() => _dio.get<Object?>(path, queryParameters: query));

  Future<Json> post(String path, {required Json body}) =>
      _send(() => _dio.post<Object?>(path, data: body));

  Future<Json> _send(Future<Response<Object?>> Function() request) async {
    try {
      final data = (await request()).data;
      if (data is Json) return data;
      throw AppException.unknown;
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  static AppException _map(DioException error) {
    final response = error.response;
    if (response == null) return AppException.network;
    return switch (response.statusCode ?? 0) {
      429 => const AppException(
        'Too many requests. Wait a minute and try again.',
      ),
      >= 500 => const AppException(
        'This service is not available right now. Please try again later.',
      ),
      _ => AppException.unknown,
    };
  }
}
