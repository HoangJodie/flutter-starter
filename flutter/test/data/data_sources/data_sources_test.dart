import 'package:dio/dio.dart';
import 'package:flutter_demo/data/data_sources/login_data_source.dart';
import 'package:flutter_demo/data/data_sources/product_datasource.dart';
import 'package:flutter_demo/data/data_sources/profile_data_source.dart';
import 'package:flutter_demo/data/services/apis/application_service_shared.dart';
import 'package:flutter_demo/data/services/config/api_config.dart';
import 'package:flutter_demo/networking/graphql/graphql_client_interface.dart';
import 'package:flutter_demo/networking/restful/network_client_interface.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeNetworkServiceShared implements NetworkServiceShared {
  final INetworkClient networkClient;

  FakeNetworkServiceShared(this.networkClient);

  @override
  INetworkClient get abpNetworkClient => networkClient;

  @override
  IGraphqlClient get abpGraphqlClient => FakeGraphqlClient();

  @override
  Future<String> getOrRenewAccessToken() async => '';
}

class FakeNetworkClient implements INetworkClient {
  final responses = <String, dynamic>{};
  String? lastUri;
  dynamic lastData;
  Map<String, dynamic>? lastQueryParameters;

  @override
  Future<dynamic> get(
    String uri, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    lastUri = uri;
    lastQueryParameters = queryParameters;
    return responses[uri];
  }

  @override
  Future<dynamic> post(
    String uri, {
    data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    lastUri = uri;
    lastData = data;
    return responses[uri];
  }

  @override
  Future<dynamic> downloadBytes(
    String uri, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    lastUri = uri;
    return responses[uri];
  }

  @override
  void updateHeader(String key, String value) {}
}

void main() {
  FakeNetworkServiceShared serviceWith(FakeNetworkClient client) =>
      FakeNetworkServiceShared(client);

  group('LoginDataSource', () {
    test('posts login credentials and parses response', () async {
      final client =
          FakeNetworkClient()
            ..responses[APIConfig.login] = {
              'status': true,
              'data': {'token': 'token'},
            };
      final dataSource = LoginDataSource(
        networkServiceShared: serviceWith(client),
      );

      final response = await dataSource.login(
        username: 'johndoe',
        password: 'secret',
      );

      expect(client.lastUri, APIConfig.login);
      expect(client.lastData, {'username': 'johndoe', 'password': 'secret'});
      expect(response.status, isTrue);
      expect(response.token, 'token');
    });
  });

  group('ProductDataSource', () {
    test('gets products with filters and parses response', () async {
      final client =
          FakeNetworkClient()
            ..responses[APIConfig.getProducts] = {
              'status': true,
              'data': [
                {
                  'id': 1,
                  'name': 'Watch',
                  'description': 'Smart watch',
                  'image': 'image',
                  'price': 10,
                  'priceUnit': 'USD',
                },
              ],
            };
      final dataSource = ProductDataSource(
        networkServiceShared: serviceWith(client),
      );

      final response = await dataSource.getProducts(
        name: 'watch',
        priceUnit: 'USD',
      );

      expect(client.lastUri, APIConfig.getProducts);
      expect(client.lastQueryParameters, {'name': 'watch', 'priceUnit': 'USD'});
      expect(response.status, isTrue);
      expect(response.data.single.name, 'Watch');
    });

    test('gets product detail and reviews', () async {
      final client =
          FakeNetworkClient()
            ..responses[APIConfig.getProductById(1)] = {
              'status': true,
              'data': {
                'id': 1,
                'name': 'Watch',
                'description': 'Smart watch',
                'image': 'image',
                'price': 10,
                'priceUnit': 'USD',
              },
            }
            ..responses[APIConfig.getProductReviews(1)] = {
              'status': true,
              'data': [
                {
                  'id': 1,
                  'productId': 1,
                  'userId': 2,
                  'rating': 5,
                  'comment': 'Great',
                },
              ],
            };
      final dataSource = ProductDataSource(
        networkServiceShared: serviceWith(client),
      );

      final detail = await dataSource.getProductById(1);
      final reviews = await dataSource.getProductReviews(1);

      expect(detail.data.name, 'Watch');
      expect(reviews.data.single.rating, 5);
    });
  });

  group('ProfileDataSource', () {
    test('gets current profile and parses response', () async {
      final client =
          FakeNetworkClient()
            ..responses[APIConfig.getCurrentUserProfile] = {
              'status': true,
              'data': {
                'id': 1,
                'username': 'johndoe',
                'email': 'john@example.com',
                'age': 30,
                'role': 'user',
                'firstName': 'John',
                'lastName': 'Doe',
              },
            };
      final dataSource = ProfileDataSource(
        networkServiceShared: serviceWith(client),
      );

      final response = await dataSource.getCurrentUserProfile();

      expect(client.lastUri, APIConfig.getCurrentUserProfile);
      expect(response.status, isTrue);
      expect(response.data?.username, 'johndoe');
    });
  });
}

class FakeGraphqlClient implements IGraphqlClient {
  @override
  Future<dynamic> get(String query, Map<String, dynamic> variables) async {}
}
