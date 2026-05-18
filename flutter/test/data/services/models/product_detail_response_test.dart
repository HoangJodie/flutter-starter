import 'package:flutter_demo/data/services/models/product_detail_response.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProductDetailResponse', () {
    test('fromJson parses product detail data', () {
      final json = <String, dynamic>{
        'status': true,
        'data': <String, dynamic>{
          'id': 1,
          'name': 'Watch',
          'description': 'Smart watch',
          'image': 'https://example.com/watch.png',
          'price': 99.99,
          'priceUnit': 'USD',
        },
        'message': null,
      };

      final response = ProductDetailResponse.fromJson(json);

      expect(response.status, isTrue);
      expect(response.data.id, 1);
      expect(response.data.name, 'Watch');
      expect(response.errorMessage, isNull);
    });

    test('fromJson uses defaults and error message when fields are missing', () {
      final json = <String, dynamic>{
        'status': false,
        'data': null,
        'error': <String, dynamic>{'message': 'Not found'},
      };

      final response = ProductDetailResponse.fromJson(json);

      expect(response.status, isFalse);
      expect(response.data.id, 0);
      expect(response.data.name, '');
      expect(response.errorMessage, '{message: Not found}');
    });
  });
}
