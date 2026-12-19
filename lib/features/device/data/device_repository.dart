import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/errors/failures.dart';
import '../../../core/errors/guard.dart';
import '../../../core/network/api_envelope.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/network_info.dart';

class DeviceSession {
  const DeviceSession({
    required this.uuid,
    required this.deviceToken,
    this.settings,
  });
  final String uuid;
  final String deviceToken;

  /// Per-game settings from the API, currently the ad units.
  final Map<String, dynamic>? settings;
}

/// Registers this install with `POST /users/register-device` and caches the
/// returned `device_token`, which [DioClient] sends as `Device-Authorization`.
class DeviceRepository {
  DeviceRepository({
    required DioClient dio,
    required SharedPreferences prefs,
    required DeviceInfoPlugin deviceInfo,
    required PackageInfo packageInfo,
    required NetworkInfo networkInfo,
    required Future<String?> Function() pushToken,
  })  : _dio = dio,
        _prefs = prefs,
        _deviceInfo = deviceInfo,
        _packageInfo = packageInfo,
        _networkInfo = networkInfo,
        _pushToken = pushToken;

  final DioClient _dio;
  final SharedPreferences _prefs;
  final DeviceInfoPlugin _deviceInfo;
  final PackageInfo _packageInfo;
  final NetworkInfo _networkInfo;
  final Future<String?> Function() _pushToken;

  DeviceSession? cachedSession() {
    final uuid = _prefs.getString(ApiConstants.prefDeviceUuid);
    final token = _prefs.getString(ApiConstants.prefDeviceToken);
    if (uuid == null || token == null) return null;
    return DeviceSession(
        uuid: uuid, deviceToken: token, settings: _cachedSettings());
  }

  Map<String, dynamic>? _cachedSettings() {
    final raw = _prefs.getString(ApiConstants.prefDeviceSettings);
    if (raw == null) return null;
    try {
      final value = jsonDecode(raw);
      return value is Map<String, dynamic> ? value : null;
    } on FormatException {
      return null;
    }
  }

  Future<Either<Failure, DeviceSession>> register() {
    return guardRemote(_networkInfo, () async {
      final res = await _dio.post<Map<String, dynamic>>(
        ApiConstants.registerDevice(),
        data: await _payload(),
      );
      final data = ApiEnvelope.data(res.data);
      if (data is! Map<String, dynamic> ||
          data['uuid'] is! String ||
          data['device_token'] is! String) {
        throw ServerException(message: 'Invalid registration response');
      }
      final settings = data['settings'];
      final session = DeviceSession(
        uuid: data['uuid'] as String,
        deviceToken: data['device_token'] as String,
        settings: settings is Map<String, dynamic> ? settings : null,
      );
      await _prefs.setString(ApiConstants.prefDeviceUuid, session.uuid);
      await _prefs.setString(ApiConstants.prefDeviceToken, session.deviceToken);
      await _prefs.setString(
          ApiConstants.prefDeviceSettings, jsonEncode(session.settings));
      return session;
    });
  }

  Future<Map<String, dynamic>> _payload() async {
    final body = <String, dynamic>{
      'app_version': _packageInfo.version,
      'app_build_version': _packageInfo.buildNumber,
    };
    final uuid = _prefs.getString(ApiConstants.prefDeviceUuid);
    if (uuid != null && uuid.isNotEmpty) body['uuid'] = uuid;

    final pushToken = await _pushToken();
    if (pushToken != null) body['firebase_token'] = pushToken;

    if (Platform.isAndroid) {
      final info = await _deviceInfo.androidInfo;
      body['os'] = 'android';
      body['os_version'] = 'Android ${info.version.release}';
      body['device_model'] = '${info.manufacturer} ${info.model}';
    } else if (Platform.isIOS) {
      final info = await _deviceInfo.iosInfo;
      body['os'] = 'ios';
      body['os_version'] = '${info.systemName} ${info.systemVersion}';
      body['device_model'] = info.utsname.machine;
    } else {
      throw ServerException(message: 'Unsupported platform');
    }
    return body;
  }
}
