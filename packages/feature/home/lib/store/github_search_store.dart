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
      case LoadMoreUsersAction():
        _loadMoreUsers();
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

    state = state.copyWith(
      isLoading: true,
      error: null,
      currentQuery: action.username,
    );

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

  void _loadMoreUsers() async {
    final currentResult = state.searchResult;
    final query = state.currentQuery;

    // Don't load if already loading, no more pages, or no current search
    if (state.isLoadingMore ||
        currentResult == null ||
        !currentResult.hasNextPage ||
        query == null) {
      return;
    }

    state = state.copyWith(isLoadingMore: true);

    try {
      final repository = await ref.watch(gitHubSearchRepositoryProvider.future);
      final result = await repository.searchUsers(
        username: query,
        first: 20,
        after: currentResult.endCursor,
      );

      // Merge the new users with existing ones
      final mergedResult = currentResult.copyWith(
        users: [...currentResult.users, ...result.users],
        hasNextPage: result.hasNextPage,
        endCursor: result.endCursor,
      );

      state = state.copyWith(
        searchResult: mergedResult,
        isLoadingMore: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingMore: false,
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
    @Default(false) bool isLoadingMore,
    @Default(null) String? currentQuery,
    @Default(null) String? error,
  }) = _GitHubSearchState;

  const GitHubSearchState._();

  bool get isInitial => searchResult == null && !isLoading && error == null;
  bool get hasResults => searchResult != null && searchResult!.users.isNotEmpty;
  bool get isEmpty => searchResult != null && searchResult!.users.isEmpty;
  bool get canLoadMore =>
      searchResult != null && searchResult!.hasNextPage && !isLoadingMore;
}
