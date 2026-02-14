import 'package:gql/ast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

/// GraphQL query to search for GitHub users by username
///
/// Usage:
/// ```dart
/// final result = await client.query(QueryOptions(
///   document: searchGitHubUserQuery,
///   variables: {
///     'username': 'octocat',
///     'first': 10,
///   },
/// ));
///
/// if (result.hasException) {
///   print('Error: ${result.exception}');
///   return;
/// }
///
/// final data = result.data;
/// final users = data?['search']?['edges'] ?? [];
/// ```
const String searchGitHubUserQueryString = r'''
query SearchGitHubUser($username: String!, $first: Int) {
  search(query: $username, type: USER, first: $first) {
    userCount
    pageInfo {
      endCursor
      hasNextPage
      hasPreviousPage
      startCursor
    }
    edges {
      cursor
      node {
        ... on User {
          id
          login
          name
          email
          avatarUrl
          bio
          bioHTML
          company
          companyHTML
          location
          websiteUrl
          twitterUsername
          createdAt
          updatedAt
          followers {
            totalCount
          }
          following {
            totalCount
          }
          repositories(first: 5, orderBy: {field: STARGAZERS, direction: DESC}) {
            totalCount
            nodes {
              id
              name
              description
              stargazerCount
              forkCount
              url
            }
          }
        }
      }
    }
  }
}
''';

/// Parsed GraphQL document for the search GitHub user query
final DocumentNode searchGitHubUserQuery = gql(searchGitHubUserQueryString);

/// Search for GitHub users by username
///
/// Parameters:
/// - [client]: The GraphQL client instance
/// - [username]: The username or search query string
/// - [first]: Maximum number of results to return (default: 10)
///
/// Returns a [QueryResult] with the search results
Future<QueryResult> searchGitHubUser({
  required GraphQLClient client,
  required String username,
  int first = 10,
}) async {
  return await client.query(QueryOptions(
    document: searchGitHubUserQuery,
    variables: {
      'username': username,
      'first': first,
    },
  ));
}

/// Extension methods for parsing GitHub user search results
extension SearchGitHubUserResultExtension on QueryResult {
  /// Get the total count of users found
  int? get userCount => data?['search']?['userCount'] as int?;

  /// Get the list of user edges from the search result
  List<Map<String, dynamic>> get userEdges {
    final edges = data?['search']?['edges'];
    if (edges is List) {
      return edges.cast<Map<String, dynamic>>();
    }
    return [];
  }

  /// Get the list of user nodes from the search result
  List<Map<String, dynamic>> get users {
    return userEdges
        .map((edge) => edge['node'] as Map<String, dynamic>?)
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  /// Get pagination info
  Map<String, dynamic>? get pageInfo =>
      data?['search']?['pageInfo'] as Map<String, dynamic>?;

  /// Check if there are more results
  bool get hasNextPage => pageInfo?['hasNextPage'] as bool? ?? false;

  /// Get the cursor for the next page
  String? get endCursor => pageInfo?['endCursor'] as String?;
}
