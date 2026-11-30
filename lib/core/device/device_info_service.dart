import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

class DeviceInfoService {
  DeviceInfoService._();

  static Future<DeviceInfoService> create() async {
    final service = DeviceInfoService._();
    await service._init();
    return service;
  }

  late final String deviceName;
  late final String deviceId;
  late final String appVersion;
  late final String timezone;

  /// Push notification token — set externally once the token is available.
  String deviceToken = '';

  Future<void> _init() async {
    final deviceInfoPlugin = DeviceInfoPlugin();
    final packageInfo = await PackageInfo.fromPlatform();

    appVersion = packageInfo.version;
    timezone = DateTime.now().timeZoneName;

    if (Platform.isAndroid) {
      final info = await deviceInfoPlugin.androidInfo;
      deviceName = info.model;
      deviceId = info.id;
    } else if (Platform.isIOS) {
      final info = await deviceInfoPlugin.iosInfo;
      deviceName = info.utsname.machine;
      deviceId = info.identifierForVendor ?? '';
    } else {
      deviceName = Platform.operatingSystem;
      deviceId = '';
    }
  }
}
