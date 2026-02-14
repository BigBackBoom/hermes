import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:home/model/github_repository.dart';

part 'github_user.freezed.dart';
part 'github_user.g.dart';

@freezed
abstract class GitHubUser with _$GitHubUser {
  const factory GitHubUser({
    required String id,
    required String login,
    String? name,
    String? email,
    required String avatarUrl,
    String? bio,
    String? company,
    String? location,
    String? websiteUrl,
    String? twitterUsername,
    required int followersCount,
    required int followingCount,
    required int repositoriesCount,
    @Default([]) List<GitHubRepository> topRepositories,
  }) = _GitHubUser;

  factory GitHubUser.fromJson(Map<String, dynamic> json) =>
      _$GitHubUserFromJson(json);
}

extension GitHubUserExtension on GitHubUser {
  static GitHubUser fromGraphQL(Map<String, dynamic> data) {
    return GitHubUser(
      id: (data['id'] as String?) ?? '',
      login: (data['login'] as String?) ?? '',
      name: data['name'] as String?,
      email: data['email'] as String?,
      avatarUrl: (data['avatarUrl'] as String?) ?? '',
      bio: data['bio'] as String?,
      company: data['company'] as String?,
      location: data['location'] as String?,
      websiteUrl: data['websiteUrl'] as String?,
      twitterUsername: data['twitterUsername'] as String?,
      followersCount: (data['followers']?['totalCount'] as int?) ?? 0,
      followingCount: (data['following']?['totalCount'] as int?) ?? 0,
      repositoriesCount: (data['repositories']?['totalCount'] as int?) ?? 0,
      topRepositories: (data['repositories']?['nodes'] as List?)
              ?.map((repo) => GitHubRepositoryExtension.fromGraphQL(repo))
              .toList() ??
          [],
    );
  }
}
