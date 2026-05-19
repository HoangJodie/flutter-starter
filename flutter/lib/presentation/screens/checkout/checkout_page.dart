import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_demo/di/injector.dart';
import 'package:flutter_demo/domain/entities/orders/order_item_entity.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';
import 'package:flutter_demo/presentation/screens/checkout/bloc/checkout_bloc.dart';
import 'package:flutter_demo/presentation/screens/checkout/bloc/checkout_event.dart';
import 'package:flutter_demo/presentation/screens/checkout/bloc/checkout_state.dart';
import 'package:flutter_demo/presentation/screens/widgets/checkout/checkout_order_summary_card.dart';
import 'package:flutter_demo/presentation/screens/widgets/checkout/checkout_payment_method_card.dart';
import 'package:flutter_demo/presentation/screens/widgets/checkout/checkout_section_header.dart';
import 'package:flutter_demo/presentation/screens/widgets/checkout/checkout_shipping_address_card.dart';
import 'package:flutter_demo/presentation/screens/widgets/checkout/checkout_total_bar.dart';
import 'package:flutter_demo/presentation/screens/widgets/common/page_header.dart';

class CheckoutPageArguments {
  final ProductEntity product;
  final int quantity;
  final String shippingAddress;

  const CheckoutPageArguments({
    required this.product,
    this.quantity = 1,
    this.shippingAddress = '36 Ly Tu Trong, Da Nang',
  });
}

class CheckoutPage extends StatefulWidget {
  final CheckoutPageArguments arguments;
  final CheckoutBloc? checkoutBloc;

  const CheckoutPage({super.key, required this.arguments, this.checkoutBloc});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  late final CheckoutBloc _checkoutBloc;
  late final bool _ownsCheckoutBloc;

  ProductEntity get _product => widget.arguments.product;
  int get _quantity => widget.arguments.quantity;

  @override
  void initState() {
    super.initState();
    _ownsCheckoutBloc = widget.checkoutBloc == null;
    _checkoutBloc = widget.checkoutBloc ?? injector<CheckoutBloc>();
    _checkoutBloc.add(_buildLoadEvent(widget.arguments.shippingAddress));
  }

  @override
  void dispose() {
    if (_ownsCheckoutBloc) {
      _checkoutBloc.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _checkoutBloc,
      child: Scaffold(
        backgroundColor: AppColors.lightGrey,
        appBar: PageHeader(
          title: 'Checkout',
          onBack: () => Navigator.of(context).maybePop(),
        ),
        body: BlocConsumer<CheckoutBloc, CheckoutState>(
          listener: _onCheckoutStateChanged,
          builder: (context, state) {
            if (state is CheckoutLoadingState ||
                state is CheckoutInitialState) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.cyan),
              );
            }

            if (state is CheckoutReadyState) {
              return _CheckoutReadyView(
                product: _product,
                quantity: _quantity,
                state: state,
                onAddressEdit: () => _editShippingAddress(state),
                onPaymentMethodSelected:
                    (method) =>
                        _checkoutBloc.add(SelectPaymentMethodEvent(method)),
                onConfirm: () => _checkoutBloc.add(const SubmitOrderEvent()),
              );
            }

            if (state is CheckoutFailureState) {
              return _CheckoutFailureView(
                message: state.errorMessage,
                onRetry:
                    () => _checkoutBloc.add(
                      _buildLoadEvent(widget.arguments.shippingAddress),
                    ),
              );
            }

            if (state is CheckoutSuccessState) {
              return _CheckoutSuccessView(orderId: state.order.id);
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  LoadCheckoutEvent _buildLoadEvent(String shippingAddress) {
    return LoadCheckoutEvent(
      items: [
        OrderItemEntity(
          productId: _product.id,
          quantity: _quantity,
          price: _product.price,
        ),
      ],
      shippingAddress: shippingAddress,
    );
  }

  void _onCheckoutStateChanged(BuildContext context, CheckoutState state) {
    if (state is CheckoutFailureState) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.errorMessage)));
    }

    if (state is CheckoutSuccessState) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order #${state.order.id} created')),
      );
    }
  }

  Future<void> _editShippingAddress(CheckoutReadyState state) async {
    final address = await showDialog<String>(
      context: context,
      builder:
          (context) =>
              _ShippingAddressDialog(initialAddress: state.shippingAddress),
    );

    if (address != null) {
      _checkoutBloc.add(UpdateShippingAddressEvent(address));
    }
  }
}

class _ShippingAddressDialog extends StatefulWidget {
  final String initialAddress;

  const _ShippingAddressDialog({required this.initialAddress});

  @override
  State<_ShippingAddressDialog> createState() => _ShippingAddressDialogState();
}

class _ShippingAddressDialogState extends State<_ShippingAddressDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialAddress);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Shipping Address'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: 3,
        decoration: const InputDecoration(
          hintText: 'Enter shipping address',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _CheckoutReadyView extends StatelessWidget {
  final ProductEntity product;
  final int quantity;
  final CheckoutReadyState state;
  final VoidCallback onAddressEdit;
  final ValueChanged<String> onPaymentMethodSelected;
  final VoidCallback onConfirm;

  const _CheckoutReadyView({
    required this.product,
    required this.quantity,
    required this.state,
    required this.onAddressEdit,
    required this.onPaymentMethodSelected,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 190),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CheckoutSectionHeader(title: 'Order Summary'),
                const SizedBox(height: 12),
                CheckoutOrderSummaryCard(product: product, quantity: quantity),
                const SizedBox(height: 22),
                CheckoutSectionHeader(
                  title: 'Shipping Address',
                  actionText: 'Edit',
                  onActionTap: onAddressEdit,
                ),
                const SizedBox(height: 12),
                CheckoutShippingAddressCard(
                  title: 'Home',
                  address: state.shippingAddress,
                ),
                const SizedBox(height: 22),
                const CheckoutSectionHeader(title: 'Payment Method'),
                const SizedBox(height: 12),
                ...state.paymentMethods.map(
                  (method) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CheckoutPaymentMethodCard(
                      paymentMethod: method,
                      selected: state.selectedPaymentMethod == method,
                      onTap: () => onPaymentMethodSelected(method),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: CheckoutTotalBar(
            totalAmount: state.totalAmount,
            isSubmitting: state.isSubmitting,
            onConfirm: onConfirm,
          ),
        ),
      ],
    );
  }
}

class _CheckoutFailureView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _CheckoutFailureView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56, color: AppColors.red),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textColor),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.cyan),
              child: const Text(
                'Retry',
                style: TextStyle(color: AppColors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckoutSuccessView extends StatelessWidget {
  final int orderId;

  const _CheckoutSuccessView({required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, size: 64, color: AppColors.cyan),
            const SizedBox(height: 12),
            Text(
              'Order #$orderId created',
              style: const TextStyle(
                color: AppColors.textColor,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
