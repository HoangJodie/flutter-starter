import 'package:equatable/equatable.dart';

class ProductEntity extends Equatable {
  final int id;
  final String name;
  final String description;
  final String image;
  final double price;
  final String priceUnit;

  const ProductEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.image,
    required this.price,
    required this.priceUnit,
  });

  @override
  List<Object> get props => [id, name, description, image, price, priceUnit];
}
