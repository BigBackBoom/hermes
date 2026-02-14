import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/user_agent.dart';

part 'user_agent_link.g.dart';

/// Link that adds User-Agent header to all GraphQL requests
class UserAgentLink extends Link {
  final UserAgent userAgent;

  UserAgentLink(this.userAgent);

  @override
  Stream<Response> request(Request request, [NextLink? forward]) {
    final updatedRequest = request.updateContextEntry<HttpLinkHeaders>(
      (headers) => HttpLinkHeaders(
        headers: {
          ...headers?.headers ?? {},
          'User-Agent': userAgent.toHeaderString(),
        },
      ),
    );

    return forward!(updatedRequest);
  }
}

/// Provider for UserAgent instance
///
/// Retrieves app and device information to construct UserAgent header
@riverpod
Future<UserAgent> userAgent(Ref ref) async {
  final packageInfo = await PackageInfo.fromPlatform();
  final deviceInfo = DeviceInfoPlugin();

  if (Platform.isIOS) {
    final iosInfo = await deviceInfo.iosInfo;
    return UserAgent(
      name: packageInfo.appName,
      versionName: packageInfo.version,
      versionCode: packageInfo.buildNumber,
      brand: 'Apple',
      manufacturer: 'Apple',
      model: iosInfo.utsname.machine, // e.g., "iPhone15,3"
      osVersion: iosInfo.systemVersion, // e.g., "17.0"
      sdkInt: int.tryParse(iosInfo.systemVersion.split('.').first) ?? 0,
    );
  } else if (Platform.isAndroid) {
    final androidInfo = await deviceInfo.androidInfo;
    return UserAgent(
      name: packageInfo.appName,
      versionName: packageInfo.version,
      versionCode: packageInfo.buildNumber,
      brand: androidInfo.brand, // e.g., "Google"
      manufacturer: androidInfo.manufacturer, // e.g., "Google"
      model: androidInfo.model, // e.g., "Pixel 8"
      osVersion: androidInfo.version.release, // e.g., "14"
      sdkInt: androidInfo.version.sdkInt, // e.g., 34
    );
  } else {
    // Fallback for other platforms (Web, Desktop)
    return UserAgent(
      name: packageInfo.appName,
      versionName: packageInfo.version,
      versionCode: packageInfo.buildNumber,
      brand: 'Unknown',
      manufacturer: 'Unknown',
      model: 'Unknown',
      osVersion: 'Unknown',
      sdkInt: 0,
    );
  }
}
