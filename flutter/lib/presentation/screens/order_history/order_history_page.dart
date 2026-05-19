import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_demo/di/injector.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_bloc.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_event.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_state.dart';
import 'package:flutter_demo/presentation/screens/widgets/common/page_header.dart';
import 'package:flutter_demo/presentation/screens/widgets/order_history/order_history_card.dart';
import 'package:flutter_demo/presentation/screens/widgets/order_history/order_history_empty_view.dart';
import 'package:flutter_demo/presentation/screens/widgets/order_history/order_history_filter_tabs.dart';

class OrderHistoryPage extends StatefulWidget {
  final OrderHistoryBloc? orderHistoryBloc;

  const OrderHistoryPage({super.key, this.orderHistoryBloc});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  late final OrderHistoryBloc _orderHistoryBloc;
  late final bool _ownsOrderHistoryBloc;

  @override
  void initState() {
    super.initState();
    _ownsOrderHistoryBloc = widget.orderHistoryBloc == null;
    _orderHistoryBloc =
        widget.orderHistoryBloc ??
        (injector<OrderHistoryBloc>()..add(const FetchOrderHistoryEvent()));
  }

  @override
  void dispose() {
    if (_ownsOrderHistoryBloc) {
      _orderHistoryBloc.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _orderHistoryBloc,
      child: Scaffold(
        backgroundColor: AppColors.lightGrey,
        appBar: PageHeader(
          title: 'Order History',
          onBack: () => Navigator.of(context).maybePop(),
          actions: [
            IconButton(
              icon: const Icon(Icons.search, color: AppColors.textColor),
              onPressed: () {},
            ),
          ],
        ),
        body: SafeArea(
          child: BlocConsumer<OrderHistoryBloc, OrderHistoryState>(
            listener: _onOrderHistoryStateChanged,
            builder: (context, state) {
              if (state is OrderHistoryLoadingState ||
                  state is OrderHistoryInitialState) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.cyan),
                );
              }

              if (state is OrderHistoryFailureState) {
                return _OrderHistoryFailureView(
                  message: state.errorMessage,
                  onRetry:
                      () => _orderHistoryBloc.add(
                        const FetchOrderHistoryEvent(),
                      ),
                );
              }

              if (state is OrderHistoryLoadedState) {
                return Column(
                  children: [
                    OrderHistoryFilterTabs(
                      selectedFilter: state.selectedFilter,
                      onFilterSelected:
                          (filter) => _orderHistoryBloc.add(
                            ChangeOrderHistoryFilterEvent(filter),
                          ),
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        color: AppColors.cyan,
                        onRefresh: () async {
                          _orderHistoryBloc.add(
                            const RefreshOrderHistoryEvent(),
                          );
                        },
                        child:
                            state.filteredOrders.isEmpty
                                ? ListView(
                                  children: const [
                                    SizedBox(height: 120),
                                    OrderHistoryEmptyView(
                                      title: 'No matching orders',
                                      message:
                                          'Orders matching this status will appear here.',
                                    ),
                                  ],
                                )
                                : ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    16,
                                    16,
                                    24,
                                  ),
                                  itemCount: state.filteredOrders.length,
                                  itemBuilder: (context, index) {
                                    return OrderHistoryCard(
                                      order: state.filteredOrders[index],
                                    );
                                  },
                                ),
                      ),
                    ),
                  ],
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  void _onOrderHistoryStateChanged(
    BuildContext context,
    OrderHistoryState state,
  ) {
    if (state is OrderHistoryFailureState) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.errorMessage)));
    }
  }
}

class _OrderHistoryFailureView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _OrderHistoryFailureView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppColors.red,
              size: 40,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textColor,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.cyan,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
