import 'package:go_router/go_router.dart';
import 'package:home/view/github_search_page.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'go_router.g.dart';

@riverpod
GoRouter goRouter(Ref ref) {
  return GoRouter(
    routes: [
      GoRoute(
        path: GitHubSearchPage.path,
        builder: (context, state) => const GitHubSearchPage(),
      ),
    ],
    initialLocation: GitHubSearchPage.path,
  );
}
