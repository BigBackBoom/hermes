import 'package:home/action/github_search_action_creator.dart';
import 'package:home/store/github_search_store.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'github_search_viewmodel.g.dart';

@riverpod
GitHubSearchViewmodel gitHubSearchViewmodel(Ref ref) {
  final searchState = ref.watch(gitHubSearchStoreProvider);
  final actionCreator = ref.read(gitHubSearchActionCreatorProvider);
  return GitHubSearchViewmodel(searchState, actionCreator);
}

abstract interface class _Input {
  void onSearchUsers(String username);
  void onLoadMoreUsers();
  void onClearSearch();
}

abstract interface class _Output {
  GitHubSearchState get state;
}

class GitHubSearchViewmodel implements _Input, _Output {
  final GitHubSearchState _searchState;
  final GitHubSearchActionCreator _actionCreator;

  GitHubSearchViewmodel(this._searchState, this._actionCreator);

  @override
  GitHubSearchState get state => _searchState;

  @override
  void onSearchUsers(String username) {
    _actionCreator.searchUsers(username);
  }

  @override
  void onLoadMoreUsers() {
    _actionCreator.loadMoreUsers();
  }

  @override
  void onClearSearch() {
    _actionCreator.clearSearch();
  }
}
