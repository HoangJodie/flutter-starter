import 'package:flutter_demo/data/services/apis/application_service_shared.dart';
import 'package:flutter_demo/networking/graphql/graphql_client.dart';
import 'package:flutter_demo/networking/restful/network_client.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/mock_providers.dart';

void main() {
  group('NetworkServiceShared', () {
    test('returns cached restful and graphql clients', () {
      dotenv.testLoad(fileInput: '');
      final service = NetworkServiceShared(
        tokenStorageService: MockTokenStorageService(),
      );

      final networkClient = service.abpNetworkClient;
      final sameNetworkClient = service.abpNetworkClient;
      final graphqlClient = service.abpGraphqlClient;
      final sameGraphqlClient = service.abpGraphqlClient;

      expect(networkClient, isA<NetworkClient>());
      expect(sameNetworkClient, same(networkClient));
      expect(graphqlClient, isA<GraphqlClient>());
      expect(sameGraphqlClient, same(graphqlClient));
    });
  });
}
