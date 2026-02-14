import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:home/i18n/strings.g.dart';
import 'package:home/model/github_user.dart';
import 'package:home/model/github_repository.dart';
import 'package:home/model/github_search_result.dart';
import 'package:home/store/github_search_store.dart';
import 'package:home/viewmodel/github_search_viewmodel.dart';

class GitHubSearchPage extends StatefulHookConsumerWidget {
  static const path = '/github-search';

  const GitHubSearchPage({super.key});

  @override
  ConsumerState<GitHubSearchPage> createState() => _GitHubSearchPageState();
}

class _GitHubSearchPageState extends ConsumerState<GitHubSearchPage> {
  @override
  Widget build(BuildContext context) {
    final searchController = useTextEditingController();
    final viewModel = ref.watch(gitHubSearchViewmodelProvider);
    final state = viewModel.state;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.pageTitle),
        elevation: 2,
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: t.searchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          searchController.clear();
                          viewModel.onClearSearch();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
              ),
              onSubmitted: (value) {
                if (value.isNotEmpty) {
                  viewModel.onSearchUsers(value);
                }
              },
              textInputAction: TextInputAction.search,
            ),
          ),

          // Search button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  final query = searchController.text;
                  if (query.isNotEmpty) {
                    viewModel.onSearchUsers(query);
                  }
                },
                icon: const Icon(Icons.search),
                label: Text(t.searchButton),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Results
          Expanded(
            child: _buildContent(context, state),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, GitHubSearchState state) {
    if (state.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(t.searchingMessage),
          ],
        ),
      );
    }

    if (state.error != null) {
      return _buildEmptyState(
        context,
        icon: Icons.error_outline,
        message: t.errorTitle,
        subtitle: state.error!,
      );
    }

    if (state.isInitial) {
      return _buildEmptyState(
        context,
        icon: Icons.search,
        message: t.emptyStateTitle,
        subtitle: t.emptyStateSubtitle,
      );
    }

    if (state.isEmpty) {
      return _buildEmptyState(
        context,
        icon: Icons.person_off,
        message: t.noResultsTitle,
        subtitle: t.noResultsSubtitle,
      );
    }

    if (state.hasResults) {
      return _buildUserList(context, state.searchResult!);
    }

    return const SizedBox.shrink();
  }

  Widget _buildEmptyState(
    BuildContext context, {
    required IconData icon,
    required String message,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildUserList(BuildContext context, GitHubSearchResult result) {
    final viewModel = ref.watch(gitHubSearchViewmodelProvider);
    final scrollController = useScrollController();

    // Listen for scroll events to trigger pagination
    useEffect(() {
      void onScroll() {
        if (scrollController.position.pixels >=
            scrollController.position.maxScrollExtent - 200) {
          // Trigger load more when 200 pixels from bottom
          if (viewModel.state.canLoadMore) {
            viewModel.onLoadMoreUsers();
          }
        }
      }

      scrollController.addListener(onScroll);
      return () => scrollController.removeListener(onScroll);
    }, [scrollController, viewModel.state.canLoadMore]);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            t.foundUsersCount.replaceAll('{count}', '${result.userCount}'),
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            controller: scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: result.users.length + (viewModel.state.isLoadingMore ? 1 : 0),
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              // Show loading indicator at the end
              if (index == result.users.length) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              final user = result.users[index];
              return _UserCard(user: user);
            },
          ),
        ),
      ],
    );
  }
}

class _UserCard extends StatelessWidget {
  final GitHubUser user;

  const _UserCard({required this.user});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User header
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: user.avatarUrl.isNotEmpty
                      ? NetworkImage(user.avatarUrl)
                      : null,
                  child: user.avatarUrl.isEmpty
                      ? const Icon(Icons.person, size: 40)
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name ?? user.login,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '@${user.login}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Bio
            if (user.bio != null) ...[
              const SizedBox(height: 12),
              Text(
                user.bio!,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],

            // Stats
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _StatChip(
                  icon: Icons.people,
                  label: '${user.followersCount} ${t.followers}',
                ),
                _StatChip(
                  icon: Icons.person_add,
                  label: '${user.followingCount} ${t.following}',
                ),
                _StatChip(
                  icon: Icons.code,
                  label: '${user.repositoriesCount} ${t.repos}',
                ),
              ],
            ),

            // Additional info
            if (user.company != null || user.location != null) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  if (user.company != null)
                    _InfoChip(
                      icon: Icons.business,
                      label: user.company!,
                    ),
                  if (user.location != null)
                    _InfoChip(
                      icon: Icons.location_on,
                      label: user.location!,
                    ),
                ],
              ),
            ],

            // Top repositories
            if (user.topRepositories.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                t.topRepositories,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              ...user.topRepositories.take(3).map((repo) => _RepositoryTile(
                    repository: repo,
                  )),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _RepositoryTile extends StatelessWidget {
  final GitHubRepository repository;

  const _RepositoryTile({required this.repository});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          const Icon(Icons.folder, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  repository.name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (repository.description != null)
                  Text(
                    repository.description!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            children: [
              const Icon(Icons.star, size: 14, color: Colors.amber),
              const SizedBox(width: 4),
              Text(
                '${repository.stargazerCount}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
