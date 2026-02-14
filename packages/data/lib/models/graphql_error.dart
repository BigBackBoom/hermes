import 'package:freezed_annotation/freezed_annotation.dart';

part 'graphql_error.freezed.dart';
part 'graphql_error.g.dart';

/// Error codes returned by GraphQL API
enum ErrorCode {
  unauthenticated,
  needToUpgradeApp,
  invalidRequest,
  internalServerError,
  notFound,
  forbidden,
  unknown;

  /// Parse error code from string
  static ErrorCode fromString(String code) {
    return ErrorCode.values.firstWhere(
      (e) => e.name.toUpperCase() == code.toUpperCase(),
      orElse: () => ErrorCode.unknown,
    );
  }
}

/// GraphQL error returned from the API
@freezed
abstract class GraphQLError with _$GraphQLError {
  const factory GraphQLError({
    required ErrorCode code,
    required String message,
  }) = _GraphQLError;

  factory GraphQLError.fromJson(Map<String, dynamic> json) =>
      _$GraphQLErrorFromJson(json);
}
