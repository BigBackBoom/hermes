import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_repository.freezed.dart';
part 'github_repository.g.dart';

@freezed
abstract class GitHubRepository with _$GitHubRepository {
  const factory GitHubRepository({
    required String id,
    required String name,
    String? description,
    required int stargazerCount,
    required int forkCount,
    required String url,
  }) = _GitHubRepository;

  factory GitHubRepository.fromJson(Map<String, dynamic> json) =>
      _$GitHubRepositoryFromJson(json);
}

extension GitHubRepositoryExtension on GitHubRepository {
  static GitHubRepository fromGraphQL(Map<String, dynamic> data) {
    return GitHubRepository(
      id: (data['id'] as String?) ?? '',
      name: (data['name'] as String?) ?? '',
      description: data['description'] as String?,
      stargazerCount: (data['stargazerCount'] as int?) ?? 0,
      forkCount: (data['forkCount'] as int?) ?? 0,
      url: (data['url'] as String?) ?? '',
    );
  }
}
