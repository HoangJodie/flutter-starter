import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/domain/entities/orders/order_entity.dart';
import 'package:flutter_demo/domain/usecases/order_usecase.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_event.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_filter.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_state.dart';
import 'package:injectable/injectable.dart';

@injectable
class OrderHistoryBloc extends Bloc<OrderHistoryEvent, OrderHistoryState> {
  final IOrderUseCase orderUseCase;

  OrderHistoryBloc({required this.orderUseCase})
    : super(const OrderHistoryInitialState()) {
    on<FetchOrderHistoryEvent>(_onFetchOrderHistoryEvent);
    on<RefreshOrderHistoryEvent>(_onRefreshOrderHistoryEvent);
    on<ChangeOrderHistoryFilterEvent>(_onChangeOrderHistoryFilterEvent);
  }

  Future<void> _onFetchOrderHistoryEvent(
    FetchOrderHistoryEvent event,
    Emitter<OrderHistoryState> emit,
  ) async {
    emit(const OrderHistoryLoadingState());
    await _fetchOrders(emit);
  }

  Future<void> _onRefreshOrderHistoryEvent(
    RefreshOrderHistoryEvent event,
    Emitter<OrderHistoryState> emit,
  ) async {
    await _fetchOrders(emit);
  }

  void _onChangeOrderHistoryFilterEvent(
    ChangeOrderHistoryFilterEvent event,
    Emitter<OrderHistoryState> emit,
  ) {
    final currentState = state;
    if (currentState is OrderHistoryLoadedState) {
      emit(currentState.copyWith(selectedFilter: event.filter));
    }
  }

  Future<void> _fetchOrders(Emitter<OrderHistoryState> emit) async {
    final Result<List<OrderEntity>, ApiError> result =
        await orderUseCase.getOrders();

    if (result is Success<List<OrderEntity>, ApiError>) {
      final currentState = state;
      emit(
        OrderHistoryLoadedState(
          orders: result.value,
          selectedFilter:
              currentState is OrderHistoryLoadedState
                  ? currentState.selectedFilter
                  : OrderHistoryFilter.all,
        ),
      );
    } else if (result is Failure<List<OrderEntity>, ApiError>) {
      emit(OrderHistoryFailureState(result.exception.errorCode));
    }
  }
}
