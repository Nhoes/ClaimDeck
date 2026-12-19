import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/history/presentation/history_page.dart';
import '../features/rewards/domain/reward.dart';
import '../features/rewards/presentation/pages/home_page.dart';
import '../features/rewards/presentation/pages/more_rewards_page.dart';
import '../features/rewards/presentation/pages/reward_detail_page.dart';
import '../features/settings/presentation/pages/app_settings_page.dart';
import '../features/settings/presentation/pages/settings_page.dart';
import 'widgets/root_shell.dart';

class AppRoutes {
  AppRoutes._();
  static const home = '/';
  static const history = '/history';
  static const settings = '/settings';
  static const appSettings = '/app-settings';
  static const moreRewards = '/rewards';
  static const reward = '/reward';
}

/// Passed as `extra` when opening a reward.
class RewardArgs {
  const RewardArgs(this.reward, this.heroTag);
  final Reward reward;
  final String heroTag;
}

class AppRouter {
  AppRouter._();

  static final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  static GoRouter build() => GoRouter(
        navigatorKey: _rootKey,
        initialLocation: AppRoutes.home,
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (_, __, shell) => RootShell(shell: shell),
            branches: [
              StatefulShellBranch(routes: [
                GoRoute(
                    path: AppRoutes.home, builder: (_, __) => const HomePage()),
              ]),
              StatefulShellBranch(routes: [
                GoRoute(
                    path: AppRoutes.history,
                    builder: (_, __) => const HistoryPage()),
              ]),
              StatefulShellBranch(routes: [
                GoRoute(
                    path: AppRoutes.settings,
                    builder: (_, __) => const SettingsPage()),
              ]),
            ],
          ),
          GoRoute(
            parentNavigatorKey: _rootKey,
            path: AppRoutes.moreRewards,
            builder: (_, __) => const MoreRewardsPage(),
          ),
          GoRoute(
            parentNavigatorKey: _rootKey,
            path: AppRoutes.appSettings,
            builder: (_, __) => const AppSettingsPage(),
          ),
          GoRoute(
            parentNavigatorKey: _rootKey,
            path: AppRoutes.reward,
            redirect: (_, state) =>
                state.extra is RewardArgs ? null : AppRoutes.home,
            builder: (_, state) {
              final args = state.extra! as RewardArgs;
              return RewardDetailPage(
                  reward: args.reward, heroTag: args.heroTag);
            },
          ),
        ],
      );
}
