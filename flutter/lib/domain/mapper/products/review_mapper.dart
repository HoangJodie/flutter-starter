import 'package:flutter_demo/data/services/models/review_response.dart';
import 'package:flutter_demo/domain/entities/products/review.dart';
import 'package:injectable/injectable.dart';

@injectable
class ReviewMapper {
  ReviewEntity mapToEntity(Review data) {
    return ReviewEntity(
      id: data.id,
      productId: data.productId,
      userId: data.userId,
      rating: data.rating,
      message: data.message,
    );
  }
}
