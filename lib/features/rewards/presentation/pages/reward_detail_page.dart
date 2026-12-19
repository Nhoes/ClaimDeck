import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/link_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../injection_container.dart';
import '../../../ads/ad_widgets.dart';
import '../../../ads/ads_service.dart';
import '../../../notifications/push_service.dart';
import '../../data/rewards_repository.dart';
import '../../domain/reward.dart';
import '../cubit/reward_detail_cubit.dart';
import '../widgets/reward_widgets.dart';

class RewardDetailPage extends StatelessWidget {
  const RewardDetailPage(
      {super.key, required this.reward, required this.heroTag});
  final Reward reward;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          RewardDetailCubit(sl<RewardsRepository>(), reward)..opened(),
      child: _DetailView(heroTag: heroTag),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.heroTag});
  final String heroTag;

  Future<void> _claim(BuildContext context) async {
    final cubit = context.read<RewardDetailCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    HapticFeedback.mediumImpact();
    final wasClaimed = cubit.state.reward.isClaimed;
    final shouldOpen = await cubit.claim();
    if (!shouldOpen) return;
    final reward = cubit.state.reward;
    if (!wasClaimed) {
      sl<AdsService>().recordClaim();
      await sl<PushService>().askPermissionOnce();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
            SnackBar(content: Text(l10n.claimSuccess(ApiConstants.gameName))));
    }
    final uri = Uri.tryParse(reward.link);
    final opened = uri != null && await sl<LinkService>().openExternal(uri);
    if (!opened) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.openLinkFailed)));
    }
  }

  Future<void> _share(BuildContext context) async {
    final cubit = context.read<RewardDetailCubit>();
    final r = cubit.state.reward;
    final l10n = context.l10n;
    final box = context.findRenderObject() as RenderBox?;
    final result = await Share.share(
      l10n.shareMessage(ApiConstants.gameName, r.displayTitle, r.link),
      subject: r.displayTitle,
      sharePositionOrigin:
          box == null ? null : box.localToGlobal(Offset.zero) & box.size,
    );
    if (result.status != ShareResultStatus.dismissed) {
      await cubit.shared();
    }
  }

  Future<void> _copy(BuildContext context, Reward r) async {
    final messenger = ScaffoldMessenger.of(context);
    final text = context.l10n.linkCopied;
    await Clipboard.setData(ClipboardData(text: r.link));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<RewardDetailCubit, RewardDetailState>(
      listenWhen: (a, b) =>
          b.errorMessage != null && a.errorMessage != b.errorMessage,
      listener: (context, state) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.errorMessage!))),
      builder: (context, state) {
        final r = state.reward;
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.rewardDetails),
            actions: [
              if (r.hasLink)
                IconButton(
                  tooltip: l10n.copyLink,
                  onPressed: () => _copy(context, r),
                  icon: const Icon(Icons.link_rounded),
                ),
              if (r.hasLink)
                IconButton(
                  tooltip: l10n.share,
                  onPressed: () => _share(context),
                  icon: const Icon(Icons.ios_share_rounded),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              _Header(reward: r, heroTag: heroTag),
              const SizedBox(height: 16),
              _Counts(reward: r),
              const SizedBox(height: 16),
              _InfoCard(reward: r),
              const SizedBox(height: 16),
              const NativeAdSlot(),
              const _HowToCard(),
              const SizedBox(height: 16),
              const _RateCard(),
            ],
          ),
          bottomNavigationBar: _ActionBar(
            reward: r,
            claiming: state.claiming,
            onClaim: () => _claim(context),
            onShare: r.hasLink ? () => _share(context) : null,
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.reward, required this.heroTag});
  final Reward reward;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final left = Formatters.timeLeft(reward.expiredDate, l10n);
    final status = rewardStatusPill(context, reward, onDark: true);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25), width: 2),
            ),
            child: Hero(
              tag: heroTag,
              child: RewardImage(reward: reward, size: 112, radius: 26),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            reward.displayTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Pill(
                  label: reward.typeLabel,
                  color: AppColors.gold,
                  icon: rewardTypeIcon(reward)),
              if (status != null) status,
              if (left != null && !reward.isClaimed)
                Pill(
                    label: left,
                    color: Colors.white,
                    icon: Icons.timer_outlined),
            ],
          ),
          if (reward.isExpired && !reward.isClaimed) ...[
            const SizedBox(height: 12),
            Text(
              l10n.rewardExpiredMessage,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
            ),
          ],
        ],
      ),
    );
  }
}

