import 'package:dio/dio.dart';

abstract class INetworkClient {

  void updateHeader(String key, String value);

  // ✅ Thêm method này
  Future<dynamic> get(
    String uri, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  });

  Future<dynamic> post(
    String uri, {
    data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  });

  Future<dynamic> downloadBytes(
    String uri, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  });
}