class ProductResponse {
  final bool status;
  final List<Product> data;
  final String? errorMessage;

  ProductResponse({
    required this.status,
    required this.data,
    this.errorMessage,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as bool? ?? false;
    final dataList =
        (json['data'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];
    final error = json['error'] as Map<String, dynamic>?;

    return ProductResponse(
      status: status,
      data: dataList.map((item) => Product.fromJson(item)).toList(),
      errorMessage:
          error != null ? error.toString() : json['message'] as String?,
    );
  }
}

class Product {
  final int id;
  final String name;
  final String description;
  final String image;
  final double price;
  final String priceUnit;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.image,
    required this.price,
    required this.priceUnit,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      image: json['image'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      priceUnit: json['priceUnit'] as String? ?? 'dollar',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image': image,
      'price': price,
      'priceUnit': priceUnit,
    };
  }
}
