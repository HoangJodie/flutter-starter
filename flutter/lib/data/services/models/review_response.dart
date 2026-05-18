class ReviewResponse {
  final bool status;
  final List<Review> data;
  final String? errorMessage;

  ReviewResponse({required this.status, required this.data, this.errorMessage});

  factory ReviewResponse.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as bool? ?? false;
    final dataList =
        (json['data'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];
    final error = json['error'] as Map<String, dynamic>?;

    return ReviewResponse(
      status: status,
      data: dataList.map((item) => Review.fromJson(item)).toList(),
      errorMessage:
          error != null ? error.toString() : json['message'] as String?,
    );
  }
}

class Review {
  final int id;
  final int productId;
  final int userId;
  final int rating;
  final String message;

  Review({
    required this.id,
    required this.productId,
    required this.userId,
    required this.rating,
    required this.message,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as int? ?? 0,
      productId: json['productId'] as int? ?? 0,
      userId: json['userId'] as int? ?? 0,
      rating: json['rating'] as int? ?? 0,
      message: json['message'] as String? ?? '',
    );
  }
}
