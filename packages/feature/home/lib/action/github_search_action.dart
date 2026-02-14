import 'package:core/flux/event_action.dart';

/// Action to search for GitHub users
class SearchUsersAction extends EventAction {
  final String username;

  SearchUsersAction(this.username);
}

/// Action to clear the search results
class ClearSearchAction extends EventAction {}
