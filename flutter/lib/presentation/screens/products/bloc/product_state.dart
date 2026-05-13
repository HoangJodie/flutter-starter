import 'package:flutter/material.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';

@immutable
abstract class ProductState {}

class ProductInitialState extends ProductState {}

class ProductLoadingState extends ProductState {}

class ProductSuccessState extends ProductState {
  final List<ProductEntity> products;

  ProductSuccessState({required this.products});
}

class ProductFailureState extends ProductState {
  final String errorMessage;

  ProductFailureState({required this.errorMessage});
}
