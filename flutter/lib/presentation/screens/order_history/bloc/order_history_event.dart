import 'package:equatable/equatable.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_filter.dart';

abstract class OrderHistoryEvent extends Equatable {
  const OrderHistoryEvent();

  @override
  List<Object?> get props => [];
}

class FetchOrderHistoryEvent extends OrderHistoryEvent {
  const FetchOrderHistoryEvent();
}

class RefreshOrderHistoryEvent extends OrderHistoryEvent {
  const RefreshOrderHistoryEvent();
}

class ChangeOrderHistoryFilterEvent extends OrderHistoryEvent {
  final OrderHistoryFilter filter;

  const ChangeOrderHistoryFilterEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}
