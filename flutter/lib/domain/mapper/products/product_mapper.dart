import 'package:flutter_demo/data/services/models/product_response.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';

class ProductMapper {
  ProductEntity mapToEntity(Product data) {
    return ProductEntity(
      id: data.id,
      name: data.name,
      description: data.description,
      image: data.image,
      price: data.price,
      priceUnit: data.priceUnit,
    );
  }
}
