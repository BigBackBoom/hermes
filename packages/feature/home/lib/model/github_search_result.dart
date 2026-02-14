import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:home/model/github_user.dart';

part 'github_search_result.freezed.dart';
part 'github_search_result.g.dart';

@freezed
abstract class GitHubSearchResult with _$GitHubSearchResult {
  const factory GitHubSearchResult({
    required int userCount,
    required List<GitHubUser> users,
    required bool hasNextPage,
    String? endCursor,
  }) = _GitHubSearchResult;

  factory GitHubSearchResult.fromJson(Map<String, dynamic> json) =>
      _$GitHubSearchResultFromJson(json);
}

extension GitHubSearchResultExtension on GitHubSearchResult {
  static GitHubSearchResult fromGraphQL(Map<String, dynamic> data) {
    final edges = (data['edges'] as List?) ?? [];
    final users = edges
        .map((edge) => edge['node'] as Map<String, dynamic>?)
        .whereType<Map<String, dynamic>>()
        .map((node) => GitHubUserExtension.fromGraphQL(node))
        .toList();

    final pageInfo = data['pageInfo'] as Map<String, dynamic>?;

    return GitHubSearchResult(
      userCount: (data['userCount'] as int?) ?? 0,
      users: users,
      hasNextPage: (pageInfo?['hasNextPage'] as bool?) ?? false,
      endCursor: pageInfo?['endCursor'] as String?,
    );
  }
}
