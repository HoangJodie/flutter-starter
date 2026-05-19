import 'package:dio/dio.dart';
import 'package:flutter_demo/data/data_sources/login_data_source.dart';
import 'package:flutter_demo/data/data_sources/order_datasource.dart';
import 'package:flutter_demo/data/data_sources/product_datasource.dart';
import 'package:flutter_demo/data/data_sources/profile_data_source.dart';
import 'package:flutter_demo/data/services/apis/application_service_shared.dart';
import 'package:flutter_demo/data/services/config/api_config.dart';
import 'package:flutter_demo/data/services/models/request/create_order_request.dart';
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

  group('OrderDataSource', () {
    test('gets payment methods and parses response', () async {
      final client =
          FakeNetworkClient()
            ..responses[APIConfig.getPaymentMethods] = {
              'status': true,
              'data': ['credit_card', 'paypal'],
            };
      final dataSource = OrderDataSource(
        networkServiceShared: serviceWith(client),
      );

      final response = await dataSource.getPaymentMethods();

      expect(client.lastUri, APIConfig.getPaymentMethods);
      expect(response.status, isTrue);
      expect(response.data, ['credit_card', 'paypal']);
    });

    test('posts create order request and parses response', () async {
      final client =
          FakeNetworkClient()
            ..responses[APIConfig.createOrder] = {
              'status': true,
              'data': {
                'id': 1,
                'userId': 3,
                'items': [
                  {'productId': 1, 'quantity': 2, 'price': 99.99},
                ],
                'totalAmount': 199.98,
                'shippingAddress': '123 Main St',
                'paymentMethod': 'credit_card',
                'status': 'pending',
              },
            };
      final dataSource = OrderDataSource(
        networkServiceShared: serviceWith(client),
      );

      final response = await dataSource.createOrder(
        const CreateOrderRequest(
          items: [
            CreateOrderItemRequest(productId: 1, quantity: 2, price: 99.99),
          ],
          totalAmount: 199.98,
          shippingAddress: '123 Main St',
          paymentMethod: 'credit_card',
        ),
      );

      expect(client.lastUri, APIConfig.createOrder);
      expect(client.lastData, {
        'items': [
          {'productId': 1, 'quantity': 2, 'price': 99.99},
        ],
        'totalAmount': 199.98,
        'shippingAddress': '123 Main St',
        'paymentMethod': 'credit_card',
      });
      expect(response.status, isTrue);
      expect(response.data?.id, 1);
    });

    test('gets orders and parses response', () async {
      final client =
          FakeNetworkClient()
            ..responses[APIConfig.getOrders] = {
              'status': true,
              'data': [
                {
                  'id': 1,
                  'userId': 3,
                  'items': [
                    {'productId': 1, 'quantity': 2, 'price': 99.99},
                  ],
                  'totalAmount': 199.98,
                  'shippingAddress': '123 Main St',
                  'paymentMethod': 'credit_card',
                  'status': 'pending',
                },
              ],
            };
      final dataSource = OrderDataSource(
        networkServiceShared: serviceWith(client),
      );

      final response = await dataSource.getOrders();

      expect(client.lastUri, APIConfig.getOrders);
      expect(response.status, isTrue);
      expect(response.data.single.id, 1);
    });

    test('parses order responses from non-string-keyed maps', () async {
      final client =
          FakeNetworkClient()
            ..responses[APIConfig.getPaymentMethods] = {
              'status': true,
              'data': ['credit_card'],
            }
            ..responses[APIConfig.getOrders] = Map<dynamic, dynamic>.from({
              'status': true,
              'data': [
                {
                  'id': 2,
                  'userId': 3,
                  'items': <Map<String, dynamic>>[],
                  'totalAmount': 45,
                  'shippingAddress': '456 Main St',
                  'paymentMethod': 'paypal',
                  'status': 'delivered',
                },
              ],
            })
            ..responses[APIConfig.createOrder] = Map<dynamic, dynamic>.from({
              'status': true,
              'data': {
                'id': 3,
                'userId': 3,
                'items': <Map<String, dynamic>>[],
                'totalAmount': 10,
                'shippingAddress': '789 Main St',
                'paymentMethod': 'credit_card',
                'status': 'pending',
              },
            });
      final dataSource = OrderDataSource(
        networkServiceShared: serviceWith(client),
      );

      final methods = await dataSource.getPaymentMethods();
      final orders = await dataSource.getOrders();
      final created = await dataSource.createOrder(
        const CreateOrderRequest(
          items: [],
          totalAmount: 10,
          shippingAddress: '789 Main St',
          paymentMethod: 'credit_card',
        ),
      );

      expect(methods.data, ['credit_card']);
      expect(orders.data.single.id, 2);
      expect(created.data?.id, 3);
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
