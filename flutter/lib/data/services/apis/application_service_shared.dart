import 'package:flutter_demo/data/services/apis/network_config.dart';
import 'package:flutter_demo/data/services/config/api_config.dart';
import 'package:flutter_demo/data/services/storage/token_storage_service.dart';
import 'package:flutter_demo/networking/graphql/graphql_client.dart';
import 'package:flutter_demo/networking/graphql/graphql_client_interface.dart';
import 'package:flutter_demo/networking/graphql/graphql_config.dart';
import 'package:flutter_demo/networking/restful/network_client.dart';
import 'package:flutter_demo/networking/restful/network_client_interface.dart';
import 'package:flutter_demo/networking/restful/network_config.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class NetworkServiceShared {
  final ITokenStorageService _tokenStorageService;

  NetworkServiceShared({required ITokenStorageService tokenStorageService})
    : _tokenStorageService = tokenStorageService;

  INetworkClient? _abpNetworkClient;
  IGraphqlClient? _abpGraphglClient;

  IGraphqlClient get abpGraphqlClient {
    if (_abpGraphglClient != null) return _abpGraphglClient!;
    _abpGraphglClient = GraphqlClient(
      GraphqlConfig(baseUrl: APIConfig.baseGraphQLApiUrl),
      getAccessToken: () => getOrRenewAccessToken(),
    );
    return _abpGraphglClient!;
  }

  INetworkClient get abpNetworkClient {
    if (_abpNetworkClient != null) return _abpNetworkClient!;
    final networkConfig = NetworkConfig(
      baseUrl: APIConfig.baseApiUrl,
      defaultConnectTimeout: ApiKeys.defaultConnectTimeout,
      defaultReceiveTimeout: ApiKeys.defaultReceiveTimeout,
      headers: {
        ApiKeys.contentTypeKey: ApiKeys.contentTypeValue,
        ApiKeys.authorizationKey: '${ApiKeys.previTokenStype} token',
      },
      unAuthorizationCodes: ApiKeys.unAuthorizationCodes,
      shaFingerprints: [dotenv.env['FINGER_PRINT_SHA256'] ?? ''],
      publicKeys: [dotenv.env['PUBLIC_KEY'] ?? ''],
      isAllowSelfSigning: "true" == dotenv.env['SELF_SIGNING'],
      pemCerts: Config.getCerts,
    );
    _abpNetworkClient = NetworkClient(
      networkConfig,
      renewTokenCallBack: () => getOrRenewAccessToken(),
    );
    return _abpNetworkClient!;
  }

  Future<String> getOrRenewAccessToken() async {
    final token = await _tokenStorageService.getToken();
    return token ?? '';
  }
}
