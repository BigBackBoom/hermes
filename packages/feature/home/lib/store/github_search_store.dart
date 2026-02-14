import 'package:core/flux/event_action.dart';
import 'package:core/flux/event_store.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:home/action/github_search_action.dart';
import 'package:home/model/github_search_result.dart';
import 'package:home/repository/github_search_repository_impl.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

part 'github_search_store.freezed.dart';

final gitHubSearchStoreProvider =
    NotifierProvider<GitHubSearchStore, GitHubSearchState>(
  GitHubSearchStore.new,
);

class GitHubSearchStore extends EventStore<GitHubSearchState> {
  GitHubSearchStore() : super(const GitHubSearchState());

  @override
  void onAction(EventAction action) {
    switch (action) {
      case SearchUsersAction():
        _searchUsers(action);
        break;
      case ClearSearchAction():
        state = const GitHubSearchState();
        break;
    }
  }

  void _searchUsers(SearchUsersAction action) async {
    if (action.username.trim().isEmpty) {
      state = const GitHubSearchState();
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final repository = await ref.watch(gitHubSearchRepositoryProvider.future);
      final result = await repository.searchUsers(
        username: action.username,
        first: 20,
      );

      state = state.copyWith(
        searchResult: result,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }
}

@freezed
abstract class GitHubSearchState with _$GitHubSearchState {
  const factory GitHubSearchState({
    @Default(null) GitHubSearchResult? searchResult,
    @Default(false) bool isLoading,
    @Default(null) String? error,
  }) = _GitHubSearchState;

  const GitHubSearchState._();

  bool get isInitial => searchResult == null && !isLoading && error == null;
  bool get hasResults => searchResult != null && searchResult!.users.isNotEmpty;
  bool get isEmpty => searchResult != null && searchResult!.users.isEmpty;
}
