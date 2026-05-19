import 'package:flutter_demo/data/services/config/api_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('APIConfig', () {
    test('builds product endpoints', () {
      expect(APIConfig.getProducts, '/product/');
      expect(APIConfig.getProductById(12), '/product/12');
      expect(APIConfig.getProductReviews(12), '/product/12/review');
    });

    test('exposes order endpoints', () {
      expect(APIConfig.getPaymentMethods, '/order/payment-methods');
      expect(APIConfig.createOrder, '/order/');
    });

    test('builds document download endpoints', () {
      expect(
        APIConfig.downloadFile('invoice.pdf'),
        '/portal/api/Asset/DownloadFileByFileName?fileName=invoice.pdf',
      );
      expect(
        APIConfig.downloadFileFromCMS('doc-1'),
        '/cms/api/Asset/DownloadFileByDocId?documentId=doc-1',
      );
      expect(
        APIConfig.downloadMyDocument('doc-2'),
        '/personal/api/Asset/download-mydocument?documentId=doc-2',
      );
    });
  });
}
