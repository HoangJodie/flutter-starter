import 'package:flutter_demo/data/services/apis/application_service_shared.dart';
import 'package:flutter_demo/data/services/config/api_config.dart';
import 'package:flutter_demo/data/services/models/product_response.dart';

abstract class IProductDataSource {
  Future<ProductResponse> getProducts({
    String? name,
    String? priceUnit,
  });
}

class ProductDataSource implements IProductDataSource {
  final NetworkServiceShared _networkServiceShared;

  ProductDataSource({NetworkServiceShared? networkServiceShared})
    : _networkServiceShared = networkServiceShared ?? NetworkServiceShared();

  @override
  Future<ProductResponse> getProducts({
    String? name,
    String? priceUnit,
  }) async {
    final params = <String, dynamic>{};
    if (name != null && name.isNotEmpty) {
      params['name'] = name;
    }
    if (priceUnit != null && priceUnit.isNotEmpty) {
      params['priceUnit'] = priceUnit;
    }

    final response = await _networkServiceShared.abpNetworkClient.get(
      APIConfig.getProducts,
      queryParameters: params,
    );

    if (response is Map<String, dynamic>) {
      return ProductResponse.fromJson(response);
    }

    return ProductResponse.fromJson(Map<String, dynamic>.from(response as Map));
  }
}
