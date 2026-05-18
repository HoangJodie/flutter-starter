import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/networking/graphql/graphql_client.dart';
import 'package:flutter_demo/networking/graphql/graphql_config.dart';
import 'package:flutter_demo/presentation/extensions/exception_message_extension.dart';
import 'package:flutter_demo/presentation/utilities/app_constants.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql/client.dart';

void main() {
  GraphqlClient buildClient(Link link) {
    final client = GraphqlClient(
      GraphqlConfig(baseUrl: 'https://example.com/graphql'),
      getAccessToken: () => 'token',
    );
    client.link = link;
    return client;
  }

  group('GraphqlClient', () {
    test('initializes link and client with access token callback', () {
      final client = GraphqlClient(
        GraphqlConfig(baseUrl: 'https://example.com/graphql'),
        getAccessToken: () => 'token',
      );

      expect(client.link, isA<Link>());
      expect(client.client, isA<GraphQLClient>());
    });

    test('get returns Success when query has data', () async {
      final client = buildClient(
        Link.function((request, [forward]) {
          return Stream.value(
            Response(
              response: const {},
              data: const {'__typename': 'Query', 'viewer': 'me'},
              context: Context(),
            ),
          );
        }),
      );

      final result = await client.get(
        'query Viewer { viewer }',
        const {'id': 1},
      );

      expect(result, isA<Success>());
      expect((result as Success).value, {'__typename': 'Query', 'viewer': 'me'});
    });

    test('get returns Failure when query has exception', () async {
      final client = buildClient(
        Link.function((request, [forward]) {
          return Stream.value(
            Response(
              response: const {},
              data: const {'partial': true},
              errors: const [
                GraphQLError(message: 'Something failed'),
              ],
              context: Context(),
            ),
          );
        }),
      );

      final result = await client.get('query Viewer { viewer }', const {});

      expect(result, isA<Failure>());
      expect((result as Failure).data, isNull);
    });

    test('get throws SessionExpiredException for invalid auth time response', () {
      final client = buildClient(
        Link.function((request, [forward]) {
          return Stream.error(
            ServerException(
              parsedResponse: Response(
                response: const {
                  'ResponseCode': AppConstants.kCode401,
                  'ErrorMessage': AppConstants.kMsgInvalidAuthTime,
                },
                context: Context(),
              ),
            ),
          );
        }),
      );

      expect(
        () => client.get('query Viewer { viewer }', const {}),
        throwsA(isA<SessionExpiredException>()),
      );
    });
  });
}
