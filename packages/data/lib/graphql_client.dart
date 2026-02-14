import 'package:core/env/env.dart';
import 'package:data/models/user_agent.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'links/accept_language_link.dart';
import 'links/error_link.dart';
import 'links/user_agent_link.dart';

part 'graphql_client.g.dart';

/// GraphQL client provider
@riverpod
Future<GraphQLClient> graphqlClient(Ref ref) async {
  // Get base URL and token from environment settings
  final env = await ref.watch(environmentSettingsProvider.future);

  // Create HTTP link with Authorization header
  final httpLink = HttpLink(
    env.githubBaseUrl,
    defaultHeaders: {
      'Authorization': 'Bearer ${env.githubToken}',
    },
  );

  // Get user agent
  final userAgent = await ref.watch(userAgentProvider.future);

  // Get error link from provider
  final errorLink = ref.watch(errorLinkProvider);

  // Create user agent link
  final userAgentLink = UserAgentLink(userAgent);

  // Create accept language link with Riverpod ref
  final acceptLanguageLink = AcceptLanguageLink(ref);

  // Chain links: ErrorLink -> UserAgentLink -> AcceptLanguageLink -> HttpLink
  // Order matters: headers added by earlier links are preserved by later ones
  final link = Link.from([
    errorLink,
    userAgentLink,
    acceptLanguageLink,
    httpLink,
  ]);

  return GraphQLClient(cache: GraphQLCache(), link: link);
}
