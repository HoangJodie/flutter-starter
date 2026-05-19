import 'package:flutter_demo/data/services/apis/application_service_shared.dart';
import 'package:flutter_demo/data/services/config/api_config.dart';
import 'package:flutter_demo/data/services/models/order_response.dart';
import 'package:flutter_demo/data/services/models/payment_methods_response.dart';
import 'package:flutter_demo/data/services/models/request/create_order_request.dart';
import 'package:injectable/injectable.dart';

abstract class IOrderDataSource {
  Future<PaymentMethodsResponse> getPaymentMethods();

  Future<OrdersResponse> getOrders();

  Future<OrderResponse> createOrder(CreateOrderRequest request);
}

@LazySingleton(as: IOrderDataSource)
class OrderDataSource implements IOrderDataSource {
  final NetworkServiceShared _networkServiceShared;

  OrderDataSource({required NetworkServiceShared networkServiceShared})
    : _networkServiceShared = networkServiceShared;

  @override
  Future<PaymentMethodsResponse> getPaymentMethods() async {
    final response = await _networkServiceShared.abpNetworkClient.get(
      APIConfig.getPaymentMethods,
    );

    if (response is Map<String, dynamic>) {
      return PaymentMethodsResponse.fromJson(response);
    }

    return PaymentMethodsResponse.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  @override
  Future<OrdersResponse> getOrders() async {
    final response = await _networkServiceShared.abpNetworkClient.get(
      APIConfig.getOrders,
    );

    if (response is Map<String, dynamic>) {
      return OrdersResponse.fromJson(response);
    }

    return OrdersResponse.fromJson(Map<String, dynamic>.from(response as Map));
  }

  @override
  Future<OrderResponse> createOrder(CreateOrderRequest request) async {
    final response = await _networkServiceShared.abpNetworkClient.post(
      APIConfig.createOrder,
      data: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return OrderResponse.fromJson(response);
    }

    return OrderResponse.fromJson(Map<String, dynamic>.from(response as Map));
  }
}
