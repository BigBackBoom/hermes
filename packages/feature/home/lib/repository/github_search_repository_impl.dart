import 'package:data/graphql/search_github_user_query.dart';
import 'package:data/graphql_client.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:home/model/github_search_result.dart';
import 'package:home/repository/github_search_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'github_search_repository_impl.g.dart';

@riverpod
Future<GitHubSearchRepository> gitHubSearchRepository(Ref ref) async {
  final client = await ref.watch(graphqlClientProvider.future);
  return GitHubSearchRepositoryImpl(client);
}

class GitHubSearchRepositoryImpl implements GitHubSearchRepository {
  final GraphQLClient _client;

  GitHubSearchRepositoryImpl(this._client);

  @override
  Future<GitHubSearchResult> searchUsers({
    required String username,
    int first = 10,
    String? after,
  }) async {
    final result = await searchGitHubUser(
      client: _client,
      username: username,
      first: first,
    );

    if (result.hasException) {
      throw Exception(
          'Failed to search users: ${result.exception.toString()}');
    }

    final searchData = result.data?['search'] as Map<String, dynamic>?;
    if (searchData == null) {
      throw Exception('No search data returned');
    }

    return GitHubSearchResultExtension.fromGraphQL(searchData);
  }
}
