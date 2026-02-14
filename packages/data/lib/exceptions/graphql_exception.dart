import '../models/graphql_error.dart';

/// Exception thrown when GraphQL API returns errors
class GraphQLException implements Exception {
  final List<GraphQLError> errors;

  GraphQLException(this.errors);

  /// Returns deduplicated error messages joined by comma
  @override
  String toString() {
    final uniqueMessages = errors.map((e) => e.message).toSet().toList();
    return uniqueMessages.join(', ');
  }

  /// Check if any error has the specified error code
  bool contains(ErrorCode code) {
    return errors.any((error) => error.code == code);
  }

  /// Get first error with the specified code, or null if not found
  GraphQLError? getError(ErrorCode code) {
    try {
      return errors.firstWhere((error) => error.code == code);
    } catch (_) {
      return null;
    }
  }
}
