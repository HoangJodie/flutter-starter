import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/services/models/request/create_order_request.dart';
import 'package:flutter_demo/domain/entities/orders/order_entity.dart';

abstract class IOrderRepository {
  Future<Result<List<String>, ApiError>> getPaymentMethods();

  Future<Result<List<OrderEntity>, ApiError>> getOrders();

  Future<Result<OrderEntity, ApiError>> createOrder(
    CreateOrderRequest request,
  );
}
