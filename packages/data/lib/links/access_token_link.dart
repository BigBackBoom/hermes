import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../storage/access_token_storage.dart';

part 'access_token_link.g.dart';

/// Link that adds access token to all GraphQL requests
///
/// The token is retrieved from the access token provider.
/// If the token is null or empty, no Authorization header is added.
class AccessTokenLink extends Link {
  /// Riverpod ref for reading providers
  final Ref ref;

  AccessTokenLink(this.ref);

  @override
  Stream<Response> request(Request request, [NextLink? forward]) async* {
    final token = await ref.read(accessTokenProvider.future);

    Request updatedRequest = request;

    if (token != null && token.isNotEmpty) {
      updatedRequest = request.updateContextEntry<HttpLinkHeaders>(
        (headers) => HttpLinkHeaders(
          headers: {
            ...headers?.headers ?? {},
            'Authorization': 'Bearer $token',
          },
        ),
      );
    }

    yield* forward!(updatedRequest);
  }
}

/// Provider that fetches the access token from storage
@riverpod
Future<String?> accessToken(Ref ref) async {
  return await ref.watch(accessTokenStorageProvider.future);
}
