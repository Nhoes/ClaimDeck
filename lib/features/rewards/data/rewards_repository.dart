import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/errors/failures.dart';
import '../../../core/errors/guard.dart';
import '../../../core/network/api_envelope.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/network_info.dart';
import '../domain/reward.dart';

/// All reward endpoints for the configured game.
///
/// [updates] broadcasts every reward that changed (claimed, shared, viewed) so
/// the Home, More and History lists stay in sync without re-fetching.
class RewardsRepository {
  RewardsRepository({
    required DioClient dio,
    required NetworkInfo networkInfo,
    required SharedPreferences prefs,
  })  : _dio = dio,
        _networkInfo = networkInfo,
        _prefs = prefs;

  final DioClient _dio;
  final NetworkInfo _networkInfo;
  final SharedPreferences _prefs;
  final _updates = StreamController<Reward>.broadcast();

  static const _claimedKey = 'claimed_reward_ids';

  Stream<Reward> get updates => _updates.stream;

  /// Latest 6 active rewards.
  Future<Either<Failure, List<Reward>>> daily() =>
      guardRemote(_networkInfo, () async {
        final res =
            await _dio.get<Map<String, dynamic>>(ApiConstants.dailyPosts());
        return _list(res.data);
      });

  /// All active rewards, newest first.
  Future<Either<Failure, RewardPage>> active({int page = 1, String? type}) =>
      guardRemote(_networkInfo, () async {
        final res = await _dio.get<Map<String, dynamic>>(
          ApiConstants.posts(),
          query: {
            'page': page,
            'row': ApiConstants.pageSize,
            if (type != null) 'type': type,
          },
        );
        return _page(res.data);
      });

  /// Rewards this device has claimed.
  Future<Either<Failure, RewardPage>> claimedHistory({int page = 1}) =>
      guardRemote(_networkInfo, () async {
        final res = await _dio.get<Map<String, dynamic>>(
          ApiConstants.claimedHistory(),
          query: {'page': page, 'row': ApiConstants.pageSize},
        );
        final result = _page(res.data);
        return RewardPage(
          items: [for (final r in result.items) r.copyWith(isClaimed: true)],
          hasMore: result.hasMore,
          total: result.total,
        );
      });

  Future<Either<Failure, Reward>> claim(int id) =>
      guardRemote(_networkInfo, () async {
        final res =
            await _dio.post<Map<String, dynamic>>(ApiConstants.claimPost(id));
        await _rememberClaimed(id);
        return _emit(_item(res.data).copyWith(isClaimed: true));
      });

  Future<Either<Failure, Reward>> share(int id) =>
      guardRemote(_networkInfo, () async {
        final res =
            await _dio.post<Map<String, dynamic>>(ApiConstants.sharePost(id));
        return _emit(_item(res.data));
      });

  Future<Either<Failure, Reward>> view(int id) =>
      guardRemote(_networkInfo, () async {
        final res =
            await _dio.post<Map<String, dynamic>>(ApiConstants.viewPost(id));
        return _emit(_item(res.data));
      });

  Reward _emit(Reward r) {
    _updates.add(r);
    return r;
  }

  Set<String> get _claimedIds =>
      (_prefs.getStringList(_claimedKey) ?? const []).toSet();

  Future<void> _rememberClaimed(int id) async {
    final ids = _claimedIds..add('$id');
    await _prefs.setStringList(_claimedKey, ids.toList());
  }

  /// The API reports `is_claimed` per device; the local set covers the gap
  /// right after a claim and older cached tokens.
  Reward _withLocalClaim(Reward r) =>
      r.isClaimed || !_claimedIds.contains('${r.id}')
          ? r
          : r.copyWith(isClaimed: true);

  List<Reward> _list(Object? body) => ApiEnvelope.list(body)
      .whereType<Map<String, dynamic>>()
      .map(Reward.fromJson)
      .map(_withLocalClaim)
      .toList(growable: false);

  RewardPage _page(Object? body) {
    final items = _list(body);
    final meta = ApiEnvelope.meta(body);
    return RewardPage(
      items: items,
      hasMore: meta?.hasMore ?? items.length >= ApiConstants.pageSize,
      total: meta?.total,
    );
  }

  Reward _item(Object? body) {
    final data = ApiEnvelope.data(body);
    if (data is Map<String, dynamic>) {
      return _withLocalClaim(Reward.fromJson(data));
    }
    throw ServerException(message: 'Invalid response payload');
  }

  Future<void> dispose() => _updates.close();
}
