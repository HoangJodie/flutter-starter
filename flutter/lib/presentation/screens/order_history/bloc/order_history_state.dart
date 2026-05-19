import 'package:equatable/equatable.dart';
import 'package:flutter_demo/domain/entities/orders/order_entity.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_filter.dart';

abstract class OrderHistoryState extends Equatable {
  const OrderHistoryState();

  @override
  List<Object?> get props => [];
}

class OrderHistoryInitialState extends OrderHistoryState {
  const OrderHistoryInitialState();
}

class OrderHistoryLoadingState extends OrderHistoryState {
  const OrderHistoryLoadingState();
}

class OrderHistoryLoadedState extends OrderHistoryState {
  final List<OrderEntity> orders;
  final OrderHistoryFilter selectedFilter;

  const OrderHistoryLoadedState({
    required this.orders,
    this.selectedFilter = OrderHistoryFilter.all,
  });

  List<OrderEntity> get filteredOrders {
    return orders.where((order) {
      final status = order.status.toLowerCase();
      switch (selectedFilter) {
        case OrderHistoryFilter.all:
          return true;
        case OrderHistoryFilter.ongoing:
          return ['pending', 'processing', 'shipped'].contains(status);
        case OrderHistoryFilter.completed:
          return ['completed', 'delivered'].contains(status);
        case OrderHistoryFilter.cancelled:
          return ['cancelled', 'canceled'].contains(status);
      }
    }).toList();
  }

  OrderHistoryLoadedState copyWith({
    List<OrderEntity>? orders,
    OrderHistoryFilter? selectedFilter,
  }) {
    return OrderHistoryLoadedState(
      orders: orders ?? this.orders,
      selectedFilter: selectedFilter ?? this.selectedFilter,
    );
  }

  @override
  List<Object?> get props => [orders, selectedFilter];
}

class OrderHistoryFailureState extends OrderHistoryState {
  final String errorMessage;

  const OrderHistoryFailureState(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}
