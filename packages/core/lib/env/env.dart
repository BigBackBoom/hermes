import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'env.g.dart';
part 'env.freezed.dart';

@riverpod
Future<Map<String, String>> _dotEnv(Ref ref) async {
  await dotenv.load(fileName: 'packages/core/.env');
  return dotenv.env;
}

@riverpod
Future<EnvironmentSettings> environmentSettings(Ref ref) async {
  final env = await ref.watch(_dotEnvProvider.future);

  return EnvironmentSettings(
    githubBaseUrl: env['GITHUB_BASE_URL'] ?? "",
    githubToken: env['GITHUB_TOKEN'] ?? "",
  );
}

@freezed
abstract class EnvironmentSettings with _$EnvironmentSettings {
  const factory EnvironmentSettings({
    @Default("") String githubBaseUrl,
    @Default("") String githubToken,
  }) = _EnvironmentSettings;
}
