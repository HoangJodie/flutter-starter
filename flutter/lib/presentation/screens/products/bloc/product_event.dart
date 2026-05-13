import 'package:flutter/material.dart';

@immutable
abstract class ProductEvent {}

class FetchProductsEvent extends ProductEvent {
  final String? name;
  final String? priceUnit;

  FetchProductsEvent({
    this.name,
    this.priceUnit,
  });
}
