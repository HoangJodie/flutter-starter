import 'package:flutter_demo/data/data_sources/order_datasource.dart';
import 'package:flutter_demo/di/injector.config.dart';
import 'package:flutter_demo/domain/mapper/orders/order_mapper.dart';
import 'package:flutter_demo/domain/repositories/order_repository_interface.dart';
import 'package:flutter_demo/domain/usecases/order_usecase.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('injector config', () {
    test('registers order history dependencies', () {
      final getIt = GetIt.asNewInstance();

      getIt.init();

      expect(getIt.isRegistered<IOrderDataSource>(), isTrue);
      expect(getIt.isRegistered<IOrderRepository>(), isTrue);
      expect(getIt.isRegistered<IOrderUseCase>(), isTrue);
      expect(getIt.isRegistered<OrderMapper>(), isTrue);
      expect(getIt.isRegistered<OrderHistoryBloc>(), isTrue);
      expect(getIt<OrderHistoryBloc>(), isA<OrderHistoryBloc>());
    });
  });
}
