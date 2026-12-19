import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../injection_container.dart';
import '../../../ads/ads_service.dart';
import '../../domain/reward.dart';
import '../cubit/home_cubit.dart';
import '../widgets/reward_widgets.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          final cubit = context.read<HomeCubit>();
          return RefreshIndicator(
            onRefresh: cubit.load,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                const _HomeAppBar(),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  sliver: SliverList.list(
                      children: _content(context, state, cubit)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _content(
      BuildContext context, HomeState state, HomeCubit cubit) {
    final loading = state.status == LoadStatus.initial ||
        (state.status == LoadStatus.loading && state.rewards.isEmpty);
    if (loading) {
      return const [
        Skeleton(height: 72, radius: 20),
        SizedBox(height: 16),
        Skeleton(height: 220, radius: 24),
        SizedBox(height: 24),
        RewardListSkeleton(count: 4),
      ];
    }
    if (state.status == LoadStatus.failure && state.rewards.isEmpty) {
      return [ErrorView(failure: state.failure, onRetry: cubit.load)];
    }
    if (state.rewards.isEmpty) {
      return [
        MessageView(
          icon: Icons.card_giftcard_rounded,
          title: context.l10n.emptyRewardsTitle,
          body: context.l10n.emptyRewardsBody,
          actionLabel: context.l10n.moreRewards,
          onAction: () => context.push(AppRoutes.moreRewards),
        ),
      ];
    }
    final featured = state.featured!;
    return [
      _StatsRow(state: state),
      const SizedBox(height: 16),
      _FeaturedCard(
        reward: featured,
        onTap: () => openReward(context, featured, 'featured-${featured.id}'),
      ),
      const SizedBox(height: 12),
      SectionHeader(
        title: context.l10n.latestRewards,
        action: context.l10n.seeAll,
        onAction: () => context.push(AppRoutes.moreRewards),
      ),
      for (final r in state.others)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: RewardTile(
            reward: r,
            heroTag: 'home-${r.id}',
            onTap: () => openReward(context, r, 'home-${r.id}'),
          ),
        ),
      const SizedBox(height: 4),
      OutlinedButton.icon(
        onPressed: () => context.push(AppRoutes.moreRewards),
        icon: const Icon(Icons.grid_view_rounded),
        label: Text(context.l10n.moreRewards),
      ),
    ];
  }
}

/// Opens a reward. Coming back from it is the app's one natural break, so that
/// is where a paced interstitial may show.
Future<void> openReward(
    BuildContext context, Reward reward, String heroTag) async {
  await context.push(AppRoutes.reward, extra: RewardArgs(reward, heroTag));
  sl<AdsService>().maybeShowInterstitial();
}

class _HomeAppBar extends StatelessWidget {
  const _HomeAppBar();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SliverAppBar(
      pinned: true,
      toolbarHeight: 72,
      titleSpacing: 16,
      title: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset('assets/images/logo.png', width: 40, height: 40),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.homeTitle, style: theme.textTheme.titleLarge),
                Text(
                  context.l10n.homeSubtitle(ApiConstants.gameName),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.state});
  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        _Stat(
            value: state.rewards.length,
            label: l10n.statDrops,
            icon: Icons.today_rounded,
            color: scheme.primary),
        const SizedBox(width: 10),
        _Stat(
            value: state.availableCount,
            label: l10n.statAvailable,
            icon: Icons.redeem_rounded,
            color: AppColors.goldDeep),
        const SizedBox(width: 10),
        _Stat(
            value: state.claimedCount,
            label: l10n.statClaimed,
            icon: Icons.verified_rounded,
            color: AppColors.success),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(
      {required this.value,
      required this.label,
      required this.icon,
      required this.color});
  final int value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(height: 6),
              Text('$value', style: theme.textTheme.titleLarge),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.reward, required this.onTap});
  final Reward reward;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeName;
    final left = Formatters.timeLeft(reward.expiredDate, l10n);
    final claimed = reward.isClaimed;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.28),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: const BoxDecoration(gradient: AppColors.heroGradient),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome_rounded,
                          color: AppColors.gold, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.featuredLabel,
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      if (left != null && !claimed)
                        Pill(
                            label: left,
                            color: Colors.white,
                            icon: Icons.timer_outlined),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      DecoratedBox(
                        position: DecorationPosition.foreground,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25),
                              width: 2),
                        ),
                        child: Hero(
                          tag: 'featured-${reward.id}',
                          child:
                              RewardImage(reward: reward, size: 76, radius: 18),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              reward.displayTitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${reward.typeLabel} · ${Formatters.compact(reward.numViews, locale)} ${l10n.viewsLabel.toLowerCase()}',
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: claimed ? null : AppColors.goldGradient,
                        color: claimed
                            ? Colors.white.withValues(alpha: 0.14)
                            : null,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              claimed
                                  ? Icons.check_circle_rounded
                                  : Icons.redeem_rounded,
                              color:
                                  claimed ? Colors.white : AppColors.navyDeep,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              claimed ? l10n.claimed : l10n.claimReward,
                              style: TextStyle(
                                color:
                                    claimed ? Colors.white : AppColors.navyDeep,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
