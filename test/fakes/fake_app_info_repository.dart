import 'package:race_up/data/helper_models/app_info.dart';
import 'package:race_up/data/repositories/app_info_repository.dart';

/// Gibt feste Angaben zurück, da es in den Tests keine installierte App gibt.
class FakeAppInfoRepository implements AppInfoRepository {
  static const AppInfo appInfo = AppInfo(
    version: '1.2.3',
    buildNumber: '4',
    operatingSystem: 'android 16',
  );

  @override
  Future<AppInfo> loadAppInfo() async => appInfo;
}