class _Counts extends StatelessWidget {
  const _Counts({required this.reward});
  final Reward reward;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeName;
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        _CountTile(
          icon: Icons.visibility_rounded,
          color: scheme.primary,
          value: Formatters.compact(reward.numViews, locale),
          label: l10n.viewsLabel,
        ),
        const SizedBox(width: 10),
        _CountTile(
          icon: Icons.share_rounded,
          color: scheme.tertiary,
          value: Formatters.compact(reward.numShares, locale),
          label: l10n.sharesLabel,
        ),
        if (reward.amount > 0) ...[
          const SizedBox(width: 10),
          _CountTile(
            icon: Icons.redeem_rounded,
            color: AppColors.goldDeep,
            value: Formatters.compact(reward.amount, locale),
            label: l10n.infoAmount,
          ),
        ],
      ],
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile(
      {required this.icon,
      required this.color,
      required this.value,
      required this.label});
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: color.withValues(alpha: 0.13),
                child: Icon(icon, size: 17, color: color),
              ),
              const SizedBox(height: 10),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  value,
                  key: ValueKey(value),
                  maxLines: 1,
                  style: theme.textTheme.titleLarge,
                ),
              ),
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

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.reward});
  final Reward reward;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeName;
    final rows = <(IconData, String, String)>[
      (Icons.category_rounded, l10n.infoType, reward.typeLabel),
      if (reward.releasedDate != null)
        (
          Icons.event_available_rounded,
          l10n.infoReleased,
          Formatters.date(reward.releasedDate!, locale)
        ),
      if (reward.expiredDate != null)
        (
          Icons.event_busy_rounded,
          l10n.infoExpires,
          Formatters.date(reward.expiredDate!, locale)
        ),
    ];
    return Card(
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(indent: 56),
            ListTile(
              leading: Icon(rows[i].$1),
              title: Text(rows[i].$2),
              trailing: Text(
                rows[i].$3,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HowToCard extends StatelessWidget {
  const _HowToCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final steps = [
      l10n.howToStep1,
      l10n.howToStep2(ApiConstants.gameName),
      l10n.howToStep3
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.howToClaimTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            for (var i = 0; i < steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: theme.colorScheme.primary,
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                        child:
                            Text(steps[i], style: theme.textTheme.bodyMedium)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RateCard extends StatelessWidget {
  const _RateCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                  gradient: AppColors.goldGradient, shape: BoxShape.circle),
              child: const Icon(Icons.star_rounded, color: AppColors.navyDeep),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.rateCardTitle,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    l10n.rateCardBody,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final unavailable = l10n.linkUnavailable;
                final ok = await sl<LinkService>().openStoreListing();
                if (!ok) {
                  messenger.showSnackBar(SnackBar(content: Text(unavailable)));
                }
              },
              child: Text(l10n.rateNow),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.reward,
    required this.claiming,
    required this.onClaim,
    required this.onShare,
  });

  final Reward reward;
  final bool claiming;
  final VoidCallback onClaim;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final expired = reward.isExpired && !reward.isClaimed;
    final canClaim = reward.hasLink && !expired && !claiming;
    final label = claiming
        ? l10n.claiming
        : expired
            ? l10n.expired
            : reward.isClaimed
                ? l10n.openAgain
                : l10n.claimReward;

    return Material(
      color: scheme.surface,
      elevation: 8,
      shadowColor: Colors.black26,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              if (onShare != null) ...[
                SizedBox(
                  width: 54,
                  height: 54,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: onShare,
                    child: Icon(Icons.share_rounded, semanticLabel: l10n.share),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton.icon(
                  style: reward.isClaimed
                      ? null
                      : FilledButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.navyDeep,
                          disabledBackgroundColor:
                              scheme.onSurface.withValues(alpha: 0.12),
                        ),
                  onPressed: canClaim ? onClaim : null,
                  icon: claiming
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.4),
                        )
                      : Icon(reward.isClaimed
                          ? Icons.open_in_new_rounded
                          : Icons.redeem_rounded),
                  label: Text(label),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
