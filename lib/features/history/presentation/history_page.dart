import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/state_views.dart';
import '../../rewards/presentation/cubit/home_cubit.dart';
import '../../rewards/presentation/cubit/paged_rewards_cubit.dart';
import '../../rewards/presentation/widgets/paged_reward_list.dart';

/// Rewards this device has claimed (`GET /posts/claimed-history`).
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.historyTitle)),
      body: PagedRewardList(
        heroPrefix: 'history',
        header: (context, state) =>
            state.status == LoadStatus.success && state.items.isNotEmpty
                ? _Summary(state: state)
                : const SizedBox.shrink(),
        empty: MessageView(
          icon: Icons.history_rounded,
          title: l10n.historyEmptyTitle,
          body: l10n.historyEmptyBody,
          actionLabel: l10n.browseRewards,
          onAction: () => context.push(AppRoutes.moreRewards),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.state});
  final PagedRewardsState state;

  @override
  Widget build(BuildContext context) {
    final count = state.total ?? state.items.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: AppColors.heroGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                gradient: AppColors.goldGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.emoji_events_rounded,
                  color: AppColors.navyDeep),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                context.l10n.historyCount(count),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              tooltip: context.l10n.retry,
              onPressed: () => context.read<PagedRewardsCubit>().refresh(),
              icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
