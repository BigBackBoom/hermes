import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_agent.freezed.dart';

/// UserAgent information for HTTP headers
///
/// Contains app and device information formatted as:
/// {name}/{version}/{versionCode}/UnitInfo/{brand}/{manufacturer}/{model}/{osVersion}/{sdkInt}
@freezed
abstract class UserAgent with _$UserAgent {
  const UserAgent._();

  /// Creates a UserAgent instance
  ///
  /// Example: Hermes/1.0.0/1/UnitInfo/Apple/Apple/iPhone15,3/17.0/17
  const factory UserAgent({
    /// App name (e.g., "Hermes")
    required String name,

    /// App version (e.g., "1.0.0")
    required String versionName,

    /// App version code (e.g., "1")
    required String versionCode,

    /// Device brand (e.g., "Apple", "Google")
    required String brand,

    /// Device manufacturer (e.g., "Apple", "Samsung")
    required String manufacturer,

    /// Device model (e.g., "iPhone 15 Pro", "Pixel 8")
    required String model,

    /// OS version (e.g., "17.0", "14")
    required String osVersion,

    /// SDK int level (iOS: major OS version, Android: API level)
    required int sdkInt,
  }) = _UserAgent;

  /// Formats UserAgent as HTTP header value
  ///
  /// Format: {name}/{version}/{versionCode}/UnitInfo/{brand}/{manufacturer}/{model}/{osVersion}/{sdkInt}
  String toHeaderString() {
    // Remove pre-release suffix from version (e.g., "1.0.0-beta" -> "1.0.0")
    final cleanVersion = versionName.split('-').first;
    return '$name/$cleanVersion/$versionCode/UnitInfo/$brand/$manufacturer/$model/$osVersion/$sdkInt';
  }

  @override
  String toString() => toHeaderString();
}
