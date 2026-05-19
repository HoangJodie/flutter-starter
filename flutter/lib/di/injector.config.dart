import 'package:flutter_demo/data/data_sources/login_data_source.dart';
import 'package:flutter_demo/data/data_sources/order_datasource.dart';
import 'package:flutter_demo/data/data_sources/product_datasource.dart';
import 'package:flutter_demo/data/data_sources/profile_data_source.dart';
import 'package:flutter_demo/data/data_sources/profile_local_data_source.dart';
import 'package:flutter_demo/data/repositories/login_repository.dart';
import 'package:flutter_demo/data/repositories/order_repository.dart';
import 'package:flutter_demo/data/repositories/product_repository.dart';
import 'package:flutter_demo/data/repositories/profile_repository.dart';
import 'package:flutter_demo/data/services/apis/application_service_shared.dart';
import 'package:flutter_demo/data/services/storage/token_storage_service.dart';
import 'package:flutter_demo/domain/mapper/login/login_data_mapper.dart';
import 'package:flutter_demo/domain/mapper/orders/order_mapper.dart';
import 'package:flutter_demo/domain/mapper/products/product_mapper.dart';
import 'package:flutter_demo/domain/mapper/products/review_mapper.dart';
import 'package:flutter_demo/domain/mapper/profile/profile_mapper.dart';
import 'package:flutter_demo/domain/repositories/login_repository_interface.dart';
import 'package:flutter_demo/domain/repositories/order_repository_interface.dart';
import 'package:flutter_demo/domain/repositories/product_repository_interface.dart';
import 'package:flutter_demo/domain/repositories/profile_repository_interface.dart';
import 'package:flutter_demo/domain/usecases/login_usecase.dart';
import 'package:flutter_demo/domain/usecases/order_usecase.dart';
import 'package:flutter_demo/domain/usecases/product_usecase.dart';
import 'package:flutter_demo/domain/usecases/profile_usecase.dart';
import 'package:flutter_demo/presentation/screens/auth/bloc/login_bloc.dart';
import 'package:flutter_demo/presentation/screens/checkout/bloc/checkout_bloc.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_bloc.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_bloc.dart';
import 'package:flutter_demo/presentation/screens/profile/bloc/profile_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

extension GetItInjectableX on GetIt {
  GetIt init({
    String? environment,
    EnvironmentFilter? environmentFilter,
  }) {
    registerLazySingleton<ITokenStorageService>(() => TokenStorageService());
    registerLazySingleton(
      () => NetworkServiceShared(tokenStorageService: this()),
    );

    registerFactory(() => LoginDataMapper());
    registerFactory(() => OrderMapper());
    registerFactory(() => ProductMapper());
    registerFactory(() => ReviewMapper());
    registerFactory(() => ProfileMapper());

    registerLazySingleton<ILoginDataSource>(
      () => LoginDataSource(networkServiceShared: this()),
    );
    registerLazySingleton<IOrderDataSource>(
      () => OrderDataSource(networkServiceShared: this()),
    );
    registerLazySingleton<IProductDataSource>(
      () => ProductDataSource(networkServiceShared: this()),
    );
    registerLazySingleton<IProfileDataSource>(
      () => ProfileDataSource(networkServiceShared: this()),
    );
    registerLazySingleton<IProfileLocalDataSource>(
      () => ProfileLocalDataSource(),
    );

    registerLazySingleton<ILoginRepository>(
      () => LoginRepository(
        loginDataSource: this(),
        tokenStorageService: this(),
        mapper: this(),
      ),
    );
    registerLazySingleton<IOrderRepository>(
      () => OrderRepository(orderDataSource: this(), mapper: this()),
    );
    registerLazySingleton<IProductRepository>(
      () => ProductRepository(
        productDataSource: this(),
        mapper: this(),
        reviewMapper: this(),
      ),
    );
    registerLazySingleton<IProfileRepository>(
      () => ProfileRepository(
        profileDataSource: this(),
        profileLocalDataSource: this(),
        mapper: this(),
      ),
    );

    registerFactory<ILoginUseCase>(() => LoginUseCase(this()));
    registerFactory<IOrderUseCase>(
      () => OrderUseCase(repository: this()),
    );
    registerFactory<IProductUseCase>(
      () => ProductUseCase(repository: this()),
    );
    registerFactory(() => ProfileUseCase(repository: this()));

    registerFactory(() => LoginBloc(loginUseCase: this()));
    registerFactory(() => CheckoutBloc(orderUseCase: this()));
    registerFactory(() => OrderHistoryBloc(orderUseCase: this()));
    registerFactory(() => ProductBloc(productUseCase: this()));
    registerFactory(() => ProfileBloc(profileUseCase: this()));

    return this;
  }
}
