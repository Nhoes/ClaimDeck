import 'package:dio/dio.dart';

import '../../features/ads/ad_units.dart';

/// Offline sample API, enabled with `--dart-define=DEMO_MODE=true`.
///
/// Lets you preview every screen (and take store screenshots) without touching
/// the production API. Never enabled unless the flag is passed.
class DemoInterceptor extends Interceptor {
  static const bool enabled = bool.fromEnvironment('DEMO_MODE');

  static const _kinds = [
    ('Coins', 'coin'),
    ('Booster', 'booster'),
    ('Spin', 'spin'),
    ('Sticker', 'booster'),
  ];

  final Set<int> _claimed = {2, 4, 7, 9, 12, 14};
  late final List<Map<String, dynamic>> _posts = List.generate(24, (i) {
    final id = 24 - i;
    final now = DateTime.now();
    final released = now.subtract(Duration(hours: i * 7 + 1));
    return {
      'id': id,
      // Mirrors the live match-master feed: four reward kinds in rotation.
      'title': 'Collect Free ${_kinds[i % 4].$1}',
      'link': 'https://matchmasters.onelink.me/demo$id',
      'image_url': null,
      'reward_type': _kinds[i % 4].$2,
      'amount': 0,
      'released_date': released.toIso8601String(),
      'expired_date': released.add(const Duration(days: 3)).toIso8601String(),
      'num_views': 300 + (24 - i) * 97,
      'num_shares': 10 + (24 - i) * 3,
    };
  });

  Map<String, dynamic> _withClaim(Map<String, dynamic> p) =>
      {...p, 'is_claimed': _claimed.contains(p['id']) ? 1 : 0};

  Map<String, dynamic> _paged(
      List<Map<String, dynamic>> all, RequestOptions o) {
    final page = int.tryParse('${o.queryParameters['page'] ?? 1}') ?? 1;
    final row = int.tryParse('${o.queryParameters['row'] ?? 10}') ?? 10;
    final last = (all.length / row).ceil().clamp(1, 1 << 20);
    return {
      'data': all.skip((page - 1) * row).take(row).map(_withClaim).toList(),
      'meta': {
        'current_page': page,
        'last_page': last,
        'per_page': row,
        'total': all.length
      },
      'title': 'OK',
      'status': 200,
    };
  }

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final o = options;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final path = o.path;
    Object? body;
    final match = RegExp(r'/posts/(\d+)/(claim|share|view)$').firstMatch(path);
    if (path.endsWith('/users/register-device')) {
      body = {
        'data': {
          'uuid': '00000000-0000-4000-8000-000000000000',
          'device_token': 'demo',
          // Google's public test units, shaped like the live response.
          'settings': {
            'ads': {
              'android': {
                'banner': {'enabled': true, 'unit_id': AdUnits.test.banner},
                'interstitial': {
                  'enabled': true,
                  'unit_id': AdUnits.test.interstitial,
                },
                'native': {'enabled': true, 'unit_id': AdUnits.test.native},
              },
            },
          },
        },
      };
    } else if (path.endsWith('/users/device/version')) {
      body = {
        'data': {'recommend_update': 0, 'force_update': 0}
      };
    } else if (path.endsWith('/posts/daily')) {
      body = {'data': _posts.take(6).map(_withClaim).toList()};
    } else if (path.endsWith('/posts/claimed-history')) {
      body =
          _paged(_posts.where((p) => _claimed.contains(p['id'])).toList(), o);
    } else if (path.endsWith('/posts')) {
      body = _paged(_posts, o);
    } else if (match != null) {
      final post =
          _posts.firstWhere((p) => p['id'] == int.parse(match.group(1)!));
      switch (match.group(2)) {
        case 'claim':
          _claimed.add(post['id'] as int);
          post['num_views'] = (post['num_views'] as int) + 1;
        case 'share':
          post['num_shares'] = (post['num_shares'] as int) + 1;
        case 'view':
          post['num_views'] = (post['num_views'] as int) + 1;
      }
      body = {'data': _withClaim(post)};
    }
    handler.resolve(Response(
        requestOptions: o, statusCode: body == null ? 404 : 200, data: body));
  }
}
