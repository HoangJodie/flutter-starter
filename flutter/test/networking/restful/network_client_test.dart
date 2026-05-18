import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_demo/networking/restful/network_client.dart';
import 'package:flutter_demo/networking/restful/network_config.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeHttpClientAdapter implements HttpClientAdapter {
  RequestOptions? lastOptions;
  Object? error;
  dynamic data;
  int statusCode;

  FakeHttpClientAdapter({
    this.data = const {'ok': true},
    this.statusCode = 200,
    this.error,
  });

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastOptions = options;
    if (error != null) {
      throw error!;
    }

    final body =
        data is List<int>
            ? data as List<int>
            : utf8.encode(jsonEncode(data));

    return ResponseBody.fromBytes(
      body,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [
          data is List<int> ? 'application/octet-stream' : 'application/json',
        ],
      },
    );
  }
}

void main() {
  NetworkClient buildClient({
    String? baseUrl = 'https://example.com',
    Map<String, dynamic>? headers,
    FakeHttpClientAdapter? adapter,
  }) {
    final client = NetworkClient(
      NetworkConfig(baseUrl: baseUrl, headers: headers ?? {}),
    );
    if (adapter != null) {
      client.dio.httpClientAdapter = adapter;
    }
    return client;
  }

  group('NetworkClient', () {
    test('initializes dio options from config', () {
      final client = buildClient(
        headers: {'Authorization': 'Bearer token'},
      );

      expect(client.dio.options.baseUrl, 'https://example.com');
      expect(client.dio.options.headers['Authorization'], 'Bearer token');
      expect(client.dio.options.connectTimeout, const Duration(seconds: 30));
      expect(client.dio.options.receiveTimeout, const Duration(seconds: 30));
    });

    test('updateHeader updates non-empty header key', () {
      final client = buildClient(headers: {});

      client.updateHeader('Authorization', 'Bearer updated');

      expect(client.config.headers?['Authorization'], 'Bearer updated');
      expect(client.dio.options.headers['Authorization'], 'Bearer updated');
    });

    test('updateHeader ignores empty header key', () {
      final client = buildClient(headers: {});

      client.updateHeader('', 'ignored');

      expect(client.dio.options.headers.containsKey(''), isFalse);
    });

    test('get returns response data and forwards query/options', () async {
      final adapter = FakeHttpClientAdapter(data: {'name': 'product'});
      final client = buildClient(adapter: adapter);

      final result = await client.get(
        '/products',
        queryParameters: {'page': 1},
        options: {'x-test': 'yes'},
      );

      expect(result, {'name': 'product'});
      expect(adapter.lastOptions?.path, '/products');
      expect(adapter.lastOptions?.queryParameters['page'], 1);
      expect(adapter.lastOptions?.headers['x-test'], 'yes');
    });

    test('post returns response data and forwards body', () async {
      final adapter = FakeHttpClientAdapter(data: {'created': true});
      final client = buildClient(adapter: adapter);

      final result = await client.post('/products', data: {'name': 'Watch'});

      expect(result, {'created': true});
      expect(adapter.lastOptions?.method, 'POST');
      expect(adapter.lastOptions?.data, {'name': 'Watch'});
    });

    test('downloadBytes returns byte response data', () async {
      final bytes = utf8.encode('file-bytes');
      final adapter = FakeHttpClientAdapter(data: bytes);
      final client = buildClient(adapter: adapter);

      final result = await client.downloadBytes('/file');

      expect(result, bytes);
      expect(adapter.lastOptions?.responseType, ResponseType.bytes);
    });

    test('throws ArgumentError for relative uri when baseUrl is empty', () {
      final client = buildClient(baseUrl: '');

      expect(() => client.get('/relative'), throwsA(isA<ArgumentError>()));
    });

    test('allows absolute uri when baseUrl is empty', () async {
      final adapter = FakeHttpClientAdapter(data: {'ok': true});
      final client = buildClient(baseUrl: '', adapter: adapter);

      final result = await client.get('https://example.com/products');

      expect(result, {'ok': true});
    });

    test('rethrows dio errors from get', () async {
      final error = DioException(
        requestOptions: RequestOptions(path: '/products'),
        type: DioExceptionType.badResponse,
      );
      final adapter = FakeHttpClientAdapter(error: error);
      final client = buildClient(adapter: adapter);

      expect(() => client.get('/products'), throwsA(error));
    });
  });
}
