import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/data_sources/order_datasource.dart';
import 'package:flutter_demo/data/services/models/request/create_order_request.dart';
import 'package:flutter_demo/domain/entities/orders/order_entity.dart';
import 'package:flutter_demo/domain/mapper/orders/order_mapper.dart';
import 'package:flutter_demo/domain/repositories/order_repository_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: IOrderRepository)
class OrderRepository implements IOrderRepository {
  final IOrderDataSource _orderDataSource;
  final OrderMapper _mapper;

  OrderRepository({
    required IOrderDataSource orderDataSource,
    required OrderMapper mapper,
  }) : _orderDataSource = orderDataSource,
       _mapper = mapper;

  @override
  Future<Result<List<String>, ApiError>> getPaymentMethods() async {
    try {
      final response = await _orderDataSource.getPaymentMethods();

      if (!response.status) {
        return Failure(
          ApiError(
            response.errorMessage ?? 'Failed to fetch payment methods',
          ),
        );
      }

      return Success(response.data);
    } catch (error) {
      return Failure(ApiError(error.toString()));
    }
  }

  @override
  Future<Result<List<OrderEntity>, ApiError>> getOrders() async {
    try {
      final response = await _orderDataSource.getOrders();

      if (!response.status) {
        return Failure(
          ApiError(response.errorMessage ?? 'Failed to fetch orders'),
        );
      }

      return Success(response.data.map(_mapper.mapToEntity).toList());
    } catch (error) {
      return Failure(ApiError(error.toString()));
    }
  }

  @override
  Future<Result<OrderEntity, ApiError>> createOrder(
    CreateOrderRequest request,
  ) async {
    try {
      final response = await _orderDataSource.createOrder(request);

      if (!response.status || response.data == null) {
        return Failure(
          ApiError(response.errorMessage ?? 'Failed to create order'),
        );
      }

      return Success(_mapper.mapToEntity(response.data));
    } catch (error) {
      return Failure(ApiError(error.toString()));
    }
  }
}
