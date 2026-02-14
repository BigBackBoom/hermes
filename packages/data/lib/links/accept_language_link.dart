import 'dart:ui';

import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'accept_language_link.g.dart';

/// Link that adds Accept-Language header to all GraphQL requests
///
/// The language is retrieved from the locale provider.
class AcceptLanguageLink extends Link {
  /// Riverpod ref for reading providers
  final Ref ref;

  AcceptLanguageLink(this.ref);

  @override
  Stream<Response> request(Request request, [NextLink? forward]) {
    final language = ref.read(localeProvider);

    final updatedRequest = request.updateContextEntry<HttpLinkHeaders>(
      (headers) => HttpLinkHeaders(
        headers: {...headers?.headers ?? {}, 'Accept-Language': language},
      ),
    );

    return forward!(updatedRequest);
  }
}

/// Provider for the current device locale
@riverpod
String locale(Ref ref) {
  final locale = PlatformDispatcher.instance.locale;
  return locale.languageCode;
}
