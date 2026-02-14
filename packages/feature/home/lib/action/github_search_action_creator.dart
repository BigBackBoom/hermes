import 'package:core/flux/action_creator.dart';
import 'package:home/action/github_search_action.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'github_search_action_creator.g.dart';

@riverpod
GitHubSearchActionCreator gitHubSearchActionCreator(Ref ref) {
  return GitHubSearchActionCreator();
}

class GitHubSearchActionCreator extends ActionCreator {
  void searchUsers(String username) {
    dispatch(SearchUsersAction(username));
  }

  void loadMoreUsers() {
    dispatch(LoadMoreUsersAction());
  }

  void clearSearch() {
    dispatch(ClearSearchAction());
  }
}
