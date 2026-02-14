import 'dart:io';

import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:logger/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../exceptions/graphql_exception.dart';
import '../models/graphql_error.dart' as model;

part 'error_link.g.dart';

/// Logger provider for error link
@riverpod
Logger logger(Ref ref) {
  return Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 120,
      colors: true,
      printEmojis: true,
    ),
  );
}

/// Link that handles GraphQL errors in responses
///
/// Parses GraphQL errors from responses and throws GraphQLException
/// if any errors are found. Also logs errors if [onError] callback is provided.
class GraphQLErrorLink extends Link {
  /// Optional callback for logging errors
  final void Function(GraphQLException)? onError;

  GraphQLErrorLink({this.onError});

  @override
  Stream<Response> request(Request request, [NextLink? forward]) async* {
    await for (final response in forward!(request)) {
      if (response.errors != null && response.errors!.isNotEmpty) {
        final errors = _parseErrors(response.errors!);

        if (errors.isNotEmpty) {
          final exception = GraphQLException(errors);

          // Log error if callback provided
          if (onError != null) {
            onError!(exception);
          }

          // Check for specific error codes that need special handling
          if (exception.contains(model.ErrorCode.unauthenticated)) {
            // User is unauthenticated - app should handle this (e.g., logout)
          }

          if (exception.contains(model.ErrorCode.needToUpgradeApp)) {
            // App needs to be upgraded - show upgrade dialog
          }

          // Throw exception to be handled by caller
          throw exception;
        }
      }

      yield response;
    }
  }

  /// Parse GraphQL errors from response
  List<model.GraphQLError> _parseErrors(List<GraphQLError> errors) {
    final parsedErrors = <model.GraphQLError>[];

    for (final error in errors) {
      try {
        // Try to extract error code from extensions
        final extensions = error.extensions;
        final codeString = extensions?['code'] as String?;

        if (codeString != null) {
          final errorCode = model.ErrorCode.fromString(codeString);
          parsedErrors.add(
            model.GraphQLError(code: errorCode, message: error.message),
          );
        } else {
          // No error code found, use unknown
          parsedErrors.add(
            model.GraphQLError(
              code: model.ErrorCode.unknown,
              message: error.message,
            ),
          );
        }
      } catch (e) {
        // Failed to parse error, use unknown
        parsedErrors.add(
          model.GraphQLError(
            code: model.ErrorCode.unknown,
            message: error.message,
          ),
        );
      }
    }

    return parsedErrors;
  }
}

/// Provider for GraphQL error link
@riverpod
GraphQLErrorLink errorLink(Ref ref) {
  final logger = ref.read(loggerProvider);

  return GraphQLErrorLink(
    onError: (exception) {
      // Skip logging in tests
      if (Platform.environment.containsKey('FLUTTER_TEST')) {
        return;
      }
      // Log GraphQL errors
      logger.e('GraphQL Error', error: exception);
    },
  );
}
