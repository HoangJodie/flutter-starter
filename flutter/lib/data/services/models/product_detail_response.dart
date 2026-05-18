import 'package:flutter_demo/data/services/models/product_response.dart';

class ProductDetailResponse {
  final bool status;
  final Product data;
  final String? errorMessage;

  ProductDetailResponse({
    required this.status,
    required this.data,
    this.errorMessage,
  });

  factory ProductDetailResponse.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as bool? ?? false;
    final dataJson =
        json['data'] as Map<String, dynamic>? ?? <String, dynamic>{};
    final error = json['error'] as Map<String, dynamic>?;

    return ProductDetailResponse(
      status: status,
      data: Product.fromJson(dataJson),
      errorMessage:
          error != null ? error.toString() : json['message'] as String?,
    );
  }
}
