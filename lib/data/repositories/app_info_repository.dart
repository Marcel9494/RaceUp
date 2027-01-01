import 'dart:io';

import 'package:package_info_plus/package_info_plus.dart';

import '../helper_models/app_info.dart';

/// Liest die Angaben zur installierten App aus.
class AppInfoRepository {
  Future<AppInfo> loadAppInfo() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return AppInfo(
      version: packageInfo.version,
      buildNumber: packageInfo.buildNumber,
      operatingSystem:
          '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
    );
  }
}
