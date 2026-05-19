import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/services/models/request/create_order_request.dart';
import 'package:flutter_demo/domain/entities/orders/order_entity.dart';
import 'package:flutter_demo/domain/repositories/order_repository_interface.dart';
import 'package:injectable/injectable.dart';

abstract class IOrderUseCase {
  Future<Result<List<String>, ApiError>> getPaymentMethods();

  Future<Result<List<OrderEntity>, ApiError>> getOrders();

  Future<Result<OrderEntity, ApiError>> createOrder(
    CreateOrderRequest request,
  );
}

@Injectable(as: IOrderUseCase)
class OrderUseCase implements IOrderUseCase {
  final IOrderRepository _repository;

  OrderUseCase({required IOrderRepository repository})
    : _repository = repository;

  @override
  Future<Result<List<String>, ApiError>> getPaymentMethods() async {
    return await _repository.getPaymentMethods();
  }

  @override
  Future<Result<List<OrderEntity>, ApiError>> getOrders() async {
    return await _repository.getOrders();
  }

  @override
  Future<Result<OrderEntity, ApiError>> createOrder(
    CreateOrderRequest request,
  ) async {
    return await _repository.createOrder(request);
  }
}
