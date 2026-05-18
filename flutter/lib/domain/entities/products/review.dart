import 'package:equatable/equatable.dart';

class ReviewEntity extends Equatable {
  final int id;
  final int productId;
  final int userId;
  final int rating;
  final String message;

  const ReviewEntity({
    required this.id,
    required this.productId,
    required this.userId,
    required this.rating,
    required this.message,
  });

  @override
  List<Object> get props => [id, productId, userId, rating, message];
}
