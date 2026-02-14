import 'package:core/storage/secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'access_token_storage.g.dart';

/// Keys for secure storage
abstract class SecureStorageKeys {
  static const String accessToken = 'access_token';
}

/// Provider for managing access token operations
@riverpod
class AccessTokenStorage extends _$AccessTokenStorage {
  @override
  FutureOr<String?> build() async {
    final secureStorage = ref.watch(secureStorageProvider);
    return await secureStorage.read(SecureStorageKeys.accessToken);
  }

  /// Set the access token
  Future<void> setToken(String token) async {
    final secureStorage = ref.read(secureStorageProvider);
    await secureStorage.write(SecureStorageKeys.accessToken, token);
    // Update the state
    state = AsyncValue.data(token);
  }

  /// Delete the access token
  Future<void> deleteToken() async {
    final secureStorage = ref.read(secureStorageProvider);
    await secureStorage.delete(SecureStorageKeys.accessToken);
    // Update the state
    state = const AsyncValue.data(null);
  }

  /// Refresh the access token from storage
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    final secureStorage = ref.read(secureStorageProvider);
    final token = await secureStorage.read(SecureStorageKeys.accessToken);
    state = AsyncValue.data(token);
  }
}
