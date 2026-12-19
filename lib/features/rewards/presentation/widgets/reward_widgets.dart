import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/reward.dart';

/// Reward artwork with a branded fallback when there is no image.
class RewardImage extends StatelessWidget {
  const RewardImage(
      {super.key, required this.reward, this.size = 64, this.radius = 16});
  final Reward reward;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = reward.imageUrl;
    final fallback = _Fallback(reward: reward, size: size);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox.square(
        dimension: size,
        child: url == null || url.isEmpty
            ? fallback
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                fadeInDuration: const Duration(milliseconds: 200),
                placeholder: (_, __) => fallback,
                errorWidget: (_, __, ___) => fallback,
              ),
      ),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.reward, required this.size});
  final Reward reward;
  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      child: Center(
        child: Icon(rewardTypeIcon(reward),
            color: AppColors.gold, size: size * 0.46),
      ),
    );
  }
}

/// Icon that matches the reward type (booster, coins, spin...).
IconData rewardTypeIcon(Reward reward) {
  final t = reward.rewardType.toLowerCase();
  // The API has no sticker type (stickers come as `booster`), so check the title.
  if (t.contains('sticker') || reward.title.toLowerCase().contains('sticker')) {
    return Icons.emoji_emotions_rounded;
  }
  if (t.contains('coin')) return Icons.monetization_on_rounded;
  if (t.contains('spin')) return Icons.casino_rounded;
  if (t.contains('booster')) return Icons.bolt_rounded;
  return Icons.card_giftcard_rounded;
}

/// Small rounded label: NEW, POPULAR, Claimed, Expired.
class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.filled = false,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Status pill for a reward, or null when it is simply available.
Widget? rewardStatusPill(BuildContext context, Reward r,
    {bool onDark = false}) {
  final l10n = context.l10n;
  if (r.isClaimed) {
    return Pill(
      label: l10n.claimed,
      color: AppColors.success,
      icon: Icons.check_rounded,
      filled: onDark,
    );
  }
  if (r.isExpired) {
    return Pill(
        label: l10n.expired, color: Theme.of(context).colorScheme.outline);
  }
  if (r.isNew) {
    return Pill(label: l10n.badgeNew, color: AppColors.goldDeep, filled: true);
  }
  if (r.isPopular) {
    return Pill(
      label: l10n.badgePopular,
      color: Theme.of(context).colorScheme.tertiary,
      icon: Icons.local_fire_department_rounded,
    );
  }
  return null;
}

/// A reward row for lists (Home, More rewards, History).
class RewardTile extends StatelessWidget {
  const RewardTile({
    super.key,
    required this.reward,
    required this.heroTag,
    required this.onTap,
  });
  final Reward reward;

  /// Unique per list, since the same reward can appear on several tabs.
  final String heroTag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final locale = context.localeName;
    final status = rewardStatusPill(context, reward);
    final left = Formatters.timeLeft(reward.expiredDate, l10n);
    final dimmed = reward.isExpired && !reward.isClaimed;

    return Semantics(
      button: true,
      label: reward.displayTitle,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Opacity(
              opacity: dimmed ? 0.6 : 1,
              child: Row(
                children: [
                  Hero(tag: heroTag, child: RewardImage(reward: reward)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reward.displayTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (status != null) status,
                            _Meta(
                              icon: Icons.schedule_rounded,
                              text: left != null && !reward.isClaimed
                                  ? left
                                  : Formatters.ago(
                                      reward.releasedDate, l10n, locale),
                            ),
                            _Meta(
                              icon: Icons.visibility_outlined,
                              text: Formatters.compact(reward.numViews, locale),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right_rounded,
                      color: scheme.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 3),
        Text(text, style: TextStyle(fontSize: 12, color: color)),
      ],
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(
      {super.key, required this.title, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 0, 8),
      child: Row(
        children: [
          Expanded(
              child:
                  Text(title, style: Theme.of(context).textTheme.titleMedium)),
          if (action != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}
