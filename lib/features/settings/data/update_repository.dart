import 'package:dartz/dartz.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../core/errors/guard.dart';
import '../../../core/network/api_envelope.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/network_info.dart';

enum UpdateKind { none, recommended, required }

/// `GET /users/device/version?build_version=N` — the API answers whether this
/// build should (recommend_update) or must (force_update) be updated.
class UpdateRepository {
  UpdateRepository({
    required DioClient dio,
    required NetworkInfo networkInfo,
    required PackageInfo packageInfo,
  })  : _dio = dio,
        _networkInfo = networkInfo,
        _packageInfo = packageInfo;

  final DioClient _dio;
  final NetworkInfo _networkInfo;
  final PackageInfo _packageInfo;

  String get version => _packageInfo.version;
  String get buildNumber => _packageInfo.buildNumber;

  Future<Either<Failure, UpdateKind>> check() =>
      guardRemote(_networkInfo, () async {
        final res = await _dio.get<Map<String, dynamic>>(
          ApiConstants.deviceVersion(),
          query: {'build_version': _packageInfo.buildNumber},
        );
        final data = ApiEnvelope.data(res.data);
        if (data is! Map<String, dynamic>) return UpdateKind.none;
        if ((data['force_update'] as num?)?.toInt() == 1) {
          return UpdateKind.required;
        }
        if ((data['recommend_update'] as num?)?.toInt() == 1) {
          return UpdateKind.recommended;
        }
        return UpdateKind.none;
      });
}
