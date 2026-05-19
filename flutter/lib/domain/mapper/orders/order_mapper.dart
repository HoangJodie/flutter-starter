import 'package:flutter_demo/data/services/models/order_response.dart';
import 'package:flutter_demo/domain/entities/orders/order_entity.dart';
import 'package:flutter_demo/domain/entities/orders/order_item_entity.dart';
import 'package:flutter_demo/domain/mapper/base_remote_data_mapper.dart';
import 'package:injectable/injectable.dart' hide Order;

@injectable
class OrderMapper extends BaseRemoteDataMapper<Order, OrderEntity> {
  @override
  OrderEntity mapToEntity(Order? data) {
    return OrderEntity(
      id: data?.id ?? 0,
      userId: data?.userId ?? 0,
      items:
          data?.items
              .map(
                (item) => OrderItemEntity(
                  productId: item.productId,
                  quantity: item.quantity,
                  price: item.price,
                ),
              )
              .toList() ??
          [],
      totalAmount: data?.totalAmount ?? 0,
      shippingAddress: data?.shippingAddress ?? '',
      paymentMethod: data?.paymentMethod ?? '',
      status: data?.status ?? '',
    );
  }
}
