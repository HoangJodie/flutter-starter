class PaymentMethodsResponse {
  final bool status;
  final List<String> data;
  final String? errorMessage;

  const PaymentMethodsResponse({
    required this.status,
    required this.data,
    this.errorMessage,
  });

  factory PaymentMethodsResponse.fromJson(Map<String, dynamic> json) {
    final dataList = (json['data'] as List<dynamic>?) ?? [];
    final error = json['error'] as Map<String, dynamic>?;

    return PaymentMethodsResponse(
      status: json['status'] as bool? ?? false,
      data: dataList.map((item) => item.toString()).toList(),
      errorMessage:
          error != null ? error.toString() : json['message'] as String?,
    );
  }
}
