import 'package:home/model/github_search_result.dart';

abstract class GitHubSearchRepository {
  Future<GitHubSearchResult> searchUsers({
    required String username,
    int first = 10,
    String? after,
  });
}
